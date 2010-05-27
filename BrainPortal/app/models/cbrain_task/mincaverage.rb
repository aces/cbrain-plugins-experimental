
#
# CBRAIN Project
#
# Mincaverage model
#
# Original author: 
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch mincaverage.
class CbrainTask::Mincaverage < CbrainTask::PortalTask

  Revision_info="$Id$"

  def before_form
    params   = self.params
    file_ids = params[:interface_userfile_ids]
  
    params[:weights] = {}
    file_ids.each do |id|
      params[:weights][id.to_s] = ""
    end
    ""
  end

  def after_form #:nodoc:
    params   = self.params
    file_ids = params[:interface_userfile_ids]
    
    if params[:weights].all?{|k,v| v.blank?}
      params.delete :weights
    end
                            
    if params[:weights] && params[:weights].any?{|k,v| v.blank?}
      cb_error "Number of weights set must equal the number of input files (or must all be null)."
    end
        
    unless params[:weights].blank? || params[:avg_dim].blank? || file_ids.size == 1
      cb_error "Only one input file allowed if average dimension and weights being used."
    end 
                    
    filehash = {}
    file_ids.each_with_index{ |id, i| filehash[i] = id }

    params.merge!({ :filelist => filehash, :out_name  => "average_#{Time.now.to_i}.mnc"})
    
    ""
  end
  
end

