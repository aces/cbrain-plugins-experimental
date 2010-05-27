
#
# CBRAIN Project
#
# Asipro2minc model
#
# Original author: Anton Zoubarev
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch asipro2minc.
class CbrainTask::Asipro2minc < CbrainTask::PortalTask

  Revision_info="$Id$"

  def after_form #:nodoc:

    params = self.params

    #TODO: How to allow only one collection to be selected.
    collection_id = params[:interface_userfile_ids][0]
    collection = Userfile.find(collection_id)
    cb_error "Error: No collection found for id '#{collection_id}'" unless collection && collection.is_a?(FileCollection)
    
    params[:asipro_collection_id] = collection_id

    ""
  end
end

