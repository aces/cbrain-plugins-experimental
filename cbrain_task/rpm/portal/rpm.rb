
#
# CBRAIN Project
#
# Copyright (C) 2008-2012
# The Royal Institution for the Advancement of Learning
# McGill University
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.  
#

# A subclass of PortalTask to launch rpm.
class CbrainTask::Rpm < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  # Advanced features
  def self.properties #:nodoc:
    {
     :i_save_my_tasks_in_final_task_list => true
    }
  end

  def self.default_launch_args #:nodoc:
    {
     :number_of_subtasks => 10,
     :output_filename => "RPM_H001"
    }
  end

  def before_form #:nodoc:
    params = self.params
    file_ids = params[:interface_userfile_ids] || []
    file_ids.each do |id|
      params[:cpt_ref_file_id]    = id if Userfile.find(id).name =~ /.*\.cpt/
      params[:img_collection_id]  = id if Userfile.find(id).is_a?(FileCollection)
    end
    cb_error "We need to be provided with one '.cpt' file and one FileCollection." if
      params[:cpt_ref_file_id].blank? || params[:img_collection_id].blank? or file_ids.size != 2
    ""
  end

  def final_task_list #:nodoc:
    params = self.params
    number_of_subtasks = params[:number_of_subtasks].to_i 
    
    rpm_combiner = self.dup # not .clone, as of Rails 3.1.10 #CbrainTask::Rpm.new
    rpm_combiner.status='New'
    rpm_combiner.params = params.merge({
      :rpm_task_type      => 'combiner',
      :number_of_subtasks => number_of_subtasks
    })

    img_collection = FileCollection.find(params[:img_collection_id])
    file_names = img_collection.list_files.map(&:name)
    # Use random file of a collection.
    image_filename = File.basename(file_names[0], '.hdr') # strip .hdr if present this leaves us with filename.i 
    # We'll need it during cluster_commands stage.

    shared_workdir_tid = nil

    task_list = []
    number_of_subtasks.times do |i| 
      rpm_subtask = self.dup # not .clone, as of Rails 3.1.10 #CbrainTask::Rpm.new
      rpm_subtask.status = 'New'
      rpm_subtask.params = params.merge({
        :rpm_task_type     => 'subtask',
        :image_filename    => image_filename,
        :subtask_id        => i,
        :number_of_subtasks => number_of_subtasks
      })
      
      # All subtasks will share workdir with 1st task.
      if i == 0
        rpm_subtask.save!
        shared_workdir_tid = rpm_subtask.id 
      else
        rpm_subtask.share_workdir_with(shared_workdir_tid, "Queued")         
        rpm_subtask.save!
      end
      rpm_combiner.add_prerequisites_for_setup(rpm_subtask.id, "Completed")

      task_list << rpm_subtask
    end
        
    rpm_combiner.share_wd_tid = shared_workdir_tid
    rpm_combiner.save!

    task_list << rpm_combiner
    
    task_list # they're all saved anyway at this point.
  end

  def untouchable_params_attributes #:nodoc:
    { :rpm_task_type => true, :image_filename => true, :subtask_id => true, :rpm_task_type => true, :results_collection_id => true}
  end
 
end

