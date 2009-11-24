#
# CBRAIN Project
#
# DrmaaDicom2hrrt model as ActiveResource
#
# Original author: Anton Zoubarev 
#
# $Id$
#

#A subclass of DrmaaTask to launch dicom2hrrt.
class DrmaaDicom2hrrt < DrmaaTask

  Revision_info="$Id$"
  
  #See DrmaaTask.
  def self.has_args?
    false
  end
    
  #See DrmaaTask.
  def self.launch(params) 
    #TODO: How to allow only one collection to be selected.
    collection_id = params[:file_ids][0]
    collection = Userfile.find(collection_id)
    cb_error "Error: No collection found for id '#{collection_id}'" unless collection && collection.is_a?(FileCollection)
    
    task = DrmaaDicom2hrrt.new
    task.user_id = params[:user_id]
    task.params = { :dicom_collection_id => collection_id }
    task.save

    collection.addlog("Started Dicom2hrrt, task #{task.bname_tid}")     
    "Started Dicom2hrrt, task #{task.bname_tid}"
  end
  
end

