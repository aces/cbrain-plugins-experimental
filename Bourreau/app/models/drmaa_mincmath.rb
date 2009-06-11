
#
# CBRAIN Project
#
# DrmaaMincmath subclass for running mincmath
#
# Original author:
# Template author: Pierre Rioux
#
# $Id$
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
#   e) The method setup() MUST call the method
#      pre_synchronize_userfile(userfile) once for each userfile that it
#      will need to access; this will have the effect of scheduling a rsync
#      command to synchronize the userfile's content on the BrainPortal's
#      host with the local cache. IMPORTANT: the rsync command is run
#      JUST BEFORE the commands returned by drmaa_commands() are executed
#      as a cluster job, not when pre_synchronize_userfile() is called!
#      This means that the .name() and .vaultname() methods of Userfile
#      could return path to files that do not yet exist locally!
# 
#   f) The method save_results() MUST call the method
#      post_synchronize_userfile(userfile) once on any userfile it creates
#      or updates. This will schedule a rsync command to synchronized the
#      userfile's content back to the BrainPortal's host.


class DrmaaMincmath < DrmaaTask

  Revision_info="$Id$"

  def setup
    params = self.params
    filelist  = params[:filelist].values
    filelist.each do |mincfile_id|
      mincfile     = Userfile.find(mincfile_id)
      unless mincfile
        self.addlog("Could not find active record entry for userfile #{mincfile_id}")
        return false
      end
      pre_synchronize_userfile(mincfile)
      vaultname    = mincfile.cache_full_path.to_s
      File.symlink(vaultname, mincfile.name)
      params[:data_provider_id] ||= mincfile.data_provider.id  # first mincfile decides destination?
    end 
    true
  end


  def drmaa_commands
    params       = self.params

   file_names  = Userfile.find(params[:filelist].values).map(&:name).join(" ")
    
    mincmath_args= {}
    add =""
    no_check_d =""

    add = params[:add] ? "-add" : ""
    no_check_d = params[:nocheck_dimensions] ? "-nocheck_dimensions" : ""
    
    out_name = params[:out_name]
	self.addlog("Here we go mincmath #{add} #{params[:nocheck_dimensions]} #{file_names} #{out_name}")

    [
      "source #{CBRAIN::Quarantine_dir}/init.sh",
      "mincmath #{add} #{no_check_d} #{file_names} #{out_name}",
      "true"
    ]
  end

  def save_results
  params       = self.params
    user_id      = self.user_id
    out_name = params[:out_name]
    

    unless (File.exists?(out_name))
      self.addlog("Could not find result file #{out_name}.")
      return false
    end

    outfile = SingleFile.new(
      :user_id          => user_id,
      :name             => out_name,
      :content          => File.read(out_name),
      :task             => "Mincmath",
      :data_provider_id => params[:data_provider_id]
    )
    if outfile.save
      post_synchronize_userfile(outfile)
      self.addlog("Saved new mincmath file #{out_name}")
      return true
    else
      self.addlog("Could not save back result file '#{out_name}'.")
      return false
    end
  end

end

