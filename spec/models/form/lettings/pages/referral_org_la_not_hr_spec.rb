require "rails_helper"

RSpec.describe Form::Lettings::Pages::ReferralOrgLaNotHr, type: :model do
  subject(:page) { described_class.new(page_id, page_definition, subsection) }

  let(:page_id) { nil }
  let(:page_definition) { nil }
  let(:subsection) { instance_double(Form::Subsection, form:) }
  let(:form) { instance_double(Form, start_date: Time.zone.today) }
  let(:la?) { nil }
  let(:organisation) { instance_double(Organisation, la?: la?) }
  let(:is_renewal?) { nil }
  let(:la_referral_is_from_outside_housing_register?) { nil }
  let(:log) { instance_double(LettingsLog, is_renewal?: is_renewal?, owning_organisation: organisation, la_referral_is_from_outside_housing_register?: la_referral_is_from_outside_housing_register?) }

  before do
    allow(subsection).to receive(:form).and_return(form)
  end

  it "has correct subsection" do
    expect(page.subsection).to eq(subsection)
  end

  it "has correct questions" do
    expect(page.questions.map(&:id)).to eq(%w[referral_org])
  end

  it "has the correct id" do
    expect(page.id).to eq("referral_org_la_not_hr")
  end

  it "has the correct description" do
    expect(page.description).to be_nil
  end

  it "has the correct depends_on" do
    expect(page.depends_on).to be_nil
  end

  context "and log owning organisation is not la" do
    let(:la?) { false }

    it "is not routed to" do
      expect(page.routed_to?(log, nil)).to be false
    end
  end

  context "and log owning organisation is la" do
    let(:la?) { true }

    context "when log is a renewal" do
      let(:is_renewal?) { true }

      it "is not routed to" do
        expect(page.routed_to?(log, nil)).to be false
      end
    end

    context "and log is not a renewal" do
      let(:is_renewal?) { false }

      context "and log referral is not from outside the housing register" do
        let(:la_referral_is_from_outside_housing_register?) { false }

        it "is not routed to" do
          expect(page.routed_to?(log, nil)).to be false
        end
      end

      context "and log referral is from outside the housing register" do
        let(:la_referral_is_from_outside_housing_register?) { true }

        it "is routed to" do
          expect(page.routed_to?(log, nil)).to be true
        end
      end
    end
  end
end
