require "rails_helper"

RSpec.describe Form::Lettings::Questions::PreviousLetType, type: :model do
  include CollectionTimeHelper

  subject(:question) { described_class.new(nil, nil, page) }

  let(:page) { instance_double(Form::Page) }
  let(:subsection) { instance_double(Form::Subsection) }
  let(:form) { instance_double(Form, start_date: current_collection_start_date, start_year_2025_or_later?: true, start_year_2027_or_later?: false) }

  before do
    allow(page).to receive(:subsection).and_return(subsection)
    allow(subsection).to receive(:form).and_return(form)
  end

  it "has correct page" do
    expect(question.page).to eq page
  end

  it "has the correct id" do
    expect(question.id).to eq "unitletas"
  end

  it "has the correct type" do
    expect(question.type).to eq "radio"
  end

  it "is not marked as derived" do
    expect(question.derived?(nil)).to be false
  end

  context "with 2024/25 form" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2024, 4, 1), start_year_2025_or_later?: false, start_year_2027_or_later?: false) }

    it "has the correct answer options" do
      expect(question.answer_options).to eq({
        "1" => { "value" => "Social rent basis" },
        "2" => { "value" => "Affordable rent basis" },
        "5" => { "value" => "London Affordable Rent basis" },
        "6" => { "value" => "Rent to Buy basis" },
        "7" => { "value" => "London Living Rent basis" },
        "8" => { "value" => "Another Intermediate Rent basis" },
        "divider" => { "value" => true },
        "3" => { "value" => "Don’t know" },
      })
    end

    it "has the correct question number" do
      expect(question.question_number).to eq(17)
    end
  end

  context "with collection year on or after 2025" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2025, 4, 1), start_year_2025_or_later?: true, start_year_2027_or_later?: false) }

    it "has the correct answer options" do
      expect(question.answer_options).to eq({
        "1" => { "value" => "Social rent basis" },
        "2" => { "value" => "Affordable rent basis" },
        "5" => { "value" => "London Affordable Rent basis" },
        "6" => { "value" => "Rent to Buy basis" },
        "7" => { "value" => "London Living Rent basis" },
        "8" => { "value" => "Another Intermediate Rent basis" },
        "9" => { "value" => "Specified accommodation - exempt accommodation, managed properties, refuges and local authority hostels" },
        "divider" => { "value" => true },
        "3" => { "value" => "Don’t know" },
      })
    end

    it "has the correct question number" do
      expect(question.question_number).to eq(14)
    end
  end

  context "with collection year on or after 2027" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2027, 4, 1), start_year_2025_or_later?: true, start_year_2027_or_later?: true) }

    it "has the correct answer options" do
      expect(question.answer_options).to eq({
        "1" => { "value" => "Social rent basis" },
        "2" => { "value" => "Affordable rent basis" },
        "5" => { "value" => "London Affordable Rent basis" },
        "6" => { "value" => "Rent to Buy basis" },
        "7" => { "value" => "London Living Rent basis - Specific type of intermediate rented housing available in London, in line with GLA guidance" },
        "10" => { "value" => "Key Worker Living Rent basis - Specific type of intermediate rented housing available in London, in line with GLA guidance" },
        "8" => { "value" => "Another Intermediate Rent basis" },
        "9" => { "value" => "Specified accommodation - exempt accommodation, managed properties, refuges and local authority hostels" },
        "divider" => { "value" => true },
        "3" => { "value" => "Don’t know" },
      })
    end

    it "shows Key Worker Living Rent basis directly after London Living Rent basis" do
      expect(question.answer_options.keys).to eq(%w[1 2 5 6 7 10 8 9 divider 3])
    end

    it "has the correct question number" do
      expect(question.question_number).to eq(14)
    end
  end
end
