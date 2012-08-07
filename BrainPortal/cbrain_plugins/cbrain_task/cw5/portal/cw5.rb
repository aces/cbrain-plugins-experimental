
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

# A subclass of PortalTask to launch cw5.
# this task do not properly handle multiples files selection as input, need to be fix
#
# Original author: mathieu desrosiers
class CbrainTask::Cw5 < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.properties #:nodoc:
    {
      :no_presets       => true,
      :cannot_be_edited => true
    }
  end

  def before_form #:nodoc:
    params   = self.params
    user     = self.user

    unless configuration_col = Userfile.find_all_accessible_by_user(user, :conditions => ["(userfiles.name LIKE ?)", "%configuration%"])
      cb_error "No configuration found"
    end

    unless filters = Userfile.find_all_accessible_by_user(user, :conditions =>  ["(userfiles.name LIKE ?)", "%.flt"])
      cb_error "No filter specify"
    end

    probes = Userfile.find_all_accessible_by_user(user, :conditions => ["(userfiles.name LIKE ?)", "%.mls"])

    if probes.empty?
      cb_error "No filter specify"
    end

    params.merge!({ :probes => probes, :filters => filters, :configuration_col => configuration_col })

    ""
  end

  def after_form #:nodoc:

    file_ids          = self.params[:interface_userfile_ids][0]
    params[:file_ids] = file_ids # bad var name....

    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :file_ids => true, :opticresult_id => true }
  end

end

