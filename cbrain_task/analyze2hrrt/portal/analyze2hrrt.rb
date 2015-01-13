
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

# Analyze2hrrt model
#
# Original author: Anton Zoubarev
#
# A subclass of PortalTask to launch analyze2hrrt.
class CbrainTask::Analyze2hrrt < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.default_launch_args #:nodoc:
    {
      :multiframe              => false,
      :output_collection_name  => "HrrtCollection_#{Time.now.to_i}",
      :number_of_frames        => 1
    }
  end

  def before_form #:nodoc:
    params        = self.params

    collections   = params[:interface_userfile_ids]
    cb_error "Error: need a single collection ID." if collections.size != 1

    collection_id = collections[0]
    collection = Userfile.find(collection_id)    
    unless collection && collection.is_a?(FileCollection)
      cb_error "Error: No collection found for id #{collection_id}"
    end

    ""
   end
    
  def after_form #:nodoc:
    params        = self.params
    collection_id = params[:interface_userfile_ids][0]
    params[:analyze_collection_id] = collection_id
    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :analyze_collection_id => true, :file_base => true, :hrrt_collection_id => true }
  end
  
end

