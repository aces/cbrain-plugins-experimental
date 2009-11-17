
#
# CBRAIN Project
#
# DrmaaMinc2analyze model as ActiveResource
#
# Original author: Anton Zoubarev
#
# $Id: model.rb 342 2009-07-17 22:07:21Z tsherif $
#

#A subclass of DrmaaTask to launch minc2analyze.
class DrmaaMinc2analyze < DrmaaTask

  Revision_info="$Id: model.rb 342 2009-07-17 22:07:21Z tsherif $"
  
  #See DrmaaTask.
  def self.has_args?
    true
  end
    
  #See DrmaaTask.
  def self.get_default_args(params = {}, saved_args = nil)
    tool_args = {
      :type                    => 0,
      :output_collection_name  => "AnalyzeCollection_#{Time.now.to_i}",
      :number_of_frames        => 1
    }
    { :tool_args => tool_args }
  end
  
  #See DrmaaTask.
  def self.launch(params) 
    input_collection_id = params[:file_ids][0]
    input_collection = Userfile.find(input_collection_id)    

    unless input_collection && input_collection.is_a?(FileCollection)
      # Use new messaging system?
      return "Error: No collection found for id #{input_collection_id}"
    end
    
    task = DrmaaMinc2analyze.new
    task.user_id     = params[:user_id]
    task.description = params[:description]
#   task.bourreau_id = params[:bourreau_id] unless params[:bourreau_id].blank?    
    task.params = {:minc_collection_id => input_collection_id,
                   :data_provider_id => params[:data_provider_id]
                  }.merge params[:tool_args]
    task.save

    collection.addlog "Started MincToAnalyze, task #{task.bname_tid}"
    Message.send_message( User.find(params[:user_id]),
                          :message_type => :notice,
                          :header => "Sent MincToAnalyze task to bourreau.")

    return "Sent MincToAnalyze task to bourreau."
  end
  
  #########################################################################
  #This method creates a hash of the options to be saved in the user's
  # preferences. It will be stored in:  
  # <user_preference>.other_options["DrmaaMinc2analyze_options"]
  # This has is automatically passed to the self.get_default_args method
  # (see above) for each DrmaaMinc2analyze creation request.
  #
  #NOTE: The comment below is for use by rdoc.
  #########################################################################
    
  #See DrmaaTask.
  def self.save_options(params)
    {}
  end
end

