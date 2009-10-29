
#
# CBRAIN Project
#
# DrmaaMincmath model as ActiveResource
#
# Original author:
#
# $Id$
#

#A subclass of DrmaaTask to launch mincmath.
class DrmaaMincmath < DrmaaTask

  Revision_info="$Id$"

  #########################################################################
  #This method should indicate whether or not mincmath requires
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the mincmath job is sent to the cluster.
  #########################################################################

  #See DrmaaTask.
  def self.has_args?
    true
  end

  #########################################################################
  #This method should return a hash containing the default arguments for
  # mincmath. These can be used to set up the tasks/new form.
  #########################################################################

  #See DrmaaTask.
  def self.get_default_args(params = {}, saved_args = nil)
    mincmath_args = {}
    file_ids = params[:file_ids]

    mincmath_args = {
              :add                      => true,       # -add together files
              :nocheck_dimensions       => true
            }

    { :mincmath_args  => mincmath_args }
  end

  #########################################################################
  #This method actually launches the mincmath job on the cluster,
  # and returns the flash message to be displayed.
  #########################################################################

  #See DrmaaTask.
  def self.launch(params)
    file_ids = params[:file_ids]
    mincmath_args = params[:mincmath_args]

    task = DrmaaMincmath.new
    filehash = {}
    file_ids.each_with_index{ |id, i| filehash[i] =  id}
    task.user_id = params[:user_id]
    task.description  = params[:description]
    task.params = {:filelist => filehash, :out_name  => "mincmath_#{Time.now.to_i}.mnc" }.merge params[:mincmath_args]
    task.save
    message = "Used for Mincmath, task #{task.bname_tid}"
    file_ids.each { |id| u=Userfile.find(id);u.addlog message if u }

    "Started mincmath.\n"  #flash message
  end
end

