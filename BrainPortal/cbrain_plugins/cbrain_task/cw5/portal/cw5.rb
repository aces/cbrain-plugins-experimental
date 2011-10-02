# CBRAIN Project
#
# Cw5filter model
#
# Original author: mathieu desrosiers
#
# $Id$
#
# this task do not properly handle multiples files selection as input, need to be fix

#A subclass of PortalTask to launch cw5.
class CbrainTask::Cw5 < PortalTask

  Revision_info=CbrainFileRevision[__FILE__]

  def self.properties #:nodoc:
    {
      :no_presets       => true,
      :cannot_be_edited => true
    }
  end

  def before_form #:nodoc:
    params   = self.params
    user     = self.user

    unless configuration_col = Userfile.find_all_accessible_by_user(user, :conditions => ["(userfiles.name LIKE ?)", "%configuration%"])
      cb_error "No configuration found"
    end

    unless filters = Userfile.find_all_accessible_by_user(user, :conditions =>  ["(userfiles.name LIKE ?)", "%.flt"])
      cb_error "No filter specify"
    end

    probes = Userfile.find_all_accessible_by_user(user, :conditions => ["(userfiles.name LIKE ?)", "%.mls"])

    if probes.empty?
      cb_error "No filter specify"
    end

    params.merge!({ :probes => probes, :filters => filters, :configuration_col => configuration_col })

    ""
  end

  def after_form #:nodoc:

    file_ids          = self.params[:interface_userfile_ids][0]
    params[:file_ids] = file_ids # bad var name....

    ""
  end

  def untouchable_params_attributes #:nodoc:
    { :file_ids => true, :opticresult_id => true }
  end

end

