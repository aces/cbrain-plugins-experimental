
#
# CBRAIN Project
#
# DrmaaCw5filter model as ActiveResource
#
# Original author: mathieu desrosiers
#
# $Id: model.rb 207 2009-05-14 19:37:44Z tsherif $
#
# this task do not properly handle multiples files selection as input, need to be fix

class DrmaaCw5filter < DrmaaTask

  Revision_info="$Id: model.rb 207 2009-05-14 19:37:44Z tsherif $"

  #########################################################################
  #This method should indicate whether or not cw5filter requires 
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the cw5filter job is sent to the cluster.
  #########################################################################
  def self.has_args?
    true
  end
  
  #########################################################################
  #This method should return a hash containing the default arguments for
  # cw5filter. These can be used to set up the tasks/new form.
  #########################################################################
  def self.get_default_args(params = {})
        
        filters = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("file:flt"))
        probes = Userfile.find(:all, :conditions => Userfile.convert_filters_to_sql_query("file:mls"))


    {
	:probes => probes, :filters => filters

	}
  end

  #########################################################################
  #This method actually launches the cw5filter job on the cluster, 
  # and returns the flash message to be displayed.
  #########################################################################
  def self.launch(params)
    flash = "Flash[:notice] message."

      file_ids = params[:file_ids]
                
    ma = DrmaaMincmath.new
    filehash = {}
    file_ids.each_with_index{ |id, i| filehash[i] =  id}
    ma.user_id = Userfile.find(file_ids[0], :include  => :user).user.id
    ma.params = { :filelist => filehash, :out_name  => "mincmath_#{Time.now.to_i}.mnc" }.merge params[:args]
    ma.save
    
  end
end

