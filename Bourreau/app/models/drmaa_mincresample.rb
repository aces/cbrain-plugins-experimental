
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


class DrmaaMincresample < DrmaaTask

  Revision_info="$Id$"

  def setup
    params = self.params
     mincfile_id = params[:mincfile_id] 
     mincfile = Userfile.find(mincfile_id)
     unless mincfile
	     self.addlog("Could not find active record entry fro userfile #{mincfile_id}")
      return false
     end
      pre_synchronize_userfile(mincfile)
      File.symlink(mincfile.cache_full_path.to_s, mincfile.name)

      if(params[:transformation_id])
	 process_input_files(params[:transformation_id])
      end
      if(params[:like_id])
          process_input_files(params[:like_id])
      end
     
    true
  end

  def process_input_files(id)
	filename = Userfile.find(id)
        unless filename
          self.addlog("Could not find active record entry for userfile #{filename}")
        return false
        end
        pre_synchronize_userfile(filename)
        File.symlink(filename.cache_full_path.to_s, filename.name)
  end



  def drmaa_commands
    params       = self.params
    user_id      = self.user_id
    
    mincfile_name  = Userfile.find(params[:mincfile_id]).name
    like_file  = params[:like_id]
    transformation_file = params[:transformation_id]

    resample_tid =""
    resample_like =""
    
    
    resample_sinc = params[:sinc] ? "-sinc" : ""
   
    resample_t = params[:transformation] ? " -tfm_input_sampling" : ""
    
    if (params[:transformation_id])
	transformation_name = Userfile.find(transformation_file).name
	resample_tid = "-transformation #{transformation_name}"
    end

    if(params[:like_id])
	like_name = Userfile.find(like_file).name
	resample_like = "-like #{like_name}"
    end

    out_name = params[:out_name]
    self.addlog("mincresample #{resample_sinc} #{resample_tid} #{resample_like} #{resample_t} #{mincfile_name} #{out_name}")
    [
      "source #{CBRAIN::Quarantine_dir}/init.sh",
      "mincresample #{resample_sinc} #{resample_tid} #{resample_like} #{resample_t} #{mincfile_name} #{out_name}",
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
      :user_id   => user_id,
      :name      => out_name,
      :content   => File.read(out_name),
      :task      => "Mincresample"
    )
    if outfile.save
      outfile.move_to_child_of(Userfile.find(params[:mincfile_id]))
      post_synchronize_userfile(outfile)
      self.addlog("Saved new mincresample file #{out_name}")
      return true
    else
      self.addlog("Could not save back result file '#{out_name}'.")
      return false
    end
  end

end


