
#
# CBRAIN Project
#
# DrmaaMincaverage:DrmaaTask subclass for running mincaverage
#
# Original author: Tarek Sherif
#   base on template by Pierre Rioux
#
# $Id: drmaa_TEMPLATE.rb 150 2009-03-02 20:45:51Z prioux $
#

class DrmaaMincaverage < DrmaaTask

  Revision_info="$Id: drmaa_TEMPLATE.rb 150 2009-03-02 20:45:51Z prioux $"

  def setup
    params       = self.params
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
    out_name = params[:out_name]
    normalize = params[:normalize] ? "-normalize" : "-nonormalize"
    copy_header = params[:copy_header] ? "-copy_header" : "-no_copy_header"
    avg_dim = params[:avg_dim] ? "-avgdim #{params[:avg_dim]}" : ""
    
    [
      "source #{CBRAIN::Quarantine_dir}/init.sh",
      "mincaverage #{file_names} #{out_name} #{normalize} #{copy_header} #{avg_dim}",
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
      :task             => "Mincaverage",
      :data_provider_id => params[:data_provider_id]
    )
    if outfile.save
      post_synchronize_userfile(outfile)
      self.addlog("Saved new average file #{out_name}")
      return true
    else
      self.addlog("Could not save back result file '#{out_name}'.")
      return false
    end
  end

end

