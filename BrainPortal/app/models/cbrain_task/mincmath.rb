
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

  def after_form #:nodoc:

    params = self.params

    file_ids = params[:interface_userfile_ids]

    filehash = {}
    file_ids.each_with_index{ |id, i| filehash[i] =  id}

    params.merge!({:filelist => filehash, :out_name  => "mincmath_#{Time.now.to_i}.mnc" })

    ""
  end
end

