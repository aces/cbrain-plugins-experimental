#
# CBRAIN Project
#
# DrmaaAsipro2minc subclass for running asipro2minc
#
# Original author: Anton Zoubarev
# Template author: Pierre Rioux
#
# $Id: drmaa_TEMPLATE.rb 361 2009-07-27 21:24:22Z tsherif $
#

#A subclass of DrmaaTask to run asipro2minc.
class DrmaaAsipro2minc < DrmaaTask

  Revision_info="$Id: drmaa_TEMPLATE.rb 361 2009-07-27 21:24:22Z tsherif $"

  #See DrmaaTask.
  def setup
    begin
      params[:data_provider_id] ||= collection.data_provider.id
    
      collection_id = self.params[:asipro_collection_id]
      collection    = Userfile.find(collection_id)

      unless collection && collection.is_a?(FileCollection)
        self.addlog("Could not find active record entry for file collection #{collection_id}")
        return false
      end

      collection.sync_to_cache
      File.symlink(collection.cache_full_path.to_s, "input")

      file_names = collection.list_files
      file_name = File.basename(file_names[0])
      # We'll need this name during drmaa_commands stage.
      self.params[:file_name] = file_name

      Dir.mkdir("output",0700)
    rescue => e
      self.addlog("An error occured: #{e.message}")                    
      false
    end
    true
  end

  # USAGE: asipro2minc inputFile [outputFile]
  # This program will convert ASIPRO file(s) to MINC format file(s).
  # Options:
  #    inputFile: path/filename of input filename"
  #    (optional)outputFile: path/filename of output filename, '_frame#' will be appended automatically to outputFilename"
  # If no outputFile is specified then the output is generated in the current working directory"
  #See DrmaaTask.
  def drmaa_commands
    [
      "asipro2minc input/#{params[:file_name]}"
    ]
  end
  
  #See DrmaaTask.
  def save_results
    begin
      asipro_collection_id = self.params[:asipro_collection_id]
      asipro_collection    = Userfile.find(asipro_collection_id)

      # Move results files into output directory.
      FileUtils.mv Dir.glob('*.mnc'), './output'

      minc_collection = FileCollection.new(
          :name             => "#{asipro_collection.name}_#{Time.now.to_i}_MINC",
          :user_id          => self.user_id,
          :group_id         => asipro_collection.group_id,
          :data_provider_id => self.params[:data_provider_id],
          :task             => "AsiproToMinc"
        )
        minc_collection.cache_copy_from_local_file("output")
        minc_collection.save!
        minc_collection.move_to_child_of(asipro_collection)

        self.addlog("Saved new MINC collection #{minc_collection}")

    rescue => e
      # e.backtrace?
      self.addlog("An error occured: #{e.message}")
      false      
    end
    true
  end

end

