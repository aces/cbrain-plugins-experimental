
#
# CBRAIN Project
#
# PortalTask model Fdf2sdt
#
# Original author: Ronghai Tu
#
# $Id: portal_task_model.rb 1146 2010-06-16 00:14:12Z prioux $
#

# A subclass of CbrainTask to launch Fdf2sdt.
class CbrainTask::Fdf2sdt < PortalTask

  Revision_info="$Id$"

  def self.porperties #:nodoc:
    { :no_presets => true }
  end

  def self.default_launch_args #:nodoc:
    {}
  end

  def before_form #:nodoc:
    params = self.params
    collections    = params[:interface_userfile_ids] || {}
    cb_error "Error: this Fdf2sdt tool must be run on one FileCollection." unless collections.size == 1
    collection_id =  collections[0]
    collection = Userfile.find(collection_id)
    cb_error "Error: this Fdf2sdt tool can run on one FileCollections." unless collection && collection.is_a?(FileCollection)
    ""
  end
  
  def after_form #:nodoc:
    params =self.params
    collection_id = params[:interface_userfile_ids][0]
    self.params[:fdf_colid] = collection_id
    ""
  end                 
 
 
  def untouchtable_params_attributes #:nodoc:
    { :fdf_colid => true, :created_sdtfile_ids => true}
  end

end

