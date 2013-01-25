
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

# A subclass of PortalTask to launch minc2jiv.
class CbrainTask::Minc2jiv < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.properties #:nodoc:
    { :no_presets => true, :use_parallelizer => true }
  end
  
  def final_task_list #:nodoc:
    file_ids = params[:interface_userfile_ids]
    
    task_list = []
    file_ids.each do |id|
      mj = self.dup # not .clone, as of Rails 3.1.10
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

