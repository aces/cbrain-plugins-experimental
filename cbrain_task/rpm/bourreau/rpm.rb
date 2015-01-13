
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

# A subclass of ClusterTask to run RPM.
#
# Original author: Anton Zoubarev
class CbrainTask::Rpm < ClusterTask

   Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

   include RestartableTask # This task is naturally restartable
   include RecoverableTask # This task is naturally recoverable

   # Workdir structure:
   # - ./ref.cpt
   # - ./inputImage/   -- collection of hrrt frames and headers
   # - ./output/       -- will have 3 result files with BP, R1 and k2.
   def setup #:nodoc:
      task_type = self.params[:rpm_task_type]

      cpt_ref_file_id   = self.params[:cpt_ref_file_id]
      img_collection_id = self.params[:img_collection_id]
      cpt_ref_file    = Userfile.find(cpt_ref_file_id)
      img_collection  = Userfile.find(img_collection_id)

      if task_type == 'subtask' and params[:subtask_id] == 0
         cpt_ref_file.sync_to_cache
         img_collection.sync_to_cache

         safe_symlink(cpt_ref_file.cache_full_path.to_s, "ref.cpt")
         safe_symlink(img_collection.cache_full_path.to_s, "inputImage")

         safe_mkdir("output", 0700)
      end

      self.results_data_provider_id ||= cpt_ref_file.data_provider_id

      true
   end

   def cluster_commands #:nodoc:
      task_type  = self.params[:rpm_task_type]

      if task_type=='combiner'
         command_line_bp = "cat"
         command_line_r1 = "cat"
         command_line_k2 = "cat"

         number_of_subtasks = self.params[:number_of_subtasks]
         # Combiner task
         number_of_subtasks.times { |i|
            command_line_bp += " part_#{i}_RPM_BP.i"
            command_line_r1 += " part_#{i}_RPM_R1.i"
            command_line_k2 += " part_#{i}_RPM_k2.i"
         }
         command_line_bp += " > ./output/rpm_out_bp.i"
         command_line_r1 += " > ./output/rpm_out_r1.i"
         command_line_k2 += " > ./output/rpm_out_k2.i"
         return ["#{command_line_bp}",
                 "#{command_line_r1}",
                 "#{command_line_k2}"]
      else
         command_line = ""
         image_filename     = self.params[:image_filename]
         subtask_id         = self.params[:subtask_id]
         number_of_subtasks = self.params[:number_of_subtasks]
         # Regular subtask. /home/azoubare/parallelRPM/bin
         # $RPM_DIR is a hopefully temporary solution to the problem with
         # compiled MATLAB scripts where some compiler versions produce code that
         # requires absolute path to be specified when running the executable.
         command_line += "$RPM_DIR/RPM_SUBTASK #{subtask_id} #{number_of_subtasks} 'ref.cpt' './inputImage/#{image_filename}'"
         self.addlog("RPM task command line: #{command_line}")
         return ["#{command_line}"]
      end
   end

   def save_results #:nodoc:

     # Nothing to save if we're a worker
     task_type = self.params[:rpm_task_type]
     return true if task_type != 'combiner'

     cpt_ref_file_id   = self.params[:cpt_ref_file_id]
     img_collection_id = self.params[:img_collection_id]
     cpt_ref_file    = Userfile.find(cpt_ref_file_id)
     img_collection  = Userfile.find(img_collection_id)

     unless (  File.exists?("./output/rpm_out_bp.i") ||
               File.exists?("./output/rpm_out_r1.i") ||
               File.exists?("./output/rpm_out_k2.i")
            )
       self.addlog("Could not find result file(s).")
       return false
     end

     results_collection = safe_userfile_find_or_new(FileCollection,
        :name             => self.params[:output_filename],
        :data_provider_id => self.results_data_provider_id
     )

     unless results_collection.save
        self.addlog("Could not save result files '#{results_collection.name}'.")
        params.delete(:results_collection_id)
        return false
     end

     results_collection.cache_copy_from_local_file("output")
     results_collection.move_to_child_of(cpt_ref_file)

     params[:results_collection_id] = results_collection.id
     self.addlog_to_userfiles_these_created_these([ cpt_ref_file, img_collection ], [ results_collection ])

     return true
   end

end

