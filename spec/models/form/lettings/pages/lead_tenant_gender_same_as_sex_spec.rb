require "rails_helper"

RSpec.describe Form::Lettings::Pages::LeadTenantGenderSameAsSex, type: :model do
  subject(:page) { described_class.new(nil, page_definition, subsection) }

  let(:page_definition) { nil }
  let(:form) { instance_double(Form, start_date: Time.zone.local(2027, 4, 1), person_question_count: 5) }
  let(:subsection) { instance_double(Form::Subsection, form:) }

  it "has correct subsection" do
    expect(page.subsection).to eq(subsection)
  end

  it "has the correct id" do
    expect(page.id).to eq("lead_tenant_gender_same_as_sex")
  end

  it "has correct questions" do
    expect(page.questions.map(&:id)).to eq(%w[gender_same_as_sex1 gender_description1])
  end

  it "has correct depends_on, with no age condition" do
    expect(page.depends_on).to eq([{ "declaration" => 1 }])
  end

  describe "routing", metadata: { year: 27 } do
    subject(:page) { real_form.get_page("lead_tenant_gender_same_as_sex") }

    let(:real_form) { FormHandler.instance.lettings_form_for_start_year(2027) }
    let(:user) { create(:user) }
    let(:log) { build(:lettings_log, :setup_completed, assigned_to: user, age1_known:, age1:) }
    let(:age1_known) { 0 }
    let(:age1) { 30 }

    around do |example|
      Timecop.freeze(Time.zone.local(2027, 10, 1)) do
        FormHandler.instance.use_real_forms!
        example.run
      end
      Timecop.return
      FormHandler.instance.use_real_forms!
    end

    it "uses a log whose household characteristics subsection is enabled" do
      expect(page.subsection.enabled?(log)).to be true
    end

    context "when the lead tenant is under 18" do
      let(:age1_known) { 0 }
      let(:age1) { 16 }

      it "is routed to" do
        expect(page.routed_to?(log, nil)).to be true
      end
    end

    context "when the lead tenant is 18 or over" do
      let(:age1_known) { 0 }
      let(:age1) { 30 }

      it "is routed to" do
        expect(page.routed_to?(log, nil)).to be true
      end
    end

    context "when the lead tenant's age is not known" do
      let(:age1_known) { 1 }
      let(:age1) { nil }

      it "is routed to" do
        expect(page.routed_to?(log, nil)).to be true
      end
    end
  end
end
