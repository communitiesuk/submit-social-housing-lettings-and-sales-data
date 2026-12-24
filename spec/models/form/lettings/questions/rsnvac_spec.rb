require "rails_helper"

RSpec.describe Form::Lettings::Questions::Rsnvac, type: :model do
  include CollectionTimeHelper

  subject(:question) { described_class.new(question_id, question_definition, page) }

  let(:question_id) { nil }
  let(:question_definition) { nil }
  let(:page) { instance_double(Form::Page) }
  let(:subsection) { instance_double(Form::Subsection) }
  let(:form) { instance_double(Form, start_date: current_collection_start_date, start_year_2027_or_later?: false) }

  before do
    allow(page).to receive(:subsection).and_return(subsection)
    allow(subsection).to receive(:form).and_return(form)
  end

  it "has correct page" do
    expect(question.page).to eq(page)
  end

  it "has the correct id" do
    expect(question.id).to eq("rsnvac")
  end

  it "has the correct type" do
    expect(question.type).to eq("radio")
  end

  it "is not marked as derived" do
    expect(question.derived?(nil)).to be false
  end

  it "has the correct answer_options before 2027" do
    expect(question.answer_options).to eq({
      "14" => {
        "value" => "Renewal of fixed-term tenancy",
        "hint" => "To the same tenant in the same property, except if was previously used as temporary accommodation.",
      },
      "9" => {
        "value" => "Re-let to tenant who occupied same property as temporary accommodation",
      },
      "13" => {
        "value" => "Internal transfer",
        "hint" => "Where a tenant moved from one social housing property to another property. Their landlord may be the same or may have changed.",
      },
      "12" => {
        "value" => "Tenant moved to other social housing provider",
      },
      "8" => {
        "value" => "Tenant moved to private sector or other accommodation",
      },
      "18" => {
        "value" => "Tenant moved to care home",
      },
      "20" => {
        "value" => "Tenant moved to long-stay hospital or similar institution",
      },
      "5" => {
        "value" => "Tenant died with no succession",
      },
      "19" => {
        "value" => "Tenant involved in a succession downsize",
      },
      "6" => {
        "value" => "Tenant abandoned property",
      },
      "10" => {
        "value" => "Tenant was evicted due to rent arrears",
      },
      "11" => {
        "value" => "Tenant was evicted due to anti-social behaviour",
      },
      "21" => {
        "value" => "Tenant was evicted due to both rent arrears and anti-social behaviour",
      },
      "22" => {
        "value" => "Any other reason",
      },
    })
  end

  context "with 2024/25 form" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2024, 4, 1), start_year_2027_or_later?: false) }

    it "has the correct question number" do
      expect(question.question_number).to eq(18)
    end
  end

  context "with 2025/26 form" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2025, 4, 1), start_year_2027_or_later?: false) }

    it "has the correct question number" do
      expect(question.question_number).to eq(15)
    end
  end

  context "with 2026/27 form" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2026, 4, 1), start_year_2027_or_later?: false) }

    it "has the correct question number" do
      expect(question.question_number).to eq(15)
    end

    it "does not include the 2027 answer options" do
      expect(question.answer_options.keys).not_to include("23", "24", "25", "26")
    end
  end

  context "with 2027/28 form" do
    let(:form) { instance_double(Form, start_date: Time.zone.local(2027, 4, 1), start_year_2027_or_later?: true) }

    it "has the correct question number" do
      expect(question.question_number).to eq(15)
    end

    it "has the correct answer_options in the correct order" do
      expect(question.answer_options).to eq({
        "14" => {
          "value" => "Renewal of fixed-term tenancy",
          "hint" => "To the same tenant in the same property, except if was previously used as temporary accommodation.",
        },
        "9" => {
          "value" => "Re-let to tenant who occupied same property as temporary accommodation",
        },
        "13" => {
          "value" => "Internal transfer",
          "hint" => "Where a tenant moved from one social housing property to another property. Their landlord may be the same or may have changed.",
        },
        "12" => {
          "value" => "Tenant moved to other social housing provider",
        },
        "8" => {
          "value" => "Tenant moved to private sector or other accommodation",
        },
        "23" => {
          "value" => "Tenant moved to home ownership",
        },
        "18" => {
          "value" => "Tenant moved to care home",
        },
        "20" => {
          "value" => "Tenant moved to long-stay hospital or similar institution",
        },
        "24" => {
          "value" => "Tenant moved to suitable alternative accommodation due to domestic abuse",
        },
        "25" => {
          "value" => "Tenant moved to suitable alternative accommodation due to redevelopment",
        },
        "5" => {
          "value" => "Tenant died with no succession",
        },
        "19" => {
          "value" => "Tenant involved in a succession downsize",
        },
        "6" => {
          "value" => "Tenant abandoned property",
        },
        "10" => {
          "value" => "Tenant was evicted due to rent arrears",
        },
        "11" => {
          "value" => "Tenant was evicted due to anti-social behaviour",
        },
        "21" => {
          "value" => "Tenant was evicted due to both rent arrears and anti-social behaviour",
        },
        "26" => {
          "value" => "Tenant was evicted due to domestic abuse (perpetrator)",
        },
        "22" => {
          "value" => "Any other reason",
        },
      })
      expect(question.answer_options.keys).to eq(%w[14 9 13 12 8 23 18 20 24 25 5 19 6 10 11 21 26 22])
    end
  end
end
