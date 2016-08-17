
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

# Model for molecule files in SDF format.
class SdfMoleculeFile < MoleculeFile

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  has_viewer TextFile.find_viewer(:text_file)

  def self.pretty_type #:nodoc:
    "SDF Molecule"
  end

  def self.file_name_pattern #:nodoc:
    /\.sdf$/i
  end

  def self.jmol_format_identifier #:nodoc:
    "SDF"
  end

  # Because a MoleculeFile such as this one isn't a descendant of TextFile,
  # but still the :text_file viewer of TextFile needs this method in its
  # conditions.
  def is_viewable? #:nodoc:
    return false unless self.size.presence
    return false unless self.size < 500_000
    return false unless is_locally_synced?
    true
  end

end

