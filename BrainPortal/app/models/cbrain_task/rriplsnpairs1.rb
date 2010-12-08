#
# CBRAIN Project
#
# PortalTask model Rriplsnpairs1
#
# Original author: 
#
# $Id: portal_task_model.rb 1220 2010-07-06 20:01:01Z prioux $
#

# A subclass of CbrainTask to launch Rriplsnpairs1.
class CbrainTask::Rriplsnpairs1 < PortalTask

  Revision_info="$Id: portal_task_model.rb 1220 2010-07-06 20:01:01Z prioux $"

  def self.default_launch_args #:nodoc:
    {
	 :n_ra_xxxxM => "1024M",
	  :p_ra_xxxxM => "1024M"
    }
  end
  
  def before_form
    params = self.params
   
   "" 
    
  end

  def after_form #:nodoc:
    params = self.params

return ""

end
end

