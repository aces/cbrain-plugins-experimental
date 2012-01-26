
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

# Asipro2minc subclass for running asipro2minc
#
# Original author: Anton Zoubarev
#
#
# A subclass of ClusterTask to run asipro2minc.
class CbrainTask::Asipro2minc < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__]

  include RestartableTask # This task is naturally restartable
  include RecoverableTask # This task is naturally recoverable

  def setup #:nodoc:
    begin
      collection_id = self.params[:asipro_collection_id]
      collection    = Userfile.find(collection_id)

      unless collection && collection.is_a?(FileCollection)
        self.addlog("Could not find active record entry for file collection #{collection_id}")
        return false
      end

      self.results_data_provider_id ||= collection.data_provider_id

      collection.sync_to_cache
      safe_symlink(collection.cache_full_path.to_s, "input")

      file_names = collection.list_files.map(&:name)
      file_name = File.basename(file_names[0])
      # We'll need this name during cluster_commands stage.
      self.params[:file_name] = file_name

      safe_mkdir("output",0700)
    rescue => e
      self.addlog("An error occured: #{e.message}")                    
      return false
    end
    true
  end

  # USAGE: asipro2minc inputFile [outputFile]
  # This program will convert ASIPRO file(s) to MINC format file(s).
  # Options:
  #    inputFile: path/filename of input filename"
  #    (optional)outputFile: path/filename of output filename, '_frame#' will be appended automatically to outputFilename"
  # If no outputFile is specified then the output is generated in the current working directory"
  def cluster_commands #:nodoc:
    [
      "asipro2minc input/#{params[:file_name]}"
    ]
  end
  
  def save_results #:nodoc:
    begin
      asipro_collection_id = self.params[:asipro_collection_id]
      asipro_collection    = Userfile.find(asipro_collection_id)

      # Move results files into output directory.
      outputs = Dir.glob('*.mnc') || []
      if outputs.size == 0
        self.addlog("Cannot find outputfiles ?")
        return false
      end
      FileUtils.mv(outputs, './output') # NOT RESTARTABLE!

      minc_collection = safe_userfile_find_or_new(FileCollection,
          :name             => "#{asipro_collection.name}_#{Time.now.to_i}_MINC",
          :data_provider_id => self.results_data_provider_id
        )
      minc_collection.cache_copy_from_local_file("output")
      minc_collection.save!
      minc_collection.move_to_child_of(asipro_collection)

      self.addlog("Saved new MINC collection #{minc_collection}")

      params[:mincfile_collection_id] = minc_collection.id
      self.addlog_to_userfiles_these_created_these([asipro_collection],[minc_collection])

    rescue => e
      # e.backtrace?
      self.addlog("An error occured: #{e.message}")
      params.delete(:mincfile_collection_id)
      return false      
    end
    true
  end

  def restart_at_post_processing #:nodoc:
    false #because of FileUtils.mv above
  end

end

