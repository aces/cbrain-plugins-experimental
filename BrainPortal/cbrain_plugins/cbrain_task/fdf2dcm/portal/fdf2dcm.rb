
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

# A subclass of CbrainTask to launch Fdf2dcm.
#
# Original author: Ronghai Tu
class CbrainTask::Fdf2dcm < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.porperties #:nodoc:
    { :no_presets => true }
  end

  def self.default_launch_args #:nodoc:
    {}
  end

  def before_form #:nodoc:
    params = self.params
    collections    = params[:interface_userfile_ids] || {}
    cb_error "Error: this Fdf2dcm tool must be run on one FileCollection." unless collections.size == 1
    collection_id =  collections[0]
    collection = Userfile.find(collection_id)
    cb_error "Error: this Fdf2dcm tool can run on one FileCollections." unless collection && collection.is_a?(FileCollection)
    ""
  end
  
  def after_form #:nodoc:
    params =self.params
    collection_id = params[:interface_userfile_ids][0]
    self.params[:fdf_colid] = collection_id
    ""
  end                 
 
 
  def untouchtable_params_attributes #:nodoc:
    { :fdf_colid => true, :created_dcmfile_ids => true}
  end
 
end

