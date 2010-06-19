
#
# CBRAIN Project
#
# Mincpik model
#
# Original author: 
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch mincpik.
class CbrainTask::Mincpik < CbrainTask::PortalTask

  Revision_info="$Id$"

  def self.default_launch_args #:nodoc:
    {

                :slice            => "",
                :scale            => "",
                :width            => "",
                :depth            => "",
                :image_range      => "",
                :image_color      => "",
                :slicing_options  => "",
                :image_format     => ""
                
    }
  end

  def final_task_list #:nodoc:
      params = self.params
      file_ids = params[:interface_userfile_ids]
      count = 0
      task_list = []
      file_ids.each do |file|
          userfile = Userfile.find(file)
          if((userfile.name=~/(\.mnc)/))
            count = count +1
            task = self.clone
            task.params[:mincfile_id]            = file
            task.params[:interface_userfile_ids] = [ file ]
            task.params[:out_name]               = "mincpik_#{count}_#{Time.now.to_i}.#{params[:image_format]}"
            task_list << task
          end
      end
      task_list
  end

  def untouchable_params_attributes #:nodoc:
    { :mincfile_id => true, :out_name => true, :outfile_id => true }
  end

end

