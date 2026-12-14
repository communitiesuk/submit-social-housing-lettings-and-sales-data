class Form::Lettings::Questions::RentType < ::Form::Question
  def initialize(id, hsh, page)
    super
    @id = "rent_type"
    @copy_key = "lettings.setup.rent_type.rent_type"
    @type = "radio"
    @top_guidance_partial = "rent_type_definitions"
    @answer_options = answer_options
    @conditional_for = { "irproduct_other" => [5] }
    @question_number = get_question_number_from_hash(QUESTION_NUMBER_FROM_YEAR) if form.start_date.present?
  end

  ANSWER_OPTIONS = {
    "0" => { "value" => "Social Rent" },
    "1" => { "value" => "Affordable Rent" },
    "2" => { "value" => "London Affordable Rent" },
    "3" => { "value" => "Rent to Buy" },
    "4" => { "value" => "London Living Rent" },
    "5" => { "value" => "Other intermediate rent product" },
  }.freeze

  ANSWER_OPTIONS_2025_OR_LATER = {
    "0" => { "value" => "Social Rent" },
    "1" => { "value" => "Affordable Rent" },
    "2" => { "value" => "London Affordable Rent" },
    "3" => { "value" => "Rent to Buy" },
    "4" => { "value" => "London Living Rent" },
    "5" => { "value" => "Other intermediate rent product" },
    "6" => { "value" => "Specified accommodation - exempt accommodation, managed properties, refuges and local authority hostels" },
  }.freeze

  ANSWER_OPTIONS_2027_OR_LATER = {
    "0" => { "value" => "Social Rent" },
    "1" => { "value" => "Affordable Rent" },
    "2" => { "value" => "London Affordable Rent" },
    "3" => { "value" => "Rent to Buy" },
    "4" => { "value" => "London Living Rent - Specific type of intermediate rented housing available in London, in line with GLA guidance" },
    "7" => { "value" => "Key Worker Living Rent - Specific type of intermediate rented housing available in London, in line with GLA guidance" },
    "5" => { "value" => "Other intermediate rent product" },
    "6" => { "value" => "Specified accommodation - exempt accommodation, managed properties, refuges and local authority hostels" },
  }.freeze

  QUESTION_NUMBER_FROM_YEAR = { 2024 => 8, 2025 => 8, 2026 => 8, 2027 => 8 }.freeze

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
