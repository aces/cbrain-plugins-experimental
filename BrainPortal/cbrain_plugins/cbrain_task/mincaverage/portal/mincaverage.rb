
#
# CBRAIN Project
#
# Mincaverage model
#
# Original author: 
#
# $Id$
#

#A subclass of PortalTask to launch mincaverage.
class CbrainTask::Mincaverage < PortalTask

  Revision_info=CbrainFileRevision[__FILE__]

  def before_form #:nodoc:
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
                    
    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :out_name => true, :outfile_id => true, :sdfile_id => true }
  end
  
end

