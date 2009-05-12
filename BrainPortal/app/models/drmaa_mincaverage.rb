
#
# CBRAIN Project
#
# DrmaaTask models as ActiveResource
#
# Original author: Pierre Rioux
#
# $Id$
#

class DrmaaMincaverage < DrmaaTask

  Revision_info="$Id$"
  
  def self.has_args?
    false
  end
  
  def self.launch(params = {})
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
