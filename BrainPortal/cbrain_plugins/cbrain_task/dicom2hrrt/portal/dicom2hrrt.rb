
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

# A subclass of PortalTask to launch dicom2hrrt.
#
# Original author: Anton Zoubarev 
class CbrainTask::Dicom2hrrt < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.properties #:nodoc:
    { :no_presets => true }
  end
  
  def before_form #:nodoc:
    params = self.params
    collections   = params[:interface_userfile_ids] || []
    cb_error "Error: this program must be run on one FileCollection." unless collections.size == 1
    collection_id = collections[0]
    collection = Userfile.find(collection_id)
    cb_error "Error: No collection found for id '#{collection_id}'" unless collection && collection.is_a?(FileCollection)
    ""
  end
    
  def after_form #:nodoc:
    params = self.params
    collection_id = params[:interface_userfile_ids][0]
    self.params[:dicom_collection_id] = collection_id
    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :dicom_collection_id => true, :hrrt_collection_id => true }
  end
  
end

