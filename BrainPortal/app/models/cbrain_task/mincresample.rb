
#
# CBRAIN Project
#
# Mincresample model
#
# Original author:
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch mincresample.
class CbrainTask::Mincresample < CbrainTask::PortalTask

  Revision_info="$Id$"

  def self.default_launch_args #:nodoc:
    {
      :mincfile_id         => nil,
      :transformation      => false,
      :transformation_id   => nil,
      :sinc                => false,
      :like                => false,
      :like_id             => nil
    }
  end

  def final_task_list #:nodoc:
    params   = self.params
    file_ids = params[:interface_userfile_ids]

    likefile = ""

    likeid = params[:like_id]
    unless likeid.blank?
      likefile = Userfile.find(likeid).name
    end

    count = 0

    task_list = []
    file_ids.each do |file|
      userfile = Userfile.find(file)
      next if userfile.name !~ /\.mnc/ || userfile.name == likefile # ignore this one
      count = count +1
      task = self.clone
      task.params[:mincfile_id]            = file
      task.params[:interface_userfile_ids] = [ file ]
      task.params[:out_name]               = "mincresample_#{count}_#{Time.now.to_i}.mnc"
      task_list << task
    end

    task_list
  end

  def untouchable_params_attributes #:nodoc:
    { :mincfile_id => true, :out_name => true, :outfile_id => true }
  end

end
