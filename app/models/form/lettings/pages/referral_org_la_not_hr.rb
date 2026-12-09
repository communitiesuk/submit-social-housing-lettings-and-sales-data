# added in 2027
class Form::Lettings::Pages::ReferralOrgLaNotHr < ::Form::Page
  def initialize(id, hsh, subsection)
    super
    @id = "referral_org_la_not_hr"
  end

  def questions
    @questions ||= [Form::Lettings::Questions::ReferralOrgLa.new(nil, nil, self, false)]
  end

  def routed_to?(log, _current_user)
    log.owning_organisation&.la? && !log.is_renewal? && log.la_referral_is_from_outside_housing_register?
  end
end
