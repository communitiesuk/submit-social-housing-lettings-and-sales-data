class FormHandler
  include Singleton
  include CollectionTimeHelper
  attr_reader :forms

  SALES_SECTIONS = [
    Form::Sales::Sections::PropertyInformation,
    Form::Sales::Sections::Household,
    Form::Sales::Sections::Finances,
    Form::Sales::Sections::SaleInformation,
  ].freeze

  LETTINGS_SECTIONS = [
    Form::Lettings::Sections::TenancyAndProperty,
    Form::Lettings::Sections::Household,
    Form::Lettings::Sections::RentAndCharges,
  ].freeze

  def initialize
    @forms = get_all_forms
  end

  def get_form(form)
    @forms[form]
  end

  def current_lettings_form
    forms["current_lettings"]
  end

  def previous_lettings_form
    forms["previous_lettings"]
  end

  def next_lettings_form
    forms["next_lettings"]
  end

  def archived_lettings_form
    forms["archived_lettings"]
  end

  def current_sales_form
    forms["current_sales"]
  end

  def previous_sales_form
    forms["previous_sales"]
  end

  def archived_sales_form
    forms["archived_sales"]
  end

  def next_sales_form
    forms["next_sales"]
  end

  def sales_forms
    @sales_forms ||= {
      "current_sales" => Form.new(current_collection_start_year, SALES_SECTIONS, "sales"),
      "previous_sales" => Form.new(previous_collection_start_year, SALES_SECTIONS, "sales"),
      "next_sales" => Form.new(next_collection_start_year, SALES_SECTIONS, "sales"),
      "archived_sales" => Form.new(previous_collection_start_year - 1, SALES_SECTIONS, "sales"),
    }
    if @sales_forms.count { |_name, form| Time.zone.now.between?(form.start_date, form.edit_end_date) } == 1
      @sales_forms.delete("archived_sales")
    end
    @sales_forms
  end

  def ordered_questions_for_year(year, type)
    return [] unless year

    form_for_year = forms[form_name_from_start_year(year, type)]
    return [] unless form_for_year

    form_for_year.questions.uniq(&:id)
  end

  def deprecated_questions_by_preceding_question_id(current_form_questions, all_questions_from_previous_forms)
    current_form_question_ids = current_form_questions.map(&:id)
    deprecated_questions = {}
    all_questions_from_previous_forms.each_cons(2) do |preceding_question, question|
      next if current_form_question_ids.include?(question.id) || deprecated_questions.values.map(&:id).include?(question.id)

      if question.subsection.id == preceding_question.subsection.id
        deprecated_questions[preceding_question.id] = question
      else
        last_in_preceding_subsection = current_form_questions.rindex { |q| q.subsection.id == preceding_question.subsection.id }
        deprecated_questions[current_form_questions[last_in_preceding_subsection].id] = question
      end
    end
    deprecated_questions
  end

  def lettings_forms
    @lettings_forms ||= get_lettings_forms
  end

  def get_lettings_forms
    forms = {}
    forms["previous_lettings"] = Form.new(previous_collection_start_year, LETTINGS_SECTIONS, "lettings")
    if current_collection_start_year >= 2025
      forms["archived_lettings"] = Form.new(previous_collection_start_year - 1, LETTINGS_SECTIONS, "lettings")
    end
    forms["current_lettings"] = Form.new(current_collection_start_year, LETTINGS_SECTIONS, "lettings")
    forms["next_lettings"] = Form.new(next_collection_start_year, LETTINGS_SECTIONS, "lettings")

    if forms.count { |_name, form| Time.zone.now.between?(form.start_date, form.edit_end_date) } == 1
      forms.delete("archived_lettings")
    end

    forms
  end

  def lettings_form_for_start_year(year)
    lettings_forms.values.find { |form| form.start_date.year == year }
  end

  def sales_form_for_start_year(year)
    sales_forms.values.find { |form| form.start_date.year == year }
  end

  def form_name_from_start_year(year, type)
    form_mappings = { 0 => "current_#{type}", 1 => "previous_#{type}", -1 => "next_#{type}", 2 => "archived_#{type}" }
    form_mappings[current_collection_start_year - year]
  end

  def start_date_of_earliest_open_collection_period
    in_crossover_period? ? previous_collection_start_date : current_collection_start_date
  end

  def start_date_of_earliest_open_for_editing_collection_period
    in_edit_crossover_period? ? previous_collection_start_date : current_collection_start_date
  end

  def in_crossover_period?(now: Time.zone.now)
    lettings_in_crossover_period?(now:) || sales_in_crossover_period?(now:)
  end

  def in_edit_crossover_period?(now: Time.zone.now)
    lettings_in_edit_crossover_period?(now:) || sales_in_edit_crossover_period?(now:)
  end

  def lettings_in_crossover_period?(now: Time.zone.now)
    forms = lettings_forms.values
    forms.count { |form| now.between?(form.start_date, form.new_logs_end_date) } > 1
  end

  def lettings_in_edit_crossover_period?(now: Time.zone.now)
    forms = lettings_forms.values
    forms.count { |form| now.between?(form.start_date, form.edit_end_date) } > 1
  end

  def sales_in_crossover_period?(now: Time.zone.now)
    forms = sales_forms.values
    forms.count { |form| now.between?(form.start_date, form.new_logs_end_date) } > 1
  end

  def sales_in_edit_crossover_period?(now: Time.zone.now)
    forms = sales_forms.values
    forms.count { |form| now.between?(form.start_date, form.edit_end_date) } > 1
  end

  def use_fake_forms!(fake_forms = nil)
    @forms = fake_forms || get_all_forms
  end

  def use_real_forms!
    @lettings_forms = get_lettings_forms
    @forms = get_all_forms
  end

  def earliest_open_collection_start_date(now: Time.zone.now)
    if in_crossover_period?(now:)
      collection_start_date(now) - 1.year
    else
      collection_start_date(now)
    end
  end

  def earliest_open_for_editing_collection_start_date(now: Time.zone.now)
    if in_edit_crossover_period?(now:)
      collection_start_date(now) - 1.year
    else
      collection_start_date(now)
    end
  end

  def lettings_earliest_open_for_editing_collection_start_date(now: Time.zone.now)
    if lettings_in_edit_crossover_period?(now:)
      collection_start_date(now) - 1.year
    else
      collection_start_date(now)
    end
  end

  def sales_earliest_open_for_editing_collection_start_date(now: Time.zone.now)
    if sales_in_edit_crossover_period?(now:)
      collection_start_date(now) - 1.year
    else
      collection_start_date(now)
    end
  end

  def years_of_available_lettings_forms
    years = []
    lettings_forms.each_value do |form|
      years << form.start_date.year
    end
    years
  end

  def years_of_available_sales_forms
    years = []
    sales_forms.each_value do |form|
      years << form.start_date.year
    end
    years
  end

  def start_date_of_earliest_lettings_form
    lettings_forms.values.map(&:start_date).min
  end

private

  def get_all_forms
    lettings_forms.merge(sales_forms)
  end
end
