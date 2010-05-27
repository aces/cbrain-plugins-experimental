
#
# CBRAIN Project
#
# Minc2jiv model
#
# Original author: Pierre Rioux
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch minc2jiv.
class CbrainTask::Minc2jiv < CbrainTask::PortalTask

  Revision_info="$Id$"
  
  def final_task_list #:nodoc:
    file_ids = params[:interface_userfile_ids]
    
    task_list = []
    file_ids.each do |id|
      mj = self.clone
      mj.params[:mincfile_id] = id
      task_list << mj
    end
    task_list
  end

end

