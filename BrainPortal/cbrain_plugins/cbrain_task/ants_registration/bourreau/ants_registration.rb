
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

# A subclass of ClusterTask to run AntsRegistration.
#
# Original author: Natacha Beck
class CbrainTask::AntsRegistration < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:


  include RestartableTask # This task is naturally restartable
  include RecoverableTask # This task is naturally recoverable, almost! See recover_from_cluster_failure() below.

  def setup #:nodoc:
    params = self.params

    userfile_ids  = params[:interface_userfile_ids] || []
    userfiles     = Userfile.find_all_by_id(userfile_ids)
    userfiles.each do |userfile|
      self.addlog("Preparing input file '#{userfile.name}'")
      userfile.sync_to_cache
      cache_path = userfile.cache_full_path
      self.safe_symlink(cache_path, userfile.name)
    end

    output_name_with_id  = "#{params[:output_name]}-#{self.run_id}"
    safe_mkdir("#{output_name_with_id}", 0700)
    params[:output_name_with_id] = output_name_with_id

    self.results_data_provider_id ||= userfiles.first.data_provider_id

    true
  end

  def job_walltime_estimate #:nodoc:
    6.hours
  end

  def cluster_commands #:nodoc:
    params       = self.params

    errors       = validate_options
    errors.each do |param, message|
      pretty_name = pretty_params_names[param]
      cb_error "#{pretty_name} #{message}"
    end

    fixed_image  = Userfile.find(params[:fixed_image_id]).name.bash_escape
    # TODO only handle the first one for the moment.
    moving_image = Userfile.find(params[:moving_image_ids].first).name.bash_escape
    output       = "#{params[:output_name_with_id]}/#{params[:prefix]}".bash_escape

    command_line =  "antsRegistration -d #{params[:dimensionality].bash_escape} -r [#{fixed_image},#{moving_image},#{params[:initialization_feature].bash_escape}]"
    command_line += " -m #{params[:metric1].bash_escape}[#{fixed_image},#{moving_image},#{params[:metric_weight1].bash_escape},#{params[:number_of_bins1].bash_escape}] -t #{params[:transform1].bash_escape}[#{params[:gradient_step1].bash_escape}] -c #{params[:convergence_m1].bash_escape}x#{params[:convergence_n1].bash_escape}x#{params[:convergence_o1].bash_escape} -s #{params[:smoothing_sigma_m1].bash_escape}x#{params[:smoothing_sigma_n1].bash_escape}x#{params[:smoothing_sigma_o1].bash_escape}#{params[:smoothing_sigma_units1].bash_escape} -f #{params[:shrink_factors_m1].bash_escape}x#{params[:shrink_factors_n1].bash_escape}x#{params[:shrink_factors_o1].bash_escape} -l #{params[:use_estimate_rate1].bash_escape}"
    command_line += " -m #{params[:metric2].bash_escape}[#{fixed_image},#{moving_image},#{params[:metric_weight2].bash_escape},#{params[:number_of_bins2].bash_escape}] -t #{params[:transform2].bash_escape}[#{params[:gradient_step2].bash_escape}] -c #{params[:convergence_m2].bash_escape}x#{params[:convergence_n2].bash_escape}x#{params[:convergence_o2].bash_escape} -s #{params[:smoothing_sigma_m2].bash_escape}x#{params[:smoothing_sigma_n2].bash_escape}x#{params[:smoothing_sigma_o2].bash_escape}#{params[:smoothing_sigma_units2].bash_escape} -f #{params[:shrink_factors_m2].bash_escape}x#{params[:shrink_factors_n2].bash_escape}x#{params[:shrink_factors_o2].bash_escape} -l #{params[:use_estimate_rate2].bash_escape}"
    command_line += " -o [#{output}]"

    [ command_line ]
  end

  def save_results #:nodoc:
    params          = self.params

    output_name_with_id = params[:output_name_with_id]
    file_collection = safe_userfile_find_or_new(FileCollection,
      :name             => output_name_with_id,
      :data_provider_id => self.results_data_provider_id
    )
    file_collection.cache_copy_from_local_file(output_name_with_id)
    file_collection.save!

    self.addlog("Saved new collection #{output_name_with_id}")

    params[:antsregistration_output_id] = file_collection.id

    fixed_image  = Userfile.find(params[:fixed_image_id])
    # TODO only handle the first one for the moment.
    moving_image = Userfile.find(params[:moving_image_ids].first)

    file_collection.move_to_child_of(moving_image)
    self.addlog_to_userfiles_these_created_these( [fixed_image, moving_image], [ file_collection ] )

    true
  end

end

