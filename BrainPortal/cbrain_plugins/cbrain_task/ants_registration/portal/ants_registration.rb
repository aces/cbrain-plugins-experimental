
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

# A subclass of CbrainTask to launch AntsRegistration.
class CbrainTask::AntsRegistration < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.default_launch_args #:nodoc:
    { :dimensionality         => "3",

      :initialization_feature => "1",

      :metric1                => "Mattes",
      :transform1             => "Affine",
      :smoothing_sigma_units1 => "vox",
      :use_estimate_rate1     => "1",

      :metric2                => "Mattes",
      :transform2             => "SyN",
      :smoothing_sigma_units2 => "vox",
      :use_estimate_rate2     => "1",

      :prefix                 => "antsRegistration",
      :output_name            => "",
    }
  end

  def before_form #:nodoc:
    params    = self.params
    file_ids  = params[:interface_userfile_ids]

    cb_error "Error: You must select exactly 2 files" unless file_ids.size == 2

    file_ids.each do |id|
      u = Userfile.find(id)
      cb_error "Error: '#{u.name}' does not seem to be a single file."             unless u.is_a?(SingleFile)
    end

    ""
  end

  def after_form #:nodoc:
    errors = validate_options

    errors.each do |param, message|
      params_errors.add(param, message)
    end

    # Define ids of moving image
    file_ids                  = params[:interface_userfile_ids]
    params[:moving_image_ids] = file_ids.reject {|x| x == params[:fixed_image_id]}

    ""
  end

  def untouchable_params_attributes #:nodoc:
    {
      :fixed_image_name           => true,
      :fixed_image_id             => true,
      :moving_image_name          => true,
      :moving_image_ids           => true,
      :output_name_with_id        => true,
      :antsregistration_output_id => true,
    }
  end

end

