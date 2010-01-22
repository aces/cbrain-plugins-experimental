
#
# CBRAIN Project
#
# DrmaaMincpik model as ActiveResource
#
# Original author: 
#
# $Id$
#

#A subclass of DrmaaTask to launch mincpik.
class DrmaaMincpik < DrmaaTask

  Revision_info="$Id$"

  #########################################################################
  #This method should indicate whether or not mincpik requires 
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the mincpik job is sent to the cluster.
  #
  #NOTE: The comment below is for use by rdoc.
  #########################################################################
  
  #See DrmaaTask.
  def self.has_args?
    true
  end
  
  #########################################################################
  #This method should return a hash containing the default arguments for
  # mincpik. These can be used to set up the tasks/new form.
  #The saved_args argument is the hash from the user preferences for 
  # DrmaaMincpik. It is the has created by the 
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
    file_ids = params[:file_ids]

    mincpik_args = {

                :slice            => "",
                :scale            => "",
                :width            => "",
                :depth            => "",
                :image_range      => "",
                :image_color      => "",
                :slicing_options  => "",
                :image_format     => ""
                
    }

    { :mincpik_args  => mincpik_args }

  end

  #########################################################################
  #This method actually launches the mincpik job on the cluster, 
  # and returns the flash message to be displayed.
  #Default behaviour is to launch the job to the user's preferred cluster,
  # or if the latter is not set, to choose an available cluster at random.
  # You can select a specific cluster to launch to by setting the 
  # bourreau_id attribute on the DrmaaMincpik object (task.bourreau_id) 
  # explicitly.
  # If a cb_error is sent here, it will cause a redirect that defaults to one of 
  # the following pages:
  # 1. The argument input page for mincpik if the has_args? returns true.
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
  def self.launch(params)
      flash = "Flash[:notice] message."
      mincpik_args = params[:mincpik_args]
      file_ids = params[:file_ids]
      flash = ""
      count = 0
      file_ids.each do |file|
          userfile = Userfile.find(file, :include => user)
          if((userfile.name=~/(\.mnc)/))
            count = count +1
            task = DrmaaMincpik.new
            task.user_id = params[:user_id]
            task.params = {:mincfile_id => file, :out_name => "mincpik_#{count}_#{Time.now.to_i}.#{mincpik_args[:image_format]}" }.merge params[:mincpik_args]
            task.description  = params[:description]
            task.save
            userfile.addlog "Started Mincpik, task #{task.bname_tid}"
            flash += "Started DrmaaMincpik on file '#{userfile.name}'.\n"
          end
        end
        flash
    end
end

