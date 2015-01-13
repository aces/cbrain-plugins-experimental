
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

# A subclass of ClusterTask to run dicom2hrrt.
#
# Original author: Anton Zoubarev
class CbrainTask::Dicom2hrrt < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  include RestartableTask # This task is naturally restartable
  include RecoverableTask # This task is naturally recoverable

  def setup #:nodoc:
    begin
      collection_id = self.params[:dicom_collection_id]
      collection    = Userfile.find(collection_id)

      unless collection && collection.is_a?(FileCollection)
        self.addlog("Could not find active record entry for file collection #{collection_id}")
        return false
      end

      self.results_data_provider_id ||= collection.data_provider_id

      collection.sync_to_cache
      safe_symlink(collection.cache_full_path.to_s,"input")

      safe_mkdir("output",0700)
    rescue => e
      self.addlog("An exception was raised during setup of DicomToHRRT task: #{e.message}")
      return false
    end
    true
  end

  def cluster_commands #:nodoc:
    [
      "dicom2hrrt -i input -o output",
    ]
  end
  
  def save_results #:nodoc:
    begin
      dicom_collection_id = self.params[:dicom_collection_id]
      dicom_collection    = Userfile.find(dicom_collection_id)

      hrrt_collection = safe_userfile_find_or_new(FileCollection,
          :name             => "#{dicom_collection.name}_#{Time.now.to_i}_HRRT",
          :data_provider_id => self.results_data_provider_id
      )
      hrrt_collection.cache_copy_from_local_file("output")
      hrrt_collection.save!
      hrrt_collection.move_to_child_of(dicom_collection)
      self.addlog("Saved new HRRT file #{basename}")
      params[:hrrt_collection_id] = hrrt_collection.id
      self.addlog_to_userfiles_these_created_these([ dicom_collection ], [ hrrt_collection ])
    rescue => e
      # e.backtrace?
      self.addlog("An exception was raised during save_results stage of DicomToHRRT task: #{e.message}")
      params.delete(:hrrt_collection_id)
      return false      
    end
    true
  end

end

