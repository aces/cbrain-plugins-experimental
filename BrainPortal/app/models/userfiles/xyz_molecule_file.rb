
#
# CBRAIN Project
#
# Molecule File Model
#

class XyzMoleculeFile < MoleculeFile

  Revision_info=CbrainFileRevision[__FILE__]

  has_viewer :partial => "text_file",   :if  => :is_locally_synced?
  
  def format_name #:nodoc:
    "XYZ Molecule"
  end

  def self.pretty_type
    "XYZ Molecule"
  end
  
  def self.file_name_pattern #:nodoc:
    /\.xyz$/i
  end

  def self.jmol_format_identifier #:nodoc:
    "xyz"
  end

end
 
