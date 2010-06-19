
#
# CBRAIN Project
#
# Mincmath model
#
# Original author:
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch mincmath.
class CbrainTask::Mincmath < CbrainTask::PortalTask

  Revision_info="$Id$"

  def self.default_launch_args #:nodoc:
    {
      :add                      => true,       # -add together files
      :nocheck_dimensions       => true
    }
  end

  def untouchable_params_attributes #:nodoc:
    { :out_name => true, :outfile_id => true }
  end

end

