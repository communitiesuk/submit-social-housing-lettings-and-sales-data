require "rails_helper"

RSpec.describe Form::Lettings::Questions::LeadTenantWorkingSituation, type: :model do
  subject(:question) { described_class.new(nil, nil, page) }

  let(:page) { instance_double(Form::Page) }
  let(:subsection) { instance_double(Form::Subsection) }
  let(:form) { instance_double(Form, start_date: Time.zone.local(2026, 4, 1), start_year_2025_or_later?: true, start_year_2027_or_later?: false) }

  before do
    allow(page).to receive(:subsection).and_return(subsection)
    allow(subsection).to receive(:form).and_return(form)
  end

  it "has correct page" do
    expect(question.page).to eq page
  end

  it "has the correct id" do
    expect(question.id).to eq "ecstat1"
  end

  it "has the correct type" do
    expect(question.type).to eq "radio"
  end

  it "is not marked as derived" do
    expect(question.derived?(nil)).to be false
  end

  it "has the correct check_answers_card_number" do
    expect(question.check_answers_card_number).to eq 1
  end

  context "with 2024/25 form" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2024, 4, 1), start_year_2025_or_later?: false, start_year_2027_or_later?: false) }

    it "has the correct answer options" do
      expect(question.answer_options).to eq({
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
      })
    end
  end

  context "with collection year on or after 2025" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2025, 4, 1), start_year_2025_or_later?: true, start_year_2027_or_later?: false) }

    it "has the correct answer options" do
      expect(question.answer_options).to eq({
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
      })
    end
  end

  context "with collection year on or after 2027" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2027, 4, 1), start_year_2025_or_later?: true, start_year_2027_or_later?: true) }

    it "has the correct answer options" do
      expect(question.answer_options).to eq({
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
      })
    end
  end
end
