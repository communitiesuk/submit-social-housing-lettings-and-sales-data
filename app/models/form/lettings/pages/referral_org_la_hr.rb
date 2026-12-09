# added in 2027
class Form::Lettings::Pages::ReferralOrgLaHr < ::Form::Page
  def initialize(id, hsh, subsection)
    super
    @id = "referral_org_la_hr"
  end

  def questions
    @questions ||= [Form::Lettings::Questions::ReferralOrgLa.new(nil, nil, self, true)]
  end

  def routed_to?(log, _current_user)
    log.owning_organisation&.la? && !log.is_renewal? && log.la_referral_is_from_housing_register?
  end
end
