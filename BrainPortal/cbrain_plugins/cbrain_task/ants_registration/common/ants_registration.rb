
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

class CbrainTask::AntsRegistration

  # TODO have a better way to handle errors for bourreau and portal
  def validate_options #:nodoc:

    errors = {}

    should_be_integer = [ :metric_weight1,     :number_of_bins1,
                          :convergence_m1,     :convergence_n1,     :convergence_o1,
                          :smoothing_sigma_m1, :smoothing_sigma_n1, :smoothing_sigma_o1,
                          :shrink_factors_m1,  :shrink_factors_n1,  :shrink_factors_o1,

                          :metric_weight2,     :number_of_bins2,
                          :convergence_m2,     :convergence_n2,     :convergence_o2,
                          :smoothing_sigma_m2, :smoothing_sigma_n2, :smoothing_sigma_o2,
                          :shrink_factors_m2,  :shrink_factors_n2,  :shrink_factors_o2,
                        ]

    # Validation of each option that should be an integer
    should_be_integer.each do |v|
      errors[v] = "is not an integer." if params[v] !~ /^\d+$/
    end

    # Validation of 'Dimensionality'
    errors[:dimensionality] = "invalid dimension (accepted: 2 or 3)." if params[:dimensionality]         !~ /^(2|3)$/

    # Validation of 'fixed_image_id'
    errors[:fixed_image_id] = "invalid file selection."                         if !params[:fixed_image_id].presence

    # Validation of 'Initial moving transform'
    errors[:initialization_feature] = "invalid initialization feature (accepted: 0, 1 or 2)." if params[:initialization_feature] !~ /^(0|1|2)$/

    # Validation of 'metric*'
    errors[:metric1] = "invalid metric should be MI or Mattes."                if params[:metric1] !~ /^(CC|Mattes)$/i
    errors[:metric2] = "invalid metric should be MI or Mattes."                if params[:metric1] !~ /^(CC|Mattes)$/i

    # Validation of 'transform*'
    errors[:transform1] = "invalid transform should be Rigid or Affine or CompositeAffine
                                                                      or Similarity or Translation or SyN." if params[:transform1] !~ /^(Rigid|Affine|CompositeAffine|Similarity|Translation|SyN)$/i
    errors[:transform1] = "invalid transform should be Rigid or Affine or CompositeAffine
                                                                      or Similarity or Translation or SyN." if params[:transform2] !~ /^(Rigid|Affine|CompositeAffine|Similarity|Translation|SyN)$/i


    # Validation of 'smoothing_sigma_units*'
    errors[:smoothing_sigma_units1] = "should be 'vox' or 'mm'."               if params[:smoothing_sigma_units1] !~ /^(vox|mm)$/
    errors[:smoothing_sigma_units2] = "should be 'vox' or 'mm'."               if params[:smoothing_sigma_units2] !~ /^(vox|mm)$/

    # Validation of 'use_estimate_rate*'
    errors[:use_estimate_rate1] = "should be 0 or 1."                          if params[:use_estimate_rate1]     !~ /^(0|1)$/
    errors[:use_estimate_rate2] = "should be 0 or 1."                          if params[:use_estimate_rate2]     !~ /^(0|1)$/

    # Validation of 'gradient_step*'
    float_regex = '\d*\.?\d+([eE][-+]?\d+)?'
    errors[:gradient_step1] = "is not a float."                               if params[:gradient_step1] !~ /^#{float_regex}$/io
    errors[:gradient_step2] = "is not a float."                               if params[:gradient_step2] !~ /^#{float_regex}$/io


    # Validation of 'Prefix' and 'Output'
    errors[:prefix]      = "contains some unacceptable characters."      unless params[:prefix].blank?      || is_legal_output_name?(params[:output_name])
    errors[:output_name] = "contains some unacceptable characters."      unless params[:output_name].blank? || is_legal_output_name?(params[:output_name])

    errors
  end

  def is_legal_output_name?(output_name) #:nodoc:
    output_name ||= params[:output_name]
    return Userfile.is_legal_filename?(output_name)
  end

  def pretty_name #:nodoc:
    "ANTS Registration"
  end


  def pretty_params_names #:nodoc:
    {
      :dimensionality         => "Dimensionality",
      :fixed_image_id         => "Fixed image",
      :initialization_feature => "Initialization feature",

      :metric1                => "Metric for first transform",
      :metric_weight1         => "Metric weight for first transform",
      :number_of_bins1        => "Number of bins for first transform",
      :transform1             => "First transform",
      :gradient_step1         => "Gradient step for first transform",
      :convergence_m1         => "M convergence for first transform",
      :convergence_n1         => "N convergence for first transform",
      :convergence_o1         => "O convergence for first transform",
      :smoothing_sigma_m1     => "M smoothing sigma for first transform",
      :smoothing_sigma_n1     => "N smoothing sigma for first transform",
      :smoothing_sigma_o1     => "O smoothing sigma for first transform",
      :smoothing_sigma_units1 => "Smoothing sigma units for first transform",
      :shrink_factors_m1      => "M shrink factor for first transform",
      :shrink_factors_n1      => "N shrink factor for first transform",
      :shrink_factors_o1      => "O shrink factor for first transform",
      :use_estimate_rate1     => "Use estimate rate for first transform",

      :metric2                => "Metric for second transform",
      :metric_weight2         => "Metric weight for second transform",
      :number_of_bins2        => "Number of bins for second transform",
      :transform2             => "First transform",
      :gradient_step2         => "Gradient step for second transform",
      :convergence_m2         => "M convergence for second transform",
      :convergence_n2         => "N convergence for second transform",
      :convergence_o2         => "O convergence for second transform",
      :smoothing_sigma_m2     => "M smoothing sigma for second transform",
      :smoothing_sigma_n2     => "N smoothing sigma for second transform",
      :smoothing_sigma_o2     => "O smoothing sigma for second transform",
      :smoothing_sigma_units2 => "Smoothing sigma units for second transform",
      :shrink_factors_m2      => "M shrink factor for second transform",
      :shrink_factors_n2      => "N shrink factor for second transform",
      :shrink_factors_o2      => "O shrink factor for second transform",
      :use_estimate_rate2     => "Use estimate rate for second transform",

      :prefix                 => "Prefix name",
      :output_name            => "Output directory name",

    }
  end

end

