
#
# CBRAIN Project
#
# Molecule File Model
#

class MoleculeFile < SingleFile

  Revision_info=CbrainFileRevision[__FILE__]
  
  has_viewer :partial => "jmol_viewer", :if  => Proc.new { |u| u.class.has_jmol? && u.is_locally_synced? }
  
  #has_content :method => :get_headers_to_json, :type => :text
  #has_content :method => :get_raw_data,        :type => :text
  
  def format_name #:nodoc:
    "Molecule"
  end
  
  def self.file_name_pattern #:nodoc:
    /\.molecule$/i # dummy; the value in subclasses makes more sense.
  end

  def self.jmol_format_identifier #:nodoc:
    ""
  end

  # Returns true only if the current RAILS environment
  # can invoke the jmol tools
  def self.has_jmol?()
    File.exists?("#{Rails.root}/public/javascripts/jmol/JmolApplet.jar")
  end

end
 
