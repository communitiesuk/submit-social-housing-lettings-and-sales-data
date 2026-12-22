require "rails_helper"

RSpec.describe Form::Lettings::Questions::PersonWorkingSituation, type: :model do
  subject(:question) { described_class.new(nil, question_definition, page, person_index:) }

  let(:question_definition) { nil }
  let(:page) { instance_double(Form::Page, subsection: instance_double(Form::Subsection, form: instance_double(Form, start_date: Time.zone.local(2025, 4, 4), start_year_2026_or_later?: false, start_year_2027_or_later?: false, person_question_count: 4))) }
  let(:person_index) { 2 }

  before do
    allow(page.subsection.form).to receive(:start_year_2025_or_later?).and_return(true)
  end

  it "has correct page" do
    expect(question.page).to eq(page)
  end

  it "has the correct type" do
    expect(question.type).to eq("radio")
  end

  it "is not marked as derived" do
    expect(question.derived?(nil)).to be false
  end

  it "has the correct answer_options" do
    expect(question.answer_options).to eq("0" => { "value" => "Other" },
                                          "1" => { "value" => "Full-time – 30 hours or more per week" },
                                          "10" => { "value" => "Prefers not to say" },
                                          "2" => { "value" => "Part-time – Less than 30 hours per week" },
                                          "3" => { "value" => "In government training into work" },
                                          "4" => { "value" => "Jobseeker" },
                                          "5" => { "value" => "Retired" },
                                          "6" => { "value" => "Not seeking work" },
                                          "7" => { "value" => "Full-time student" },
                                          "8" => { "value" => "Unable to work because of long-term sickness or disability" },
                                          "9" => {
                                            "depends_on" => [
                                              { "age2_known" => 1 },
                                              { "age2_known" => nil },
                                              { "age2" => { "operand" => 16, "operator" => "<" } },
                                            ],
                                            "value" => "Child under 16",
                                          },
                                          "divider" => { "value" => true })
  end

  it "has the correct question_number" do
    expect(question.question_number).to eq(40)
  end

  context "with 2024/25 form" do
    before do
      allow(page.subsection.form).to receive_messages(start_date: Time.zone.local(2024, 4, 1), start_year_2025_or_later?: false)
    end

    it "has the correct answer_options" do
      expect(question.answer_options).to eq({
        "1" => { "value" => "Full-time – 30 hours or more" },
        "2" => { "value" => "Part-time – Less than 30 hours" },
        "7" => { "value" => "Full-time student" },
        "3" => { "value" => "In government training into work" },
        "4" => { "value" => "Jobseeker" },
        "6" => { "value" => "Not seeking work" },
        "8" => { "value" => "Unable to work because of long term sick or disability" },
        "5" => { "value" => "Retired" },
        "9" => {
          "value" => "Child under 16",
          "depends_on" => [
            { "age2_known" => 1 },
            { "age2_known" => nil },
            { "age2" => { "operator" => "<", "operand" => 16 } },
          ],
        },
        "0" => { "value" => "Other" },
        "divider" => { "value" => true },
        "10" => { "value" => "Prefers not to say" },
      })
    end
  end

  context "with collection year on or after 2026" do
    before do
      allow(page.subsection.form).to receive_messages(start_date: Time.zone.local(2026, 4, 1), start_year_2026_or_later?: true)
    end

    it "has the correct question_number" do
      expect(question.question_number).to eq(39)
    end
  end

  context "with collection year on or after 2027" do
    before do
      allow(page.subsection.form).to receive_messages(start_date: Time.zone.local(2027, 4, 1), start_year_2026_or_later?: true, start_year_2027_or_later?: true)
    end

    it "has the correct answer_options" do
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
        "9" => {
          "value" => "Child under 16",
          "depends_on" => [
            { "age2_known" => 1 },
            { "age2_known" => nil },
            { "age2" => { "operator" => "<", "operand" => 16 } },
          ],
        },
        "0" => { "value" => "Other" },
        "divider" => { "value" => true },
        "10" => { "value" => "Prefers not to say" },
      })
    end
  end

  it "has correct conditional for" do
    expect(question.conditional_for).to be_nil
  end

  it "has the correct hidden_in_check_answers" do
    expect(question.hidden_in_check_answers).to be_nil
  end

  context "with person 2" do
    it "has the correct id" do
      expect(question.id).to eq("ecstat2")
    end

    it "has the correct check_answers_card_number" do
      expect(question.check_answers_card_number).to eq(2)
    end
  end

  context "with person 3" do
    let(:person_index) { 3 }

    it "has the correct id" do
      expect(question.id).to eq("ecstat3")
    end

    it "has the correct check_answers_card_number" do
      expect(question.check_answers_card_number).to eq(3)
    end
  end
end
