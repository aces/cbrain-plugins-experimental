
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

# A subclass of PortalTask to launch mincpik.
class CbrainTask::Mincpik < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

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
            task = self.dup # not .clone, as of Rails 3.1.10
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

