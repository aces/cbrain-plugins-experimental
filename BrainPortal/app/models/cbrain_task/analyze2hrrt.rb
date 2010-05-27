
#
# CBRAIN Project
#
# Analyze2hrrt model
#
# Original author: Anton Zoubarev
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch analyze2hrrt.
class CbrainTask::Analyze2hrrt < CbrainTask::PortalTask

  Revision_info="$Id$"

  def self.default_launch_args #:nodoc:
    {
      :multiframe              => false,
      :output_collection_name  => "HrrtCollection_#{Time.now.to_i}",
      :number_of_frames        => 1
    }
  end

  def after_form #:nodoc:
    params        = self.params
    collection_id = params[:interface_userfile_ids][0]
    collection = Userfile.find(collection_id)    

    unless collection && collection.is_a?(FileCollection)
      cb_error "Error: No collection found for id #{collection_id}"
    end
    
    params[:analyze_collection_id] = collection_id
    ""
  end
  
end

