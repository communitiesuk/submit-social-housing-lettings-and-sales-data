require "rails_helper"

RSpec.describe Form::Lettings::Pages::LondonRentValueCheck, type: :model do
  subject(:page) { described_class.new(nil, page_definition, subsection) }

  let(:page_definition) { nil }
  let(:subsection) { instance_double(Form::Subsection, form: instance_double(Form, start_date: Time.zone.local(2027, 4, 1))) }

  it "has correct subsection" do
    expect(page.subsection).to eq(subsection)
  end

  it "has correct questions" do
    expect(page.questions.map(&:id)).to eq(%w[london_rent_value_check])
  end

  it "has the correct id" do
    expect(page.id).to eq("london_rent_value_check")
  end

  it "has correct depends_on" do
    expect(page.depends_on).to eq([{ "london_rent_in_non_london_property?" => true }])
  end

  it "has the correct title_text" do
    expect(page.title_text).to eq({
      "translation" => "forms.2027.lettings.soft_validations.london_rent_value_check.title_text",
      "arguments" => [],
    })
  end

  it "has the correct informative_text" do
    expect(page.informative_text).to eq({
      "translation" => "forms.2027.lettings.soft_validations.london_rent_value_check.informative_text",
      "arguments" => [],
    })
  end

  it "has the correct interruption_screen_question_ids" do
    expect(page.interruption_screen_question_ids).to eq(%w[rent_type unitletas la postcode_full uprn])
  end
end
