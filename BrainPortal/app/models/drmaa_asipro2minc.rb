
#
# CBRAIN Project
#
# DrmaaAsipro2minc model as ActiveResource
#
# Original author: Anton Zoubarev
#
# $Id$
#

#A subclass of DrmaaTask to launch asipro2minc.
class DrmaaAsipro2minc < DrmaaTask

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
    return "Error: No collection found for id '#{collection_id}'" unless collection && collection.is_a?(FileCollection)
    
    task = DrmaaAsipro2minc.new
    task.user_id = params[:user_id]
    task.params = { :asipro_collection_id => collection_id }
    task.save

    collection.addlog("Started Asipro2minc, task #{task.bname_tid}")     
    "Started Asipro2minc, task #{task.bname_tid}"
  end
end

