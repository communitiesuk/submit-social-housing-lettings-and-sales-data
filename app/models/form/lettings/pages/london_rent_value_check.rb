class Form::Lettings::Pages::LondonRentValueCheck < ::Form::Page
  def initialize(id, hsh, subsection)
    super
    @id = "london_rent_value_check"
    @copy_key = "lettings.soft_validations.london_rent_value_check"
    @depends_on = [{ "london_rent_in_non_london_property?" => true }]
    @title_text = {
      "translation" => "forms.#{form.start_date.year}.#{@copy_key}.title_text",
      "arguments" => [],
    }
    @informative_text = {
      "translation" => "forms.#{form.start_date.year}.#{@copy_key}.informative_text",
      "arguments" => [],
    }
  end

  def questions
    @questions ||= [Form::Lettings::Questions::LondonRentValueCheck.new(nil, nil, self)]
  end

  def interruption_screen_question_ids
    %w[rent_type unitletas la postcode_full uprn]
  end
end
