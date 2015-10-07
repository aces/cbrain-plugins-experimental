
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
# A subclass of CbrainTask::ClusterTask to run MethylationPipeline.
class CbrainTask::MethylationPipeline < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  include RestartableTask
  include RecoverableTask

  def setup #:nodoc:

    inputfile_id          = params[:interface_userfile_ids].first
    params[:inputfile_id] = inputfile_id
    inputfile             = Userfile.find(inputfile_id)
    unless inputfile
      self.addlog("Could not find active record entry for file #{inputfile_id}")
      return false
    end
    self.addlog("Synchronizing file #{inputfile.name}")
    inputfile.sync_to_cache
    cache_path = inputfile.cache_full_path
    safe_symlink(cache_path, "#{inputfile.name}")
    self.results_data_provider_id ||= inputfile.data_provider_id

    true
  end

  def job_walltime_estimate #:nodoc:
    return 2.hours
  end

  def cluster_commands #:nodoc:

    input_name     = Userfile.find(params[:inputfile_id]).name
    exclude_sample = params[:exclude_sample];

    output_name = "methylation_450k_pipeline_#{self.run_id}"
    params[:output_name] = output_name

    [
      "/methylation450KPipeline/methylation450kpipeline_cbrain_process.sh #{input_name} #{output_name} #{exclude_sample}"
    ]

  end

  def save_results #:nodoc:
    params       = self.params

    output_name  = params[:output_name]
    unless File.exists?(output_name)
      self.addlog("The cluster job did not produce our 'methylation pipeline' output?!?")
      return false
    end

    inputfile_id = params[:inputfile_id].to_i
    inputfile    = Userfile.find(inputfile_id)

    outputfile =  safe_userfile_find_or_new(FileCollection, :name => output_name )
    outputfile.save!
    outputfile.cache_copy_from_local_file(output_name)

    self.addlog_to_userfiles_these_created_these( [ inputfile ], [ outputfile ] )
    self.addlog("Saved result file #{output_name}")
    params[:outputfile_id] = outputfile.id
    outputfile.move_to_child_of(inputfile)

    true
  end

end

