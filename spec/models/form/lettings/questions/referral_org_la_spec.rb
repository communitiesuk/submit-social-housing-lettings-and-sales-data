require "rails_helper"

RSpec.describe Form::Lettings::Questions::ReferralOrgLa, type: :model do
  subject(:question) { described_class.new(question_id, question_definition, page, from_housing_register) }

  let(:question_id) { nil }
  let(:question_definition) { nil }
  let(:page) { instance_double(Form::Page) }
  let(:from_housing_register) { true }
  let(:subsection) { instance_double(Form::Subsection) }
  let(:form) { instance_double(Form, start_date: Time.zone.today) }

  before do
    allow(page).to receive(:subsection).and_return(subsection)
    allow(subsection).to receive(:form).and_return(form)
  end

  it "has correct page" do
    expect(question.page).to eq(page)
  end

  it "has the correct id" do
    expect(question.id).to eq("referral_org")
  end

  it "has the correct type" do
    expect(question.type).to eq("radio")
  end

  it "is not marked as derived" do
    expect(question.derived?(nil)).to be false
  end

  it "has the correct question_number" do
    expect(question.question_number).to eq(91)
  end

  context "when from the housing register" do
    let(:from_housing_register) { true }

    it "has the correct answer_options" do
      expect(question.answer_options).to eq(
        {
          "21" => { "value" => "Referred to LA by health service" },
          "22" => { "value" => "Referred to LA by community learning disability team" },
          "23" => { "value" => "Referred to LA by community mental health team" },
          "24" => { "value" => "Referred to LA by adult social services" },
          "25" => { "value" => "Referred to LA by children's social care" },
          "26" => { "value" => "Referred to LA by police, probation, prison or youth offending team following a custodial sentence" },
          "27" => { "value" => "Referred to LA by police, probation, prison or youth offending team without a custodial sentence" },
          "28" => { "value" => "Referred to LA by voluntary agency" },
          "29" => { "value" => "Referred to LA by another LA" },
          "30" => { "value" => "Other referral" },
          "31" => { "value" => "Don't know" },
        },
      )
    end
  end

  context "when from outside the housing register" do
    let(:from_housing_register) { false }

    it "has the correct answer_options" do
      expect(question.answer_options).to eq(
        {
          "32" => { "value" => "Referred to LA by health service" },
          "33" => { "value" => "Referred to LA by community learning disability team" },
          "34" => { "value" => "Referred to LA by community mental health team" },
          "35" => { "value" => "Referred to LA by adult social services" },
          "36" => { "value" => "Referred to LA by children's social care" },
          "37" => { "value" => "Referred to LA by police, probation, prison or youth offending team following a custodial sentence" },
          "38" => { "value" => "Referred to LA by police, probation, prison or youth offending team without a custodial sentence" },
          "39" => { "value" => "Referred to LA by voluntary agency" },
          "40" => { "value" => "Referred to LA by another LA" },
          "41" => { "value" => "Other referral" },
          "42" => { "value" => "Don't know" },
        },
      )
    end
  end
end
