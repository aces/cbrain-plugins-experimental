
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

# A subclass of ClusterTask to run mincmath.
class CbrainTask::Mincmath < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  include RestartableTask # This task is naturally restartable
  include RecoverableTask # This task is naturally recoverable

  def setup #:nodoc:
    params    = self.params
    filelist  = params[:interface_userfile_ids]
    filelist.each do |mincfile_id|
      mincfile     = Userfile.find(mincfile_id)
      unless mincfile
        self.addlog("Could not find active record entry for userfile #{mincfile_id}")
        return false
      end
      mincfile.sync_to_cache
      cachename    = mincfile.cache_full_path.to_s
      safe_symlink(cachename, mincfile.name)
      # first mincfile decides destination?
      self.results_data_provider_id ||= mincfile.data_provider_id
    end 

    params[:out_name] ||= "mincmath_#{Time.now.to_i}.mnc"

    true
  end

  def job_walltime_estimate #:nodoc:
    1.hours
  end

  def cluster_commands #:nodoc:
    params       = self.params
    out_name     = params[:out_name]

    file_names  = Userfile.find(params[:interface_userfile_ids]).map(&:name).join(" ")
    
    mincmath_args= {}
    add =""
    no_check_d =""

    add = params[:add] ? "-add" : ""
    no_check_d = params[:nocheck_dimensions] ? "-nocheck_dimensions" : ""
    
    self.addlog("Here we go mincmath #{add} #{params[:nocheck_dimensions]} #{file_names} #{out_name}")

    [
      "mincmath #{add} #{no_check_d} #{file_names} #{out_name}",
      "true"
    ]
  end

  def save_results #:nodoc:
    params       = self.params
    out_name     = params[:out_name]
    

    unless (File.exists?(out_name))
      self.addlog("Could not find result file '#{out_name}'.")
      return false
    end

    outfile = safe_userfile_find_or_new(MincFile,
      :name             => out_name,
      :data_provider_id => self.results_data_provider_id
    )
    outfile.cache_copy_from_local_file(out_name)
    if outfile.save
      self.addlog("Saved new mincmath file #{out_name}")
      params[:outfile_id] = outfile.id
      self.addlog_to_userfiles_these_created_these(Userfile.find(params[:interface_userfile_ids]), [ outfile ])
      return true
    else
      self.addlog("Could not save back result file '#{out_name}'.")
      params.delete(:outfile_id)
      return false
    end
  end

end

