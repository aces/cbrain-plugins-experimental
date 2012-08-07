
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

# A subclass of PortalTask to launch minc2analyze.
#
# Original author: Anton Zoubarev
class CbrainTask::Minc2analyze < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:
  
  def self.default_launch_args #:nodoc:
    {
      :type                    => 0,
      :output_collection_name  => "AnalyzeCollection_#{Time.now.to_i}",
      :number_of_frames        => 1
    }
  end
  
  def before_form #:nodoc:
    params = self.params
    collections = params[:interface_userfile_ids] || []
    cb_error "This program must be run on one FileCollection." unless collections.size == 1
    input_collection_id = collections[0]
    input_collection = Userfile.find(input_collection_id)    

    unless input_collection && input_collection.is_a?(FileCollection)
      cb_error "Error: No collection found for id #{input_collection_id}"
    end
    ""
  end
    
  def after_form #:nodoc:
    params = self.params

    input_collection_id = params[:interface_userfile_ids][0]
    params[:minc_collection_id] = input_collection_id

    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :minc_collection_id => true, :file_name => true, :analyze_collection_id => true }
  end
  
end

