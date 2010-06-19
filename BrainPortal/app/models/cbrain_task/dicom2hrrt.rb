#
# CBRAIN Project
#
# Dicom2hrrt model
#
# Original author: Anton Zoubarev 
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch dicom2hrrt.
class CbrainTask::Dicom2hrrt < CbrainTask::PortalTask

  Revision_info="$Id$"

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

