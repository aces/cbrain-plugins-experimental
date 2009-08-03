# CBRAIN Project
#
# DrmaaCw5filter model as ActiveResource
#
# Original author: mathieu desrosiers
#
# $Id$
#
# this task do not properly handle multiples files selection as input, need to be fix

#A subclass of DrmaaTask to launch cw5.
class DrmaaCw5 < DrmaaTask

  Revision_info="$Id$"

#--
#valider qu<il y ai au moins un fichier ssdcna dans le repertoire config
#generaliser pour plusieurs collections soumisent en meme temps
#++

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
        file_ids = params[:file_ids]
        
        unless configuration_col = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("name:configuration"))
          raise "No configuration found"
        end
        
       	unless filters = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("file:flt")) 
        #if filters.empty?
          raise "No filter specify"
        end

        probes = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("file:mls"))

	      if probes.empty?
          raise "No filter specify"
        end


    {
	:probes => probes, :filters => filters, :configuration_col => configuration_col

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
    configuration_col_id = params[:configuration_col_id]

     
    userfile = Userfile.find(file_id, :include  => :user)       
    task = DrmaaCw5.new
       
    task.user_id = params[:user_id]
    task.params = { :file_ids => file_id ,:probe_id => probe_id, :filter_id => filter_id, :configuration_col_id => configuration_col_id }
    task.save
    userfile.addlog "Sent to Cw5 Pipeline, task ID #{task.bname_tid}"

    flash += "Started DrmaaCw5 Pipeline on file '#{userfile.name}'.\n"
    flash
  end
end

