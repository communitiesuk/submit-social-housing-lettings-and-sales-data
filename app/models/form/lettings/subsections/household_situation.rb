class Form::Lettings::Subsections::HouseholdSituation < ::Form::Subsection
  def initialize(id, hsh, section)
    super
    @id = "household_situation"
    @label = "Household situation"
    @depends_on = [{ "non_location_setup_questions_completed?" => true }]
  end

  def pages
    @pages ||= [
      Form::Lettings::Pages::TimeLivedInLocalAuthority.new("time_lived_in_local_authority", nil, self),
      Form::Lettings::Pages::TimeOnWaitingList.new(nil, nil, self),
      Form::Lettings::Pages::ReasonForLeavingLastSettledHome.new(nil, nil, self),
      Form::Lettings::Pages::ReasonForLeavingLastSettledHomeRenewal.new(nil, nil, self),
      Form::Lettings::Pages::ReasonotherValueCheck.new(nil, nil, self),
      Form::Lettings::Pages::PreviousHousingSituation.new(nil, nil, self),
      Form::Lettings::Pages::PreviousHousingSituationRenewal.new(nil, nil, self),
      Form::Lettings::Pages::Homelessness.new("homelessness", nil, self),
      Form::Lettings::Pages::PreviousPostcode.new("previous_postcode", nil, self),
      Form::Lettings::Pages::PreviousLocalAuthority.new(nil, nil, self),
      Form::Lettings::Pages::ReasonablePreference.new("reasonable_preference", nil, self),
      Form::Lettings::Pages::ReasonablePreferenceReason.new(nil, nil, self),
      Form::Lettings::Pages::AllocationSystem.new("allocation_system", nil, self),
      referral_questions,
    ].flatten.compact
  end

  def referral_questions
    if form.start_year_2027_or_later?
      [
        Form::Lettings::Pages::ReferralRegisterLa.new(nil, nil, self),
        Form::Lettings::Pages::ReferralOrgLaHr.new(nil, nil, self),
        Form::Lettings::Pages::ReferralOrgLaNotHr.new(nil, nil, self),
        Form::Lettings::Pages::ReferralRegisterPrp.new(nil, nil, self),
        Form::Lettings::Pages::ReferralNomsLaHr.new(nil, nil, self),
        Form::Lettings::Pages::ReferralNomsHr.new(nil, nil, self),
        Form::Lettings::Pages::ReferralOrgNominated.new(nil, nil, self),
        Form::Lettings::Pages::ReferralOrgDirectlyReferred.new(nil, nil, self),
      ]
    elsif form.start_year_2026_or_later?
      [
        Form::Lettings::Pages::ReferralRegisterLa.new(nil, nil, self),
        Form::Lettings::Pages::ReferralRegisterPrp.new(nil, nil, self),
        Form::Lettings::Pages::ReferralNomsLaHr.new(nil, nil, self),
        Form::Lettings::Pages::ReferralNomsHr.new(nil, nil, self),
        Form::Lettings::Pages::ReferralOrgNominated.new(nil, nil, self),
        Form::Lettings::Pages::ReferralOrgDirectlyReferred.new(nil, nil, self),
      ]
    elsif form.start_year_2025_or_later?
      [
        Form::Lettings::Pages::ReferralType.new(nil, nil, self),
        Form::Lettings::Pages::ReferralDirect.new(nil, nil, self),
        Form::Lettings::Pages::ReferralLa.new(nil, nil, self),
        Form::Lettings::Pages::ReferralPrp.new(nil, nil, self),
        Form::Lettings::Pages::ReferralHsc.new(nil, nil, self),
        Form::Lettings::Pages::ReferralJustice.new(nil, nil, self),
        Form::Lettings::Pages::ReferralValueCheck.new(nil, nil, self),
      ]
    else
      [
        Form::Lettings::Pages::ReferralGeneralNeeds.new(nil, nil, self),
        Form::Lettings::Pages::ReferralGeneralNeedsPrp.new(nil, nil, self),
        Form::Lettings::Pages::ReferralSupportedHousing.new(nil, nil, self),
        Form::Lettings::Pages::ReferralSupportedHousingPrp.new(nil, nil, self),
        Form::Lettings::Pages::ReferralValueCheck.new(nil, nil, self),
      ]
    end
  end
end
