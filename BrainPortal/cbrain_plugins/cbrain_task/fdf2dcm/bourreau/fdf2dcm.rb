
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

# A subclass of CbrainTask::ClusterTask to run Fdf2dcm.
#
# Original author:Ronghai Tu
class CbrainTask::Fdf2dcm < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def setup #:nodoc:
    params       = self.params
    fdf_colid    = params[:fdf_colid] # the ID of a FDF FileCollection
    fdf_col      = Userfile.find(fdf_colid)

    unless fdf_col
      self.addlog("Could not find active record entry for Fdf file collection #{fdf_colid}")
      return false
    end

    unless fdf_col.is_a?(FileCollection)
      self.addlog("Error:ActiveRecord entry #{fdf_colid} is not a Fdf file collection.")
      return false
    end

    self.results_data_provider_id ||= fdf_col.data_provider_id

    fdf_col.sync_to_cache
    fdfcache = fdf_col.cache_full_path.to_s
    
    safe_symlink(fdfcache,"fdf_col")
    safe_mkdir("results",0700)

    true
  end

  def cluster_commands #:nodoc:
    params        = self.params
    fs_verbose    = params[:verbose].blank? ? 0:1 
    if fs_verbose == 1
      fs_option   = "-V"    
    else
      fs_option   = ""
    end  
    [
      "fdf2dcm #{fs_option} fdf_col",
      "mv fdf_col/*.dcm results",
    ]
  end
  
  def save_results #:nodoc:
    params       = self.params
    fdf_colid    = params[:fdf_colid] # the ID of a FileCollection
    fdf_col      = Userfile.find(fdf_colid)

    io = IO.popen("find results -type f -name \"*.dcm\" -print","r") 
                  
    numfail =  0
    numok   =  0

    dcmfiles = []
    io.each_line do |file| 
        file = file.sub(/\n$/,"")
        basename = File.basename(file)
        
        dcmfile  = safe_userfile_find_or_new(DicomFile,
          :name             => basename,
          :data_provider_id => self.results_data_provider_id
        )

        dcmfile.cache_copy_from_local_file(file)                
        if dcmfile.save
          dcmfile.move_to_child_of(fdf_col)
          numok += 1
          if basename.match(/\.dcm/)
            self.addlog("Saved new Dicom file #{basename}")
          end
          dcmfiles << dcmfile
        else
          numfail += 1
          self.addlog("Could not save back converted file '#{basename}'.")
        end
      
    end

    io.close
    params[:created_dcmfile_ids] = dcmfiles.map &:id
    self.addlog_to_userfiles_these_created_these([fdf_col],dcmfiles)

    return true if numok > 0 && numfail == 0
    false
  ensure
    if io
      io.close rescue true
    end
  end
  # Todo: implement the restartable and recoverable ability
  
end

