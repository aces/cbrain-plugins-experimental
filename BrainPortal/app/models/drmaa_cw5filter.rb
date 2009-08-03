
#
# CBRAIN Project
#
# DrmaaCw5filter model as ActiveResource
#
# Original author: mathieu desrosiers
#
# $Id$
#
# this task do not properly handle multiples files selection as input, need to be fix
#

#A subclass of DrmaaTask to launch cw5filter.
class DrmaaCw5filter < DrmaaTask

  Revision_info="$Id$"

  #########################################################################
  #This method should indicate whether or not cw5filter requires 
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the cw5filter job is sent to the cluster.
  #########################################################################
  
  #See DrmaaTask.
  def self.has_args?
    true
  end
  
  #########################################################################
  #This method should return a hash containing the default arguments for
  # cw5filter. These can be used to set up the tasks/new form.
  #########################################################################
  
  #See DrmaaTask.
  def self.get_default_args(params = {}, saved_args = nil) 
        

        configuration_col = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("file:flt"))

       	unless filters = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("file:flt")) 
          raise "No filter specify"
        end

        unless probes = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("file:mls"))
          raise "No filter specify"
        end

    {
	:probes => probes, :filters => filters

	}
  end

  #########################################################################
  #This method actually launches the cw5filter job on the cluster, 
  # and returns the flash message to be displayed.
  #########################################################################
  
  #See DrmaaTask.
  def self.launch(params)
    flash = ""
    file_id = params[:file_ids]
    probe_id = params[:probe_id] 
    filter_id = params[:filter_id] 

     
    userfile = Userfile.find(file_id, :include  => :user)       
    task = DrmaaCw5filter.new
       
    task.user_id = params[:user_id]
    task.params = { :file_ids => file_id ,:probe_id => probe_id, :filter_id => filter_id }
    task.save
    userfile.addlog "Sent to Cw5filter, task #{task.bname_tid}"

    flash += "Started DrmaaCw5filter on file '#{userfile.name}'.\n"

    flash
  end
end

