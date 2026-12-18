class Form::Lettings::Questions::PersonWorkingSituation < ::Form::Question
  def initialize(id, hsh, page, person_index:)
    super(id, hsh, page)
    @id = "ecstat#{person_index}"
    @type = "radio"
    @check_answers_card_number = person_index
    @person_index = person_index
    @question_number = get_person_question_number(BASE_QUESTION_NUMBERS)
    @answer_options = answer_options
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
    "9" => { "value" => "Child under 16" },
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
    "9" => { "value" => "Child under 16" },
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
    "9" => { "value" => "Child under 16" },
    "0" => { "value" => "Other" },
    "divider" => { "value" => true },
    "10" => { "value" => "Prefers not to say" },
  }.freeze

  def answer_options
    options = if form.start_year_2027_or_later?
                ANSWER_OPTIONS_2027_OR_LATER
              elsif form.start_year_2025_or_later?
                ANSWER_OPTIONS_2025_OR_LATER
              else
                ANSWER_OPTIONS
              end

    options.merge("9" => options["9"].merge("depends_on" => child_under_16_depends_on))
  end

  BASE_QUESTION_NUMBERS = { 2024 => 32, 2025 => 32, 2026 => 31, 2027 => 31 }.freeze

private

  def child_under_16_depends_on
    [
      { "age#{@person_index}_known" => 1 },
      { "age#{@person_index}_known" => nil },
      { "age#{@person_index}" => { "operator" => "<", "operand" => 16 } },
    ]
  end
end
