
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

# A subclass of PortalTask to launch mincaverage.
class CbrainTask::Mincaverage < PortalTask

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  def before_form #:nodoc:
    params   = self.params
    file_ids = params[:interface_userfile_ids]
  
    params[:weights] = {}
    file_ids.each do |id|
      params[:weights][id.to_s] = ""
    end
    ""
  end

  def after_form #:nodoc:
    params   = self.params
    file_ids = params[:interface_userfile_ids]
    
    if params[:weights].all?{|k,v| v.blank?}
      params.delete :weights
    end
                            
    if params[:weights] && params[:weights].any?{|k,v| v.blank?}
      cb_error "Number of weights set must equal the number of input files (or must all be null)."
    end
        
    unless params[:weights].blank? || params[:avg_dim].blank? || file_ids.size == 1
      cb_error "Only one input file allowed if average dimension and weights being used."
    end 
                    
    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :out_name => true, :outfile_id => true, :sdfile_id => true }
  end
  
end

