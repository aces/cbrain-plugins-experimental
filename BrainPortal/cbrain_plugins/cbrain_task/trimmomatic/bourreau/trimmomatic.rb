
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

# A subclass of ClusterTask to run Trimmomatic.
class CbrainTask::Trimmomatic < ClusterTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  include RestartableTask
  include RecoverableTask

  # See CbrainTask.txt
  def setup #:nodoc:
    params       = self.params
    params[:interface_userfile_ids].each do |id|
      FastaqFile.find(id).sync_to_cache
    end
    true
  end

  def job_walltime_estimate #:nodoc:
    totsize = FastaqFile.where(:id => params[:interface_userfile_ids]).sum(:size).presence || 0
    totsec  = totsize / 5_000_000  # trimmomatic does about 5Mb per second
    totsec  = 60 if totsec < 60    # minimum for many clusters
    totsec.seconds
  end

  # See CbrainTask.txt
  def cluster_commands #:nodoc:
    params       = self.params

    commands     = [
       "# This program needs the following ENV variables:",
       "#   $JAVA_ROOT",
       "#   $TRIMMOMATIC_ROOT",
       "#   $TRIMMOMATIC_JAR",
       "#   $ILLUMINACLIP_HARDCODED_PATH",
       "",
       "rm -rf out-#{self.id}",
       "mkdir  out-#{self.id}",
       "",
    ]

    # /software/areas/genomics/tools/jdk1.7.0/bin/java
    #    -classpath /software/areas/genomics/tools/Trimmomatic-0.22/trimmomatic-0.22.jar
    #    org.usadellab.trimmomatic.TrimmomaticSE
    #    -phred33 -threads 3
    #    in.raw.fastq.gz
    #    out.trimmed.fastq.gz
    #    ILLUMINACLIP:/software/areas/genomics/tools/Trimmomatic-0.22/adapters_smallrna.fa:2:40:11
    #    TRAILING:30 MINLEN:10

    params[:interface_userfile_ids].each do |id|
      infile = FastaqFile.find(id)
      commands += [
        "$JAVA_ROOT/bin/java \\",
        "  -classpath $TRIMMOMATIC_ROOT/$TRIMMOMATIC_JAR \\",
        "  org.usadellab.trimmomatic.TrimmomaticSE \\",
        "  -phred33 -threads 3 \\",
        "  #{infile.cache_full_path.to_s.bash_escape} \\",
        "  out-#{self.id}/out-#{infile.id}.fastaq.gz \\",
        "  ILLUMINAPCLIP:$ILLUMINACLIP_HARDCODED_PATH \\",
        "  TRAILING:#{params[:trailing].to_s.bash_escape} MINLEN:#{params[:minlen].to_s.bash_escape}",
        ""
      ]
    end

    commands

  end
  
  # See CbrainTask.txt
  def save_results #:nodoc:
    params       = self.params

    infiles = FastaqFile.where(:id => params[:interface_userfile_ids]).all
    
    # Verify all output files are there
    unless infiles.all? { |infile|
        outname = "out-#{self.id}/out-#{infile.id}.fastaq.gz"
        if File.file?(outname) && File.size?(outname) > 0
          true
        else
          self.addlog("Cannot find expected output for file '#{infile.name}'.")
          false
        end
      }
      return false # failed on cluster
    end

    # Check collision of output file naming
    outnames = {}
    pattern  = params[:output_renaming_pattern].presence
    infiles.each do |infile|
      if ! pattern
        outname = infile.name.sub(/\.gz$/i,"") + ".trim.gz"
      else
        keywords = output_renaming_standard_keywords # std keywords, like '{time}' and '{date}'
        output_renaming_add_numbered_keywords(keywords, infile.name, "in") # add '{in-1}', '{in-2}' etc
        outname = pattern.pattern_substitute(keywords)
      end
      cb_error "Collision for output filename '#{outname}'." if outnames[outname]
      outnames[outname] = infile.id
    end

    id_to_outnames = outnames.invert

    # Find version number of trimmomatic
    outver, errver = tool_config_system("echo $TRIMMOMATIC_JAR")
    trimver = (outver =~ /trimmomatic-(\S*?)\.jar/i) ? Regexp.last_match[1] : "(unk)"

    # Create outputs
    outfiles = []
    infiles.each do |infile|
      outname = id_to_outnames[infile.id] # as precomputed above while checking for collisions
      outfile = safe_userfile_find_or_new(FastaqFile,
                  :name             => outname,
                  :data_provider_id => self.results_data_provider_id.presence || infile.data_provider_id
                )
      cb_error "Can't register file #{outfile.name} ?" unless outfile.save
      outfile.cache_copy_from_local_file("out-#{self.id}/out-#{infile.id}.fastaq.gz")
      outfile.move_to_child_of(infile)
      outfiles << outfile
      # Data provenance
      self.addlog_to_userfiles_these_created_these([infile], [outfile], "using Trimmomatic #{trimver}")
    end

    # Record IDs of all outputs
    self.params[:outfile_ids] = outfiles.map { |f| f.id }

    true
  end

end

