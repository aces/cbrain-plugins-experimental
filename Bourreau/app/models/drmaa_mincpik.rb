
#
# CBRAIN Project
#
# DrmaaMincpik subclass for running mincpik
#
# Original author: Angela McCloskey
# Template author: 
#
# $Id$
#

#
# GENERAL INSTRUCTIONS:
# 
# There are three methods that need to be completed, setup(),
# drmaa_commands() and save_results(). These methods have the following
# properties:
# 
#   a) They will all be invoked while ruby's current directory has already
#      been changed to a work directory that is 'grid-aware' (usually,
#      a subdirectory shared by the nodes).
# 
#   b) They all receive in their 'params' attribute a hash table containing
#      the key-value pairs constructed on the BrainPortal side.
# 
#   c) Except for drmaa_commands(), they should all return true when
#      everything is OK. A false return value in setup() or save_results()
#      will cause the object to be stuck to the state "Failed To Setup"
#      or "Failed To Postprocess", respectively.
# 
#   d) The method drmaa_commands() must returns an array of shell commands.
# 
#   e) Make sure you call the appropriate file syncronization methods
#      for your input files and output files. For files in input,
#      you can call userfile.sync_to_cache and get a path to the cached
#      content with userfile.cache_full_path; for files in output,
#      we recommand you simply call userfile.cache_copy_from_local_file
#      (for both SingleFile and FileCollections) and the syncronization
#      steps will be performed for you.

#A subclass of DrmaaTask to run mincpik.
class DrmaaMincpik < DrmaaTask

  Revision_info="$Id$"

  #See DrmaaTask.
  def setup
     params = self.params
     mincfile_id = params[:mincfile_id] 
     mincfile = Userfile.find(mincfile_id)
     unless mincfile
        self.addlog("Could not find active record entry for userfile #{mincfile_id}")
        return false
     end
     mincfile.sync_to_cache
     File.symlink(mincfile.cache_full_path.to_s, mincfile.name)

     params[:data_provider_id] ||= mincfile.data_provider.id
     
     true

  end

  #See DrmaaTask.
  def drmaa_commands
        params       = self.params

        mincfile_name  = Userfile.find(params[:mincfile_id]).name

        mincpik_args= {}

        slice = params[:slice] ? "-slice #{params[:slice]}" : ""
        scale = params[:scale] ? "-scale #{params[:scale]}" : ""
        width = params[:width] ? "-width #{params[:width]}" : ""
        depth = params[:depth] ? "-depth #{params[:depth]}" : ""
        image_range = (params[:image_range_1] && params[:image_range_2])? "-image_range #{params[:image_range_1]} #{params[:image_range_2]}" : ""
        image_color = params[:image_color]? "-lookup -#{params[:image_color]}" : ""
        slicing_options = params[:slicing_options]? "-#{params[:slicing_options]}" : ""

        out_name = params[:out_name]
        self.addlog("Here we go mincpik #{slice} #{scale} #{width} #{depth} #{image_range} #{image_color} #{slicing_options} #{mincfile_name} #{out_name}")        
        
        [
          "source #{CBRAIN::Quarantine_dir}/init.sh",
          "mincpik #{slice} #{scale} #{width} #{depth} #{image_range} #{image_color} #{slicing_options} #{mincfile_name} #{out_name}",
          "true"
        ]
  end
  
  #See DrmaaTask.
  def save_results
      params       = self.params
      user_id      = self.user_id
      mincfile_id = params[:mincfile_id] 
      mincfile = Userfile.find(mincfile_id)
      group_id = mincfile.group_id
      out_name = params[:out_name]

      unless (File.exists?(out_name))
        self.addlog("Could not find result file #{out_name}.")
        return false
      end

      outfile = SingleFile.new(
        :name             => out_name,
        :user_id          => user_id,
        :group_id         => group_id,
        :data_provider_id => params[:data_provider_id],
        :task             => "Mincpik"
      )
      outfile.cache_copy_from_local_file(out_name)

      if outfile.save
        outfile.move_to_child_of(Userfile.find(params[:mincfile_id]))
        self.addlog("Saved new mincpik file #{out_name}")
        return true
      else
        self.addlog("Could not save back result file '#{out_name}'.")
        return false
      end
    end

end

