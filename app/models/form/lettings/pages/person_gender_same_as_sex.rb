class Form::Lettings::Pages::PersonGenderSameAsSex < ::Form::Page
  def initialize(id, hsh, subsection, person_index:)
    super(id, hsh, subsection)
    @id = "person_#{person_index}_gender_same_as_sex"
    @person_index = person_index
  end

  def questions
    @questions ||= [
      Form::Lettings::Questions::GenderSameAsSex.new(nil, nil, self, person_index: @person_index),
      Form::Lettings::Questions::GenderDescription.new(nil, nil, self, person_index: @person_index),
    ]
  end

  def depends_on
    if form.start_year_2027_or_later?
      [
        {
          "details_known_#{@person_index}" => 0,
          "age#{@person_index}" => {
            "operator" => ">=",
            "operand" => 18,
          },
        },
        { "details_known_#{@person_index}" => 0, "age#{@person_index}" => nil },
      ]
    else
      [{ "details_known_#{@person_index}" => 0 }]
    end
  end
end
