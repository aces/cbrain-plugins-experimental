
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

# Abstract model for files containing molecule definitions.
class MoleculeFile < SingleFile

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  has_viewer :name => 'JMOL Viewer', :partial => :jmol_viewer, :if => Proc.new { |u| u.class.has_jmol? && u.is_locally_synced? }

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

