
#
# CBRAIN Project
#
# DrmaaMincaverage model as ActiveResource
#
# Original author: 
#
# $Id$
#

#A subclass of DrmaaTask to launch mincaverage.
class DrmaaMincaverage < DrmaaTask

  Revision_info="$Id$"

  #########################################################################
  #This method should indicate whether or not mincaverage requires 
  # arguments in order to run. If so the tasks/new view will be rendered
  # before the mincaverage job is sent to the cluster.
  #########################################################################
  
  #See DrmaaTask.
  def self.has_args? 
    true
  end
  
  #########################################################################
  #This method should return a hash containing the default arguments for
  # mincaverage. These can be used to set up the tasks/new form.
  #########################################################################
  
  #See DrmaaTask.
  def self.get_default_args(params = {}, saved_args = nil)
    if saved_args
      args = saved_args
    else
      args = {}
      if params[:file_ids].size == 1
        args[:copy_header] = true
      else
        args[:copy_header] = false
      end
    end
    
    args
  end

  #########################################################################
  #This method actually launches the mincaverage job on the cluster, 
  # and returns the flash message to be displayed.
  #########################################################################
  
  #See DrmaaTask.
  def self.launch(params) 
    file_ids = params[:file_ids]
    
    if params[:args][:weights].all?{|k,v| v.blank?}
      params[:args].delete :weights
    end
                            
    if params[:args][:weights] && params[:args][:weights].any?{|k,v| v.blank?}
      cb_error "Number of weights set must equal the number of input files (or must all be null)."
    end
        
    unless params[:args][:weights].blank? || params[:args][:avg_dim].blank? || file_ids.size == 1
      cb_error "Only one input file allowed if average dimension and weights being used."
    end 
                    
    ma = DrmaaMincaverage.new
    filehash = {}
    file_ids.each_with_index{ |id, i| filehash[i] =  id}
    ma.user_id = params[:user_id]
    ma.description  = params[:description]
    ma.params = { :filelist => filehash, :out_name  => "average_#{Time.now.to_i}.mnc"}.merge params[:args]
    ma.save
    message = "Used for Mincaverage, task #{ma.bname_tid}"
    file_ids.each { |id| u=Userfile.find(id);u.addlog message if u }
    
    "Started mincaverage.\n"  #flash message
  end
  
  #See DrmaaTask.
  def self.save_options(params)
    params[:args]
  end
end

