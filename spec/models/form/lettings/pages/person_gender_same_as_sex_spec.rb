require "rails_helper"

RSpec.describe Form::Lettings::Pages::PersonGenderSameAsSex, type: :model do
  subject(:page) { described_class.new(nil, page_definition, subsection, person_index:) }

  let(:page_definition) { nil }
  let(:start_year_2027_or_later?) { false }
  let(:person_question_count) { 4 }
  let(:form) { instance_double(Form, start_date: Time.zone.local(2026, 4, 1), start_year_2027_or_later?: start_year_2027_or_later?, person_question_count:) }
  let(:subsection) { instance_double(Form::Subsection, form:) }
  let(:person_index) { 2 }

  it "has correct subsection" do
    expect(page.subsection).to eq(subsection)
  end

  it "has the correct description" do
    expect(page.description).to be_nil
  end

  context "with person 2" do
    it "has correct questions" do
      expect(page.questions.map(&:id)).to eq(%w[gender_same_as_sex2 gender_description2])
    end

    it "has the correct id" do
      expect(page.id).to eq("person_2_gender_same_as_sex")
    end

    context "with start year < 2027", metadata: { year: 26 } do
      it "has correct depends_on" do
        expect(page.depends_on).to eq(
          [{ "details_known_2" => 0 }],
        )
      end
    end

    context "with start year >= 2027", metadata: { year: 27 } do
      let(:start_year_2027_or_later?) { true }

      it "has correct depends_on" do
        expect(page.depends_on).to eq(
          [
            {
              "details_known_2" => 0,
              "age2" => {
                "operator" => ">=",
                "operand" => 18,
              },
            },
          ],
        )
      end
    end
  end

  context "with person 3" do
    let(:person_index) { 3 }

    it "has correct questions" do
      expect(page.questions.map(&:id)).to eq(%w[gender_same_as_sex3 gender_description3])
    end

    it "has the correct id" do
      expect(page.id).to eq("person_3_gender_same_as_sex")
    end

    context "with start year < 2027", metadata: { year: 26 } do
      it "has correct depends_on" do
        expect(page.depends_on).to eq(
          [{ "details_known_3" => 0 }],
        )
      end
    end

    context "with start year >= 2027", metadata: { year: 27 } do
      let(:start_year_2027_or_later?) { true }

      it "has correct depends_on" do
        expect(page.depends_on).to eq(
          [
            {
              "details_known_3" => 0,
              "age3" => {
                "operator" => ">=",
                "operand" => 18,
              },
            },
          ],
        )
      end
    end
  end

  describe "routing" do
    subject(:page) { real_form.get_page("person_2_gender_same_as_sex") }

    let(:real_form) { FormHandler.instance.lettings_form_for_start_year(2027) }
    let(:startdate) { Time.zone.local(2027, 10, 1) }
    let(:user) { create(:user) }
    let(:log) do
      build(
        :lettings_log,
        :setup_completed,
        assigned_to: user,
        startdate:,
        hhmemb: 2,
        details_known_2:,
        age2_known:,
        age2:,
      )
    end
    let(:details_known_2) { 0 }
    let(:age2_known) { 0 }
    let(:age2) { 30 }

    around do |example|
      Timecop.freeze(Time.zone.local(2027, 10, 1)) do
        FormHandler.instance.use_real_forms!
        example.run
      end
      Timecop.return
      FormHandler.instance.use_real_forms!
    end

    context "with the 2027 form", metadata: { year: 27 } do
      it "uses a log whose household characteristics subsection is enabled" do
        expect(page.subsection.enabled?(log)).to be true
      end

      context "when the person is under 18" do
        let(:age2) { 17 }

        it "is not routed to" do
          expect(page.routed_to?(log, nil)).to be false
        end
      end

      context "when the person is 18" do
        let(:age2) { 18 }

        it "is routed to" do
          expect(page.routed_to?(log, nil)).to be true
        end
      end

      context "when the person is over 18" do
        let(:age2) { 30 }

        it "is routed to" do
          expect(page.routed_to?(log, nil)).to be true
        end
      end

      context "when the person's age is not known" do
        let(:age2_known) { 1 }
        let(:age2) { nil }

        it "is not routed to" do
          expect(page.routed_to?(log, nil)).to be false
        end
      end

      context "when the person's details are not known" do
        let(:details_known_2) { 1 }

        it "is not routed to" do
          expect(page.routed_to?(log, nil)).to be false
        end
      end

      context "when the person's age changes to under 18 after gender has been answered" do
        before do
          log.gender_same_as_sex2 = 2
          log.gender_description2 = "Some gender identity"
          log.age2 = 10
          log.valid?
        end

        it "clears gender_same_as_sex" do
          expect(log.gender_same_as_sex2).to be_nil
        end

        it "clears gender_description" do
          expect(log.gender_description2).to be_nil
        end
      end

      context "when the person's age changes to unknown after gender has been answered" do
        before do
          log.gender_same_as_sex2 = 2
          log.gender_description2 = "Some gender identity"
          log.age2_known = 1
          log.age2 = nil
          log.valid?
        end

        it "clears gender_same_as_sex" do
          expect(log.gender_same_as_sex2).to be_nil
        end

        it "clears gender_description" do
          expect(log.gender_description2).to be_nil
        end
      end
    end

    context "with the 2026 form", metadata: { year: 26 } do
      let(:real_form) { FormHandler.instance.lettings_form_for_start_year(2026) }
      let(:startdate) { Time.zone.local(2026, 10, 1) }

      it "uses a log whose household characteristics subsection is enabled" do
        expect(page.subsection.enabled?(log)).to be true
      end

      context "when the person is under 18" do
        let(:age2) { 10 }

        it "is still routed to" do
          expect(page.routed_to?(log, nil)).to be true
        end
      end
    end
  end
end
