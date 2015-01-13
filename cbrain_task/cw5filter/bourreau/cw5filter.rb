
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

# A subclass of ClusterTask to run cw5filter.
#
# Original author: Mathieu Desrosiers
class CbrainTask::Cw5filter < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  include RestartableTask # This task is naturally restartable
  include RecoverableTask # This task is naturally recoverable

  def setup #:nodoc:
    params       = self.params

    input_file_id  = params[:file_ids]
    input_file = Userfile.find(input_file_id)
    
    unless input_file
      self.addlog("Could not find active record entry for userfile #{input_file_id}")
      return false
    end
    
    input_file.sync_to_cache
    cachename    = input_file.cache_full_path.to_s

    self.results_data_provider_id ||= input_file.data_provider_id
    
    safe_symlink(cachename, input_file.name)
    
    #filter and probe prabably dont need all those extra overhead, need I discussion with pierre.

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
    
    true
  end

  def cluster_commands #:nodoc:
    params       = self.params
 
    input_file_id  = params[:file_ids]
    input_file = Userfile.find(input_file_id)
    out_name =  File.basename(input_file.name, ".bin") + ".cw5"
    params[:out_name] = out_name 
    
    unless input_file
      self.addlog("Could not find active record entry for userfile #{input_file_id}")
      return false
    end
    
    [
      "cw5filter -o #{out_name} -p probe.mls -f filter.flt #{input_file.name}"
    ]  
    
  end

  def save_results #:nodoc:
    params       = self.params
    out_name = params[:out_name]

    input_file_id  = params[:file_ids]
    input_file = Userfile.find(input_file_id)


    unless (File.exists?(out_name))
      self.addlog("Could not find result file #{out_name}.")
      return false
    end

    outfile = safe_userfile_find_or_new(SingleFile,
      :name             => out_name,
      :data_provider_id => self.results_data_provider_id
    )
    outfile.cache_copy_from_local_file(out_name)

    if outfile.save
      outfile.move_to_child_of(input_file)
      self.addlog("Saved new cw5 file #{out_name}")
      return true
    else
      self.addlog("Could not save back result file '#{out_name}'.")
      params.delete(:opticresult_id)
      return false
    end
    
    input_file_id  = params[:file_ids]
    input_file = Userfile.find(input_file_id)

    params[:opticresult_id] = outfile.id
    self.addlog_to_userfiles_these_created_these([input_file],[outfile])
    
    true
  end

end

