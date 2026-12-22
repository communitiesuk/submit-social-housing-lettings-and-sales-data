class Form::Lettings::Questions::LeadTenantWorkingSituation < ::Form::Question
  def initialize(id, hsh, page)
    super
    @id = "ecstat1"
    @type = "radio"
    @check_answers_card_number = 1
    @answer_options = answer_options
    @question_number = get_question_number_from_hash(QUESTION_NUMBER_FROM_YEAR)
  end

  ANSWER_OPTIONS = {
    "1" => { "value" => "Full-time – 30 hours or more" },
    "2" => { "value" => "Part-time – Less than 30 hours" },
    "7" => { "value" => "Full-time student" },
    "3" => { "value" => "In government training into work" },
    "4" => { "value" => "Jobseeker" },
    "6" => { "value" => "Not seeking work" },
    "8" => { "value" => "Unable to work because of long term sick or disability" },
    "5" => { "value" => "Retired" },
    "0" => { "value" => "Other" },
    "divider" => { "value" => true },
    "10" => { "value" => "Prefers not to say" },
  }.freeze

  ANSWER_OPTIONS_2025_OR_LATER = {
    "1" => { "value" => "Full-time – 30 hours or more per week" },
    "2" => { "value" => "Part-time – Less than 30 hours per week" },
    "7" => { "value" => "Full-time student" },
    "3" => { "value" => "In government training into work" },
    "4" => { "value" => "Jobseeker" },
    "6" => { "value" => "Not seeking work" },
    "8" => { "value" => "Unable to work because of long-term sickness or disability" },
    "5" => { "value" => "Retired" },
    "0" => { "value" => "Other" },
    "divider" => { "value" => true },
    "10" => { "value" => "Prefers not to say" },
  }.freeze

  ANSWER_OPTIONS_2027_OR_LATER = {
    "1" => { "value" => "Full-time – 30 hours or more per week" },
    "2" => { "value" => "Part-time – Less than 30 hours per week" },
    "7" => { "value" => "Full-time student" },
    "3" => { "value" => "In government training into work" },
    "4" => { "value" => "Jobseeker" },
    "6" => { "value" => "Not seeking work" },
    "8" => { "value" => "Unable to work because of long-term sickness or disability" },
    "11" => { "value" => "Unable to work due to caring responsibilities" },
    "5" => { "value" => "Retired" },
    "0" => { "value" => "Other" },
    "divider" => { "value" => true },
    "10" => { "value" => "Prefers not to say" },
  }.freeze

  QUESTION_NUMBER_FROM_YEAR = { 2024 => 36, 2025 => 36, 2026 => 36, 2027 => 36 }.freeze

  def answer_options
    if form.start_year_2027_or_later?
      ANSWER_OPTIONS_2027_OR_LATER
    elsif form.start_year_2025_or_later?
      ANSWER_OPTIONS_2025_OR_LATER
    else
      ANSWER_OPTIONS
    end
  end
end
