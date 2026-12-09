# added in 2027
class Form::Lettings::Questions::ReferralOrgLa < ::Form::Question
  def initialize(id, hsh, page, referral_register)
    super(id, hsh, page)
    @id = "referral_org"
    @copy_key = "lettings.household_situation.referral.org"
    @type = "radio"
    @check_answers_card_number = 0
    @question_number = get_question_number_from_hash(QUESTION_NUMBER_FROM_YEAR)
    @referral_register = referral_register
  end

  def answer_options
    first_code = FIRST_CODE_FROM_REFERRAL_REGISTER.fetch(@referral_register)
    LABELS.each_with_index.to_h { |label, index| [(first_code + index).to_s, { "value" => label }] }.freeze
  end

  FIRST_CODE_FROM_REFERRAL_REGISTER = { 3 => 21, 10 => 32 }.freeze

  LABELS = [
    "Referred to LA by health service",
    "Referred to LA by community learning disability team",
    "Referred to LA by community mental health team",
    "Referred to LA by adult social services",
    "Referred to LA by children's social care",
    "Referred to LA by police, probation, prison or youth offending team following a custodial sentence",
    "Referred to LA by police, probation, prison or youth offending team without a custodial sentence",
    "Referred to LA by voluntary agency",
    "Referred to LA by another LA",
    "Other referral",
    "Don't know",
  ].freeze

  QUESTION_NUMBER_FROM_YEAR = { 2027 => 91 }.freeze
end
