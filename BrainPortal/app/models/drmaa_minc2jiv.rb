
#
# CBRAIN Project
#
# DrmaaTask models as ActiveResource
#
# Original author: Pierre Rioux
#
# $Id$
#

class DrmaaMinc2jiv < DrmaaTask

  Revision_info="$Id$"
  
  def self.has_args?
    false
  end
  
  def self.launch(params = {})
    file_ids = params[:file_ids]
    flash = ""
    
    file_ids.each do |id|
      userfile = Userfile.find(id, :include  => :user)
      mj = DrmaaMinc2jiv.new
      mj.user_id = userfile.user.id
      mj.params = { :mincfile_id => id }
      mj.save
      
      flash += "Started Minc2Jiv on file '#{userfile.name}'.\n"
    end
    
    flash
  end

end

