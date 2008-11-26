
class DRMAA_Minc2Jiv < DRMAATask

  def setup(params = {})
    mincfile_id  = params[:id]
    mincfile     = Userfile.find(mincfile_id)
    unless mincfile
      self.addlog("Could not find active record entry for userfile #{mincfile_id}")
      return false
    end
    vaultname    = mincfile.vaultname
    File.symlink(vaultname,"in.mnc")
    true
  end

  def drmaa_commands(params = {})
    [
      "minc2jiv.pl -output_path . in.mnc",
    ]
  end

  def save_results(params = {})
    mincfile_id  = params[:id]
    mincfile     = Userfile.find(mincfile_id)
    tmpheader_file  = "in.header"
    tmprawbyte_file = "in.raw_byte.gz"

    unless (File.exists?(tmpheader_file) && File.exists?(tmprawbyte_file))
      self.addlog("Could not find resultfiles #{tmpheader_file} && #{tmprawbyte_file}."
      return false
    end

    owner_id           = mincfile.owner_id
    orig_plainbasename = mincfile.base_name.sub(/\.mnc$/,"")
    numsaves = 0

    headerfile = Userfile.new(
      :owner_id  => owner_id,
      :base_name => orig_plainbasename + ".header",
      :content   => File.read(tmpheader_file)
    )
    if headerfile.save
      numsaves += 1
    else
      self.addlog("Could not save back result file '#{headerfile.basename}'.")
    end

    rawbytefile = Userfile.new(
        :owner_id  => owner_id,
        :base_name => orig_plainbasename + ".raw_byte.gz",
        :content   => File.read(tmprawbyte_file)
    )
    if rawbytefile.save
      numsaves += 1
    else
      self.addlog("Could not save back result file '#{rawbytefile.basename}'.")
    end

    return(numsaves == 2 ? true : false)
  end

end

