
#
# CBRAIN Project
#
# DrmaaMincresample model as ActiveResource
#
# Original author:
#
# $Id$
#

#A subclass of DrmaaTask to launch mincresample.
class DrmaaMincresample < DrmaaTask

  Revision_info="$Id$"

  #########################################################################
  #This method should indicate whether or not mincresample requires
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the mincresample job is sent to the cluster.
  #########################################################################

  #See DrmaaTask.
  def self.has_args?
    true
  end

  #########################################################################
  #This method should return a hash containing the default arguments for
  # mincresample. These can be used to set up the tasks/new form.
  #If an exception is raised here it will cause a redirect to the
  # userfiles index page where the exception message will be displayed.
  #########################################################################

  #See DrmaaTask.
  def self.get_default_args(params = {}, saved_args = nil)
    file_ids = params[:file_ids]

    resample_args = {
      :mincfile_id         => nil,
      :transformation      => false,
      :transformation_id   => nil,
      :sinc                => false,
      :like                => false,
      :like_id             => nil
    }
    { :resample_args => resample_args }
  end

  #########################################################################
  #This method actually launches the mincresample job on the cluster,
  # and returns the flash message to be displayed.
  #If an exception is raised here it will cause a redirect to the
  # tasks/new page for mincresample where the exception message will be
  # displayed.
  #########################################################################

  #See DrmaaTask.
  def self.launch(params)
    flash = "Flash[:notice] message."
    resample_args = params[:resample_args]
    file_ids = params[:file_ids]

    likefile = ""

    likeid = params[:resample_args][:like_id]
    if(likeid != "")
      likefile = Userfile.find(likeid).name
    end

    flash = ""

    count = 0

    file_ids.each do |file|
      userfile = Userfile.find(file, :include => user)
      if((userfile.name=~/(\.mnc)/) && (userfile.name != likefile))
        count = count +1
        task = DrmaaMincresample.new
        task.user_id = params[:user_id]
        task.params = {:mincfile_id => file, :out_name => "mincresample_#{count}_#{Time.now.to_i}.mnc" }.merge params[:resample_args]
        task.description  = params[:description]
        task.save
        userfile.addlog "Started Mincresamble, task #{task.bname_tid}"
        flash += "Started DrmaaMincresample on file '#{userfile.name}'.\n"
      end
    end

    flash

end

end
