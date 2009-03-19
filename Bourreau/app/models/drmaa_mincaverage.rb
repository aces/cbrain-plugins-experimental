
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
      vaultname    = mincfile.vaultname
      File.symlink(vaultname, mincfile.name)  
    end
    true
  end

  def drmaa_commands
    params       = self.params
    file_names  = Userfile.find(params[:filelist].values).map(&:name).join(" ")
    outfile = params[:out_name]
    [
      "source #{CBRAIN::Quarantine_dir}/init.sh",
      "mincaverage #{file_names} #{outfile}",
      "true"
    ]
  end

  def save_results
    params       = self.params
    user_id      = self.user_id
    outfile = params[:out_name]
    

    unless (File.exists?(outfile))
      self.addlog("Could not find result file #{outfile}.")
      return false
    end


    outfile = SingleFile.new(
      :user_id   => user_id,
      :name      => outfile,
      :content   => File.read(outfile)
    )
    if outfile.save
      post_synchronize_userfile(outfile)
      self.addlog("Saved new average file #{outfile}")
      return true
    else
      self.addlog("Could not save back result file '#{outfile}'.")
      return false
    end
  end

end

