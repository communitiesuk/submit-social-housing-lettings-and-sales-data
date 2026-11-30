class Form::Section
  attr_accessor :id, :label, :description, :subsections, :form

  def initialize(id, _hsh, form)
    @id = id
    @form = form
  end

  def displayed_in_tasklist?(log)
    subsections.any? { |subsection| subsection.displayed_in_tasklist?(log) }
  end
end
