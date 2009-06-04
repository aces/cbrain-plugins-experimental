
#
# CBRAIN Project
#
# DrmaaMincresample model as ActiveResource
#
# Original author: 
#
# $Id$
#

class DrmaaMincresample < DrmaaTask

  Revision_info="$Id$"

  #########################################################################
  #This method should indicate whether or not mincresample requires 
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the mincresample job is sent to the cluster.
  #########################################################################
  def self.has_args?
    true
  end
  
  #########################################################################
  #This method should return a hash containing the default arguments for
  # mincresample. These can be used to set up the tasks/new form.
  #If an exception is raised here it will cause a redirect to the 
  # userfiles index page where the exception message will be displayed.
  #########################################################################
  def self.get_default_args(params = {})
       file_ids = params[:file_ids]

resample_args = {
           :mincfile_id		=> nil, 
	   :transformation      => false,
	   :transformation_id	=> nil,
	   :sinc  	        => false, 
	   :like                => false,
	   :like_id	        => nil
}
	{:resample_args => resample_args}
  end

  #########################################################################
  #This method actually launches the mincresample job on the cluster, 
  # and returns the flash message to be displayed.
  #If an exception is raised here it will cause a redirect to the 
  # tasks/new page for mincresample where the exception message will be 
  # displayed.
  #########################################################################
  def self.launch(params)
    flash = "Flash[:notice] message."
    resample_args = params[:resample_args]
    #Example (you can uncomment this and use it as a template):
    file_ids = params[:file_ids]
    # 
    #

   likefile = ""
  
   likeid = params[:resample_args][:like_id]
   if(likeid != "")
      likefile = Userfile.find(likeid).name
   end

      flash = ""
     
    file_ids.each do |file|
	
	userfile = Userfile.find(file, :include => user)


	if((userfile.name=~/(\.mnc)/) && (userfile.name != likefile))
	     task = DrmaaMincresample.new
	     task.user_id = userfile.user.id
	     task.params = {:mincfile_id => file, :out_name => "mincresample_#{Time.now.to_i}.mnc" }.merge params[:resample_args]
	     task.save
             flash += "Started DrmaaMincresample on file '#{userfile.name}'.\n"
	end
     end
    flash

end

end
