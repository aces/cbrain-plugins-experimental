
#
# CBRAIN Project
#
# Copyright (C) 2008-2012
# The Royal Institution for the Advancement of Learning
# McGill University
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.  
#

# A subclass of ClusterTask to run cw5.
#
# Original author: Mathieu Desrosiers
class CbrainTask::Cw5 < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  include RestartableTask # This task is naturally restartable
  include RecoverableTask # This task is naturally recoverable

  def setup #:nodoc:

    params      = self.params
    optic_colid = params[:file_ids]  # the ID of a FileCollection
    optic_col   = Userfile.find(optic_colid)

    unless optic_col
      self.addlog("Could not find active record entry for file collection #{optic_colid}")
      return false
    end

    unless optic_col.class.to_s == "FileCollection"
      self.addlog("Error: ActiveRecord entry #{optic_colid} is not a file collection.")
      return false
    end

    optic_col.sync_to_cache
    cachename = optic_col.cache_full_path.to_s
    safe_symlink(cachename,"optic_col")

    self.results_data_provider_id ||= optic_col.data_provider_id

    config_colid = params[:configuration_col_id]  # the ID of a FileCollection
    config_col   = Userfile.find(config_colid)

    unless config_col
      self.addlog("Could not find active record entry for file collection #{config_colid}")
      return false
    end

    unless config_col.class.to_s == "FileCollection"
      self.addlog("Error: ActiveRecord entry #{config_colid} is not a file collection.")
      return false
    end

    config_col.sync_to_cache
    cachename = config_col.cache_full_path.to_s
    safe_symlink(cachename,"config_col")

    probe_id  = params[:probe_id]
    probe_file = Userfile.find(probe_id)
    unless probe_file
      self.addlog("Could not find active record entry for userfile #{probe_id}")
      return false
    end

    probe_file.sync_to_cache
    cachename    = probe_file.cache_full_path.to_s
    safe_symlink(cachename, "probe.mls") #I What the name in a variable instead

    filter_id  = params[:filter_id]
    filter_file = Userfile.find(filter_id)
    unless filter_file
      self.addlog("Could not find active record entry for userfile #{filter_id}")
      return false
    end

    filter_file.sync_to_cache
    cachename    = filter_file.cache_full_path.to_s
    safe_symlink(cachename, "filter.flt") #I What the name in a variable instead

    safe_mkdir("result",0700)

    true
  end

  def cluster_commands #:nodoc:
    params       = self.params

    matlab_command = "/opt/share/matlab-7.2/bin/matlab -nojvm -nodesktop -nodisplay -r \"chdir('result'); addpath('../config_col'); addpath('../optic_col'); "
    cw5_command = ""
    entry_name = ""

    input_files_pattern = File.join('optic_col','**','*_0[A,B,C,D]00000.bin')

    input_files = Dir.glob(input_files_pattern)
    input_files.each do |input_file|

      if entry_name.empty?
        entry_name = File.basename(input_file)
        entry_name = entry_name[0..(entry_name.length)-13]
      end

      out_name = "result/" + File.basename(input_file, ".bin") + ".cw5"
      cw5_command += "cw5filter -o #{out_name} -p probe.mls -f filter.flt #{input_file};\n"
    end

    #grep les ssdcnas
    ssdcna_scripts_pattern = File.join('config_col','**','ssdcna*.m')
    ssdcna_scripts = Dir.glob(ssdcna_scripts_pattern)

    ssdcna_scripts.each do |ssdcna_script|
      ssdcna =  File.basename(ssdcna_script, ".m")

      cw5_command += "#{matlab_command} #{ssdcna} #{entry_name}\" </dev/null \n"
    end

    [
      "#{cw5_command}"
    ]
  end

  def save_results #:nodoc:
    params      = self.params
    optic_colid = params[:file_ids]  # the ID of a FileCollection
    optic_col   = Userfile.find(optic_colid)

    optic_tarresult = "cw5#{self.object_id}.tar"
    system("tar -cpf #{optic_tarresult} result/*.mat")

    opticresult = safe_userfile_find_or_new(SingleFile,
      :name             => optic_tarresult,
      :data_provider_id => self.results_data_provider_id
    )
    opticresult.cache_copy_from_local_file(optic_tarresult)

    params[:opticresult_id] = opticresult.id
    self.addlog_to_userfiles_these_created_these([optic_col],[opticresult])

    if opticresult.save
      opticresult.move_to_child_of(optic_col)
      self.addlog("Saved new cw5 result file #{opticresult.name}.")
      return true
    else
      self.addlog("Could not save back result file '#{opticresult.name}'.")
      params.delete(:opticresult_id)
      return false
    end

   end
end

