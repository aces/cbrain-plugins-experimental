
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

# A subclass of CbrainTask to launch Trimmomatic.
class CbrainTask::Trimmomatic < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def self.default_launch_args #:nodoc:
    { :minlen => 10, :trailing => 30 }
  end
  
  def before_form #:nodoc:
    params = self.params
    ids    = params[:interface_userfile_ids]
    fqids  = FastaqFile.where(:id => ids).count
    cb_error "Not all files selected are of type #{FastaqFile.pretty_type}." unless ids.size == fqids
    cb_error "Must select at least one file of type #{FastaqFile.pretty_type}." if fqids == 0
    ""
  end

  def after_form #:nodoc:
    params = self.params
    [ :minlen, :trailing, :grouping ].each { |p| params[p] &&= params[p].to_i } # canonify
    params_errors.add(:minlen,   " is not a number between 5 and 100") unless (5..100).include? params[:minlen]
    params_errors.add(:trailing, " is not a number between 5 and 100") unless (5..100).include? params[:trailing]
    params_errors.add(:grouping, " is not a positive number")          if self.new_record? && params[:grouping].present? && params[:grouping] < 1
    ""
  end

  def self.properties #:nodoc:
    {
       :use_parallelizer                   => true,
    }
  end

  def self.pretty_params_names #:nodoc:
    {
      :minlen   => "Minimum length",
      :trailing => "Trailing length",
      :grouping => "Serial regrouping factor",
    }
  end
  
  def final_task_list #:nodoc:
    params   = self.params
    file_ids = params[:interface_userfile_ids]
    grouping = params.delete(:grouping).presence || 1
    task_list = []
    while file_ids.present? do
      subset_ids = file_ids.shift(grouping.to_i)
      task = self.dup # not .clone, as of Rails 3.1.10
      task.params[:interface_userfile_ids] = subset_ids

      # Adjust description
      task.description  = (task.description.presence || "").strip
      task.description += "\n\n" if task.description.present?
      task.description += Userfile.where(:id => subset_ids).limit(10).raw_first_column(:name).join("\n")

      task_list << task
    end
    task_list
  end

  def untouchable_params_attributes #:nodoc:
    # Note: :grouping is NOT persistent, it's only used during the initial launch dialogs.
    { :outfile_ids => true }
  end

end

