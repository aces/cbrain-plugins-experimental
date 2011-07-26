#
# CBRAIN Project
#
# PortalTask model Rriplsnpairs1
#
# Original author: 
#
# $Id$
#

# A subclass of CbrainTask to launch Rriplsnpairs1.
class CbrainTask::Rriplsnpairs1 < PortalTask

  Revision_info=CbrainFileRevision[__FILE__]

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

