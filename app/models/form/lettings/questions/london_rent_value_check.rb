class Form::Lettings::Questions::LondonRentValueCheck < ::Form::Question
  def initialize(id, hsh, page)
    super
    @id = "london_rent_value_check"
    @copy_key = "lettings.soft_validations.london_rent_value_check"
    @type = "interruption_screen"
    @answer_options = ANSWER_OPTIONS
    @hidden_in_check_answers = { "depends_on" => [{ "london_rent_value_check" => 0 }, { "london_rent_value_check" => 1 }] }
  end

  ANSWER_OPTIONS = { "0" => { "value" => "Yes" }, "1" => { "value" => "No" } }.freeze
end
