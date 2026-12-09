# added in 2027
class Form::Lettings::Questions::ReferralOrgLa < ::Form::Question
  def initialize(id, hsh, page, from_housing_register)
    super(id, hsh, page)
    @id = "referral_org"
    @copy_key = "lettings.household_situation.referral.org"
    @type = "radio"
    @check_answers_card_number = 0
    @question_number = get_question_number_from_hash(QUESTION_NUMBER_FROM_YEAR)
    @from_housing_register = from_housing_register
  end

  def answer_options
    if @from_housing_register
      {
        "21" => {
          "value" => "Referred to LA by health service",
        },
        "22" => {
          "value" => "Referred to LA by community learning disability team",
        },
        "23" => {
          "value" => "Referred to LA by community mental health team",
        },
        "24" => {
          "value" => "Referred to LA by adult social services",
        },
        "25" => {
          "value" => "Referred to LA by children's social care",
        },
        "26" => {
          "value" => "Referred to LA by police, probation, prison or youth offending team following a custodial sentence",
        },
        "27" => {
          "value" => "Referred to LA by police, probation, prison or youth offending team without a custodial sentence",
        },
        "28" => {
          "value" => "Referred to LA by voluntary agency",
        },
        "29" => {
          "value" => "Referred to LA by another LA",
        },
        "30" => {
          "value" => "Other referral",
        },
        "31" => {
          "value" => "Don't know",
        },
      }.freeze
    else
      {
        "32" => {
          "value" => "Referred to LA by health service",
        },
        "33" => {
          "value" => "Referred to LA by community learning disability team",
        },
        "34" => {
          "value" => "Referred to LA by community mental health team",
        },
        "35" => {
          "value" => "Referred to LA by adult social services",
        },
        "36" => {
          "value" => "Referred to LA by children's social care",
        },
        "37" => {
          "value" => "Referred to LA by police, probation, prison or youth offending team following a custodial sentence",
        },
        "38" => {
          "value" => "Referred to LA by police, probation, prison or youth offending team without a custodial sentence",
        },
        "39" => {
          "value" => "Referred to LA by voluntary agency",
        },
        "40" => {
          "value" => "Referred to LA by another LA",
        },
        "41" => {
          "value" => "Other referral",
        },
        "42" => {
          "value" => "Don't know",
        },
      }.freeze
    end
  end

  QUESTION_NUMBER_FROM_YEAR = { 2027 => 91 }.freeze
end
