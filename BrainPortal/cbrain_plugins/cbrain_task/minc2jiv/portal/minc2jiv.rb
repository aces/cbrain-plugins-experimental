
#
# CBRAIN Project
#
# Minc2jiv model
#
# Original author: Pierre Rioux
#
# $Id$
#

#A subclass of PortalTask to launch minc2jiv.
class CbrainTask::Minc2jiv < PortalTask

  Revision_info=CbrainFileRevision[__FILE__]

  def self.properties #:nodoc:
    { :no_presets => true, :use_parallelizer => true }
  end
  
  def final_task_list #:nodoc:
    file_ids = params[:interface_userfile_ids]
    
    task_list = []
    file_ids.each do |id|
      mj = self.clone
      mj.params[:mincfile_id]            = id
      mj.params[:interface_userfile_ids] = [ id ]
      task_list << mj
    end
    task_list
  end

  def untouchable_params_attributes #:nodoc:
    { :mincfile_id => true, :jiv_file_id => true }
  end

end

