
#
# CBRAIN Project
#
# DrmaaTask models as ActiveResource
#
# Original author: Pierre Rioux
#
# $Id$
#

#A subclass of DrmaaTask to launch minc2jiv.
class DrmaaMinc2jiv < DrmaaTask

  Revision_info="$Id$"
  
  #See DrmaaTask.
  def self.has_args? 
    false
  end
  
  #See DrmaaTask.
  def self.launch(params = {}) 
    file_ids = params[:file_ids]
    flash = ""
    
    file_ids.each do |id|
      userfile = Userfile.find(id, :include  => :user)
      mj = DrmaaMinc2jiv.new
      mj.user_id = params[:user_id]
      mj.description  = params[:description]
      mj.params = { :mincfile_id => id }
      mj.save
      
      userfile.addlog "Started Minc2Jiv, task #{mj.bname_tid}"
      
      flash += "Started Minc2Jiv on file '#{userfile.name}'.\n"
    end
    
    flash
  end

end

