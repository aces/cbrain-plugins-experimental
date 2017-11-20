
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

# This class runs the CIVET pipeline on one or several
# t1 MINC files, producing one CivetOutput result per
# input file (one subject only).
#
# Original author: Natacha Beck
#
# A subclass of CbrainTask to launch MethylationPipeline.
class CbrainTask::MethylationPipeline < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.default_launch_args #:nodoc:
    {}
  end

  def before_form #:nodoc:
    params = self.params

    ids    = params[:interface_userfile_ids]
    files  = Userfile.where(id: ids).all.to_a
    cb_error "Error: this task run on a FileCollection" unless files.size == 1 && files[0].is_a?(FileCollection)

    ""
  end


  def after_form #:nodoc:
    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :inputfile_id => true, :outputfile_id => true}
  end

end

