
#
# CBRAIN Project
#
# Cw5filter model
#
# Original author: mathieu desrosiers
#
# $Id$
#
# this task do not properly handle multiples files selection as input, need to be fix
#

#A subclass of PortalTask to launch cw5filter.
class CbrainTask::Cw5filter < PortalTask

  Revision_info=CbrainFileRevision[__FILE__]

  def self.properties
    { :cannot_be_edited => true }
  end

  def before_form #:nodoc:

    unless filters = Userfile.find_all_accessible_by_user(user, :conditions =>  ["(userfiles.name LIKE ?)", "%.flt"])
      cb_error "No filter specify"
    end

    unless probes = Userfile.find_all_accessible_by_user(user, :conditions => ["(userfiles.name LIKE ?)", "%.mls"])
      cb_error "No filter specify"
    end

    self.params.merge!({ :probes => probes, :filters => filters })
    ""
  end

  def after_form #:nodoc:

    file_id = params[:interface_userfile_ids][0]

    self.params[:file_ids] = file_id  # bad variable name

    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :file_ids => true, :out_name => true, :opticresult_id => true }
  end

end

