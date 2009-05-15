
#
# CBRAIN Project
#
# DrmaaMincaverage model as ActiveResource
#
# Original author: 
#
# $Id: model.rb 207 2009-05-14 19:37:44Z tsherif $
#

class DrmaaMincaverage < DrmaaTask

  Revision_info="$Id: model.rb 207 2009-05-14 19:37:44Z tsherif $"

  #########################################################################
  #This method should indicate whether or not mincaverage requires 
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the mincaverage job is sent to the cluster.
  #########################################################################
  def self.has_args?
    true
  end
  
  #########################################################################
  #This method should return a hash containing the default arguments for
  # mincaverage. These can be used to set up the tasks/new form.
  #########################################################################
  def self.get_default_args(params = {})
    {}
  end

  #########################################################################
  #This method actually launches the mincaverage job on the cluster, 
  # and returns the flash message to be displayed.
  #########################################################################
  def self.launch(params)
    file_ids = params[:file_ids]
        
    ma = DrmaaMincaverage.new
    filehash = {}
    file_ids.each_with_index{ |id, i| filehash[i] =  id}
    ma.user_id = Userfile.find(file_ids[0], :include  => :user).user.id
    ma.params = { :filelist => filehash, :out_name  => "average_#{Time.now.to_i}.mnc" }
    ma.save
    
    "Started mincaverage.\n"  #flash message
  end
end

