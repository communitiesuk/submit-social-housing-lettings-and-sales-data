require "rails_helper"

RSpec.describe Form::Lettings::Questions::ReasonablePreferenceReason, type: :model do
  include CollectionTimeHelper

  subject(:question) { described_class.new(nil, nil, page) }

  let(:year) { current_collection_start_year }
  let(:start_year_2027_or_later?) { false }
  let(:form) { instance_double(Form, start_date: collection_start_date_for_year(year), start_year_2027_or_later?: start_year_2027_or_later?) }
  let(:page) { instance_double(Form::Page, subsection: instance_double(Form::Subsection, form:)) }

  it "has the correct id" do
    expect(question.id).to eq("reasonable_preference_reason")
  end

  it "has correct page" do
    expect(question.page).to eq(page)
  end

  it "has the correct type" do
    expect(question.type).to eq("checkbox")
  end

  it "is not marked as derived" do
    expect(question.derived?(nil)).to be false
  end

  it "has the correct check_answers_card_number" do
    expect(question.check_answers_card_number).to eq(0)
  end

  context "with 2025 logs" do
    let(:year) { 2025 }

    it "has the correct question_number" do
      expect(question.question_number).to eq(82)
    end

    it "has the correct answer_options" do
      expect(question.answer_options).to eq({
        "rp_homeless" => { "value" => "They were homeless or about to lose their home (within 56 days)" },
        "rp_insan_unsat" => { "value" => "They were living in unsanitary, overcrowded or unsatisfactory housing" },
        "rp_medwel" => { "value" => "They needed to move due to medical and welfare reasons (including disability)" },
        "rp_hardship" => { "value" => "They needed to move to avoid hardship to themselves or others" },
        "divider" => { "value" => true },
        "rp_dontknow" => { "value" => "Don’t know" },
      })
    end
  end

  context "with 2026 logs" do
    let(:year) { 2026 }

    it "has the correct question_number" do
      expect(question.question_number).to eq(89)
    end

    it "has the correct answer_options" do
      expect(question.answer_options).to eq({
        "rp_homeless" => { "value" => "They were homeless or about to lose their home (within 56 days)" },
        "rp_insan_unsat" => { "value" => "They were living in unsanitary, overcrowded or unsatisfactory housing" },
        "rp_medwel" => { "value" => "They needed to move due to medical and welfare reasons (including disability)" },
        "rp_hardship" => { "value" => "They needed to move to avoid hardship to themselves or others" },
        "divider" => { "value" => true },
        "rp_dontknow" => { "value" => "Don’t know" },
      })
    end
  end

  context "with 2027 logs" do
    let(:year) { 2027 }
    let(:start_year_2027_or_later?) { true }

    it "has the correct question_number" do
      expect(question.question_number).to eq(89)
    end

    it "has the correct answer_options" do
      expect(question.answer_options).to eq({
        "rp_homeless" => { "value" => "They were homeless or about to lose their home (within 56 days)" },
        "rp_insan_unsat" => { "value" => "They were living in unsanitary, overcrowded or unsatisfactory housing" },
        "rp_medwel" => { "value" => "They needed to move due to medical and welfare reasons (including disability and domestic violence)" },
        "rp_hardship" => { "value" => "They needed to move to avoid hardship to themselves or others" },
        "divider" => { "value" => true },
        "rp_dontknow" => { "value" => "Don’t know" },
      })
    end
  end
end
