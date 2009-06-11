
#
# CBRAIN Project
#
# DrmaaTask subclass; this file is a TEMPLATE for creating a
# new processing class.
#
# Original author: Mathieu Desrosiers
# => base on template by Pierre Rioux
# $Id: drmaa_cw5filter.rb 150 2009-03-02 20:45:51Z prioux $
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

class DrmaaCw5filter < DrmaaTask

  Revision_info="$Id: drmaa_TEMPLATE.rb 150 2009-03-02 20:45:51Z prioux $"

  def setup
    params       = self.params
    user_id      = self.user_id

    input_file_id  = params[:file_ids]
    input_file = Userfile.find(input_file_id)
    
    unless input_file
      self.addlog("Could not find active record entry for userfile #{input_file_id}")
      return false
    end
    
    pre_synchronize_userfile(input_file)
    vaultname    = input_file.cache_full_path.to_s
    #input_filename = File.basename(vaultname)

    params[:data_provider_id] ||= input_file.data_provider.id
    
    File.symlink(vaultname, input_file.name)
    
    #filter and probe prabably dont need all those extra overhead, need I discussion with pierre.

    probe_id  = params[:probe_id]
    probe_file = Userfile.find(probe_id)
    unless probe_file
      self.addlog("Could not find active record entry for userfile #{probe_id}")
      return false
    end
    pre_synchronize_userfile(probe_file)   
    vaultname    = probe_file.cache_full_path.to_s
    File.symlink(vaultname, "probe.mls") #I What the name in a variable instead 
     
    filter_id  = params[:filter_id]
    filter_file = Userfile.find(filter_id)
    unless filter_file
      self.addlog("Could not find active record entry for userfile #{filter_id}")
      return false
    end
    pre_synchronize_userfile(filter_file)    
    vaultname    = filter_file.cache_full_path.to_s
    File.symlink(vaultname, "filter.flt") #I What the name in a variable instead 
    
    true
  end

  def drmaa_commands
    params       = self.params
    user_id      = self.user_id
 
    input_file_id  = params[:file_ids]
    input_file = Userfile.find(input_file_id)
    out_name =  File.basename(input_file.name, ".bin") + ".cw5"
    params[:out_name] = out_name 
    
    unless input_file
      self.addlog("Could not find active record entry for userfile #{input_file_id}")
      return false
    end
    
    [
      "source #{CBRAIN::Quarantine_dir}/init.sh",
      "cw5filter -o #{out_name} -p probe.mls -f filter.flt #{input_file.name}"
    ]  
    
  end

  def save_results
    params       = self.params
    user_id      = self.user_id
    out_name = params[:out_name]

    input_file_id  = params[:file_ids]
    input_file = Userfile.find(input_file_id)


    unless (File.exists?(out_name))
      self.addlog("Could not find result file #{out_name}.")
      return false
    end

    outfile = SingleFile.new(
      :user_id          => user_id,
      :name             => out_name,
      :content          => File.read(out_name),
      :data_provider_id => params[:data_provider_id]
    )
    
   if outfile.save
      outfile.move_to_child_of(input_file)
      post_synchronize_userfile(outfile)
      self.addlog("Saved new cw5 file #{out_name}")
      return true
    else
      self.addlog("Could not save back result file '#{out_name}'.")
      return false
    end
    
    true
  end

end

