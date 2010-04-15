
#
# CBRAIN Project
#
# DrmaaRpm model as ActiveResource
#
# Original author: 
#
# $Id: model.rb 700 2009-12-21 19:14:58Z tsherif $
#

#A subclass of DrmaaTask to launch rpm.
class DrmaaRpm < DrmaaTask

  Revision_info="$Id: model.rb 700 2009-12-21 19:14:58Z tsherif $"

  #########################################################################
  #This method should indicate whether or not rpm requires 
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the rpm job is sent to the cluster.
  #
  #NOTE: The comment below is for use by rdoc.
  #########################################################################
  
  #See DrmaaTask.
  def self.has_args?
    true
  end
  
  #########################################################################
  #This method should return a hash containing the default arguments for
  # rpm. These can be used to set up the tasks/new form.
  #The saved_args argument is the hash from the user preferences for 
  # DrmaaRpm. It is the has created by the 
  # self.save_options method (see below).
  #If a cb_error is sent here it will cause a redirect that defaults to the 
  # userfiles index page where the error message will be displayed.
  #
  #If you wish to redirect to another page, simply add a redirect path
  # as the second argument to cb_error. 
  #e.g:
  # cb_error "Problem in launch", {:controller => :portal, :action => :welcome}
  # cb_error "Another problem", "/userfiles"
  #
  #NOTE: The comment below is for use by rdoc.
  #########################################################################
  
  #See DrmaaTask.
  def self.get_default_args(params = {}, saved_args = nil)
    {:number_of_subtasks => 10,
     :number_of_slices => 207,
     :output_filename => "RPM_BP.i"}
  end

  #########################################################################
  #This method actually launches the rpm job on the cluster, 
  # and returns the flash message to be displayed.
  #Default behaviour is to launch the job to the user's preferred cluster,
  # or if the latter is not set, to choose an available cluster at random.
  # You can select a specific cluster to launch to by setting the 
  # bourreau_id attribute on the DrmaaRpm object (task.bourreau_id) 
  # explicitly.
  # If a cb_error is sent here, it will cause a redirect that defaults to one of 
  # the following pages:
  # 1. The argument input page for rpm if the has_args? returns true.
  # 2. The userfiles index page if has_args? returns false.
  #
  # The cb_error message will be displayed to the user as 
  # a flash error after the redirect.
  #
  #If you wish to redirect to another page, simply add a redirect path
  # as the second argument to cb_error. 
  #e.g:
  # cb_error "Problem in launch", {:controller => :portal, :action => :welcome}
  # cb_error "Another problem", "/userfiles"
  #
  #NOTE: The comment below is for use by rdoc.
  #########################################################################
  
  #See DrmaaTask.
  #We launch N subtasks and one task that combines the results of these subtasks.
  #All subtasks share the same directory.
  def self.launch(params) 
    
    number_of_subtasks = params[:number_of_subtasks].to_i
    number_of_slices   = params[:number_of_slices].to_i
    chunk_size = ( number_of_slices.to_f / number_of_subtasks.to_f ).ceil

    img_collection = FileCollection.find(params[:img_collection_id])
    file_names = img_collection.list_files.map(&:name)
    # Use random file of a collection.
    image_filename = File.basename(file_names[0], '.hdr') # strip .hdr if present this leaves us with filename.i 
    # We'll need it during drmaa_commands stage.

    shared_workdir_tid = nil

    rpm_combiner = DrmaaRpm.new
    rpm_combiner.user_id = params[:user_id]
    rpm_combiner.params = {
      :rpm_task_type => 'combiner',
      :number_of_subtasks => number_of_subtasks,
      :cpt_ref_file_id => params[:cpt_ref_file_id],
      :output_filename => params[:output_filename] 
    }
    rpm_combiner.bourreau_id = params[:bourreau_id]
    rpm_combiner.params[:data_provider_id] = params[:data_provider_id]
    rpm_combiner.description = params[:description]

    number_of_subtasks.times do |i| 
      rpm_subtask = DrmaaRpm.new
      rpm_subtask.user_id = params[:user_id]
      rpm_subtask.params = {
        :rpm_task_type => 'subtask',
        :cpt_ref_file_id => params[:cpt_ref_file_id],
        :img_collection_id => params[:img_collection_id],
        :image_filename => image_filename,
        :subtask_id => i,
        :chunk_size => chunk_size 
      }

      rpm_subtask.description = params[:description]
      rpm_subtask.bourreau_id = params[:bourreau_id]
      rpm_subtask.params[:data_provider_id] = params[:data_provider_id]
      
      # All subtasks will share workdir with 1st task.
      if i == 0        
        rpm_subtask.save
        shared_workdir_tid = rpm_subtask.id 
      else
        rpm_subtask.share_wd_tid = shared_workdir_tid         
        rpm_subtask.save
      end
      rpm_combiner.add_prerequisites_for_setup(rpm_subtask.id, "Completed")
    end
        
    rpm_combiner.share_wd_tid = shared_workdir_tid
    rpm_combiner.save
    
    "Launched!"
  end
 

  def add_prerequisite_for_setup(task_id, state)
    self.prerequisites = {} if self.prerequisites.nil? 
    for_setup = self.prerequisites[:for_setup]
    for_setup = {} if for_setup.nil?
    for_setup["T#{task_id}"] = state
    self.prerequisites[:for_setup] = for_setup
  end

  #########################################################################
  #This method creates a hash of the options to be saved in the user's
  # preferences. It will be stored in:  
  # <user_preference>.other_options["DrmaaRpm_options"]
  # This has is automatically passed to the self.get_default_args method
  # (see above) for each DrmaaRpm creation request.
  #
  #NOTE: The comment below is for use by rdoc.
  #########################################################################
    
  #See DrmaaTask.
  def self.save_options(params)
    {}
  end
end

