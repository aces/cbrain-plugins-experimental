#
# CBRAIN Project
#
# DrmaaAnalyze2hrrt model as ActiveResource
#
# Original author: Anton Zoubarev
#
# $Id: model.rb 342 2009-07-17 22:07:21Z tsherif $
#

#A subclass of DrmaaTask to launch analyze2hrrt.
class DrmaaAnalyze2hrrt < DrmaaTask

  Revision_info="$Id: model.rb 342 2009-07-17 22:07:21Z tsherif $"

  #See DrmaaTask.
  def self.has_args?
    true
  end
  
  #See DrmaaTask.
  def self.get_default_args(params = {}, saved_args = nil)
    tool_args = {
      :multiframe              => false,
      :output_collection_name  => "HrrtCollection_#{Time.now.to_i}",
      :number_of_frames        => 1
    }
    { :tool_args => tool_args }
  end

  #See DrmaaTask.
  def self.launch(params) 
    collection_id = params[:file_ids][0]
    collection = Userfile.find(collection_id)    

    unless collection && collection.is_a?(FileCollection)
      # Use new messaging system?
      return "Error: No collection found for id #{collection_id}"
    end
    
    task = DrmaaAnalyze2hrrt.new
    task.user_id     = params[:user_id]
    task.description = params[:description]
#   task.bourreau_id = params[:bourreau_id] unless params[:bourreau_id].blank?    
    task.params = {:analyze_collection_id => collection_id,
                   :data_provider_id => params[:data_provider_id]
                  }.merge params[:tool_args]
    task.save

    collection.addlog "Started AnalyzeToHRRT, task #{task.bname_tid}"
    Message.send_message( User.find(params[:user_id]),
                          :message_type => :notice,
                          :header => "Sent AnalyzeToHRRT task to bourreau.")

    return "Sent AnalyzeToHRRT task to bourreau."
  end
  
  #########################################################################
  #This method creates a hash of the options to be saved in the user's
  # preferences. It will be stored in:  
  # <user_preference>.other_options["DrmaaAnalyze2hrrt_options"]
  # This has is automatically passed to the self.get_default_args method
  # (see above) for each DrmaaAnalyze2hrrt creation request.
  #
  #NOTE: The comment below is for use by rdoc.
  #########################################################################
    
  #See DrmaaTask.
  def self.save_options(params)
    {}
  end
end

