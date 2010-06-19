
#
# CBRAIN Project
#
# Minc2analyze model
#
# Original author: Anton Zoubarev
#
# $Id$
#

#A subclass of CbrainTask::PortalTask to launch minc2analyze.
class CbrainTask::Minc2analyze < CbrainTask::PortalTask

  Revision_info="$Id$"
  
  def self.default_launch_args #:nodoc:
    {
      :type                    => 0,
      :output_collection_name  => "AnalyzeCollection_#{Time.now.to_i}",
      :number_of_frames        => 1
    }
  end
  
  def before_form #:nodoc:
    params = self.params
    collections = params[:interface_userfile_ids] || []
    cb_error "This program must be run on one FileCollection." unless collections.size == 1
    input_collection_id = collections[0]
    input_collection = Userfile.find(input_collection_id)    

    unless input_collection && input_collection.is_a?(FileCollection)
      cb_error "Error: No collection found for id #{input_collection_id}"
    end
    ""
  end
    
  def after_form #:nodoc:
    params = self.params

    input_collection_id = params[:interface_userfile_ids][0]
    params[:minc_collection_id] = input_collection_id

    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :minc_collection_id => true, :file_name => true, :analyze_collection_id => true }
  end
  
end

