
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

# A subclass of ClusterTask to run mincresample.
class CbrainTask::Mincresample < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  include RestartableTask # This task is naturally restartable
  include RecoverableTask # This task is naturally recoverable

  def setup #:nodoc:
    params = self.params
    mincfile_id = params[:mincfile_id] 
    mincfile = Userfile.find(mincfile_id)
    unless mincfile
      self.addlog("Could not find active record entry for userfile #{mincfile_id}")
      return false
    end
    mincfile.sync_to_cache
    safe_symlink(mincfile.cache_full_path.to_s, mincfile.name)

    self.results_data_provider_id ||= mincfile.data_provider_id

    unless (params[:transformation_id].blank?)
      process_input_files(params[:transformation_id])
    end
    
    unless (params[:like_id].blank?)
      process_input_files(params[:like_id])
    end
     
    true
  end

  #Sync the transformation or like file to this
  #Bourreau's cache.
  def process_input_files(id) #:nodoc:
    filename = Userfile.find(id)
    unless filename
      self.addlog("Could not find active record entry for userfile #{filename}")
      return false
    end
    filename.sync_to_cache
    safe_symlink(filename.cache_full_path.to_s, filename.name)
  end

  def job_walltime_estimate #:nodoc:
    1.hours
  end

  def cluster_commands #:nodoc:
    params       = self.params
    
    mincfile_name  = Userfile.find(params[:mincfile_id]).name
    like_file      = params[:like_id]
    transformation_file = params[:transformation_id]

    resample_tid =""
    resample_like =""
    
    resample_sinc = params[:sinc] ? "-sinc" : ""
   
    resample_t = params[:transformation] ? " -tfm_input_sampling" : ""
    
    unless transformation_file.blank?
      transformation_name = Userfile.find(transformation_file).name
      resample_tid = "-transformation #{transformation_name}"
    end

    unless like_file.blank?
      like_name = Userfile.find(like_file).name
      resample_like = "-like #{like_name}"
    end

    out_name = params[:out_name]

    self.addlog("mincresample #{resample_sinc} #{resample_tid} #{resample_like} #{resample_t} #{mincfile_name} #{out_name}")
    [
      "mincresample #{resample_sinc} #{resample_tid} #{resample_like} #{resample_t} #{mincfile_name} #{out_name}",
      "true"
    ]
  end

  def save_results #:nodoc:
    params       = self.params
    mincfile_id = params[:mincfile_id] 
    mincfile = Userfile.find(mincfile_id)
    out_name = params[:out_name]
    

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
      outfile.move_to_child_of(Userfile.find(params[:mincfile_id]))
      self.addlog("Saved new mincresample file #{out_name}")
      params[:outfile_id] = outfile.id
      self.addlog_to_userfiles_these_created_these( [ mincfile ], [ outfile ])
      return true
    else
      self.addlog("Could not save back result file '#{out_name}'.")
      params.delete(:outfile_id)
      return false
    end
  end

end

