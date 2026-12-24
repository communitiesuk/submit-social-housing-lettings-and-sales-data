class Form::Lettings::Questions::Rsnvac < ::Form::Question
  def initialize(id, hsh, page)
    super
    @id = "rsnvac"
    @type = "radio"
    @question_number = get_question_number_from_hash(QUESTION_NUMBER_FROM_YEAR)
  end

  ANSWER_OPTIONS = {
    "14" => {
      "value" => "Renewal of fixed-term tenancy",
      "hint" => "To the same tenant in the same property, except if was previously used as temporary accommodation.",
    },
    "9" => {
      "value" => "Re-let to tenant who occupied same property as temporary accommodation",
    },
    "13" => {
      "value" => "Internal transfer",
      "hint" => "Where a tenant moved from one social housing property to another property. Their landlord may be the same or may have changed.",
    },
    "12" => {
      "value" => "Tenant moved to other social housing provider",
    },
    "8" => {
      "value" => "Tenant moved to private sector or other accommodation",
    },
    "18" => {
      "value" => "Tenant moved to care home",
    },
    "20" => {
      "value" => "Tenant moved to long-stay hospital or similar institution",
    },
    "5" => {
      "value" => "Tenant died with no succession",
    },
    "19" => {
      "value" => "Tenant involved in a succession downsize",
    },
    "6" => {
      "value" => "Tenant abandoned property",
    },
    "10" => {
      "value" => "Tenant was evicted due to rent arrears",
    },
    "11" => {
      "value" => "Tenant was evicted due to anti-social behaviour",
    },
    "21" => {
      "value" => "Tenant was evicted due to both rent arrears and anti-social behaviour",
    },
    "22" => {
      "value" => "Any other reason",
    },
  }.freeze

  ANSWER_OPTIONS_2027_OR_LATER = {
    "14" => {
      "value" => "Renewal of fixed-term tenancy",
      "hint" => "To the same tenant in the same property, except if was previously used as temporary accommodation.",
    },
    "9" => {
      "value" => "Re-let to tenant who occupied same property as temporary accommodation",
    },
    "13" => {
      "value" => "Internal transfer",
      "hint" => "Where a tenant moved from one social housing property to another property. Their landlord may be the same or may have changed.",
    },
    "12" => {
      "value" => "Tenant moved to other social housing provider",
    },
    "8" => {
      "value" => "Tenant moved to private sector or other accommodation",
    },
    "23" => {
      "value" => "Tenant moved to home ownership",
    },
    "18" => {
      "value" => "Tenant moved to care home",
    },
    "20" => {
      "value" => "Tenant moved to long-stay hospital or similar institution",
    },
    "24" => {
      "value" => "Tenant moved to suitable alternative accommodation due to domestic abuse",
    },
    "25" => {
      "value" => "Tenant moved to suitable alternative accommodation due to redevelopment",
    },
    "5" => {
      "value" => "Tenant died with no succession",
    },
    "19" => {
      "value" => "Tenant involved in a succession downsize",
    },
    "6" => {
      "value" => "Tenant abandoned property",
    },
    "10" => {
      "value" => "Tenant was evicted due to rent arrears",
    },
    "11" => {
      "value" => "Tenant was evicted due to anti-social behaviour",
    },
    "21" => {
      "value" => "Tenant was evicted due to both rent arrears and anti-social behaviour",
    },
    "26" => {
      "value" => "Tenant was evicted due to domestic abuse (perpetrator)",
    },
    "22" => {
      "value" => "Any other reason",
    },
  }.freeze

  def answer_options
    form.start_year_2027_or_later? ? ANSWER_OPTIONS_2027_OR_LATER : ANSWER_OPTIONS
  end

  QUESTION_NUMBER_FROM_YEAR = { 2024 => 18, 2025 => 15, 2026 => 15, 2027 => 15 }.freeze
end
