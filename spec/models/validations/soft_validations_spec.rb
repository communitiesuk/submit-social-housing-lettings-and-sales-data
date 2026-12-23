require "rails_helper"

RSpec.describe Validations::SoftValidations do
  include CollectionTimeHelper

  let(:organisation) { build(:organisation, provider_type: "PRP", id: 123) }
  let(:start_year) { current_collection_start_year }
  let(:record) { build(:lettings_log, owning_organisation: organisation, startdate: collection_start_date_for_year(start_year)) }

  describe "rent min max validations" do
    before do
      LaRentRange.create!(
        ranges_rent_id: "1",
        la: "E07000223",
        beds: 1,
        lettype: 1,
        soft_min: 12.41,
        soft_max: 89.54,
        hard_min: 9.87,
        hard_max: 100.99,
        start_year: current_collection_start_year,
      )

      record.la = "E07000223"
      record.needstype = 1
      record.rent_type = 0
      record.beds = 1
      record.period = 1
      record.startdate = current_collection_start_date
    end

    context "when validating soft min" do
      before do
        record.brent = 11
      end

      it "returns out of soft min range if no startdate is given" do
        record.startdate = nil
        expect(record)
          .not_to be_rent_in_soft_min_range
      end

      it "returns out of soft min range if no brent is given" do
        record.brent = nil
        expect(record)
          .not_to be_rent_in_soft_min_range
      end

      it "returns true if weekly rent is in soft min range" do
        expect(record)
          .to be_rent_in_soft_min_range
      end
    end

    context "when validating soft max" do
      before do
        record.brent = 90
      end

      it "returns out of soft max range if no startdate is given" do
        record.startdate = nil
        expect(record)
          .not_to be_rent_in_soft_max_range
      end

      it "returns out of soft max range if no brent is given" do
        record.brent = nil
        expect(record)
          .not_to be_rent_in_soft_max_range
      end

      it "returns true if weekly rent is in soft max range" do
        expect(record)
          .to be_rent_in_soft_max_range
      end
    end
  end

  describe "retirement soft validations" do
    before do
      record.age1 = age1
      record.ecstat1 = ecstat1
    end

    context "when the tenant is under the expected retirement age" do
      let(:age1) { 60 }

      context "and the tenant's economic status is nil" do
        let(:ecstat1) { nil }

        it "does not show the interruption screen" do
          expect(record).not_to be_person_1_retired_under_soft_min_age
        end
      end

      context "and the tenant is retired" do
        let(:ecstat1) { 5 }

        it "does show the interruption screen" do
          expect(record).to be_person_1_retired_under_soft_min_age
        end
      end

      context "and the tenant is not retired" do
        let(:ecstat1) { 3 }

        it "does not show the interruption screen" do
          expect(record).not_to be_person_1_retired_under_soft_min_age
        end
      end

      context "and the tenant prefers not to say" do
        let(:ecstat1) { 10 }

        it "does not show the interruption screen" do
          expect(record).not_to be_person_1_retired_under_soft_min_age
        end
      end
    end

    context "when the tenant is over the expected retirement age" do
      let(:age1) { 76 }

      context "and the tenant's economic status is nil" do
        let(:ecstat1) { nil }

        it "does not show the interruption screen" do
          expect(record).not_to be_person_1_not_retired_over_soft_max_age
        end
      end

      context "and the tenant is retired" do
        let(:ecstat1) { 5 }

        it "does not show the interruption screen" do
          expect(record).not_to be_person_1_not_retired_over_soft_max_age
        end
      end

      context "and the tenant is not retired" do
        let(:ecstat1) { 3 }

        it "does show the interruption screen" do
          expect(record).to be_person_1_not_retired_over_soft_max_age
        end
      end

      context "and the tenant prefers not to say" do
        let(:ecstat1) { 10 }

        it "does not show the interruption screen" do
          expect(record).not_to be_person_1_not_retired_over_soft_max_age
        end
      end
    end
  end

  describe "pregnancy soft validations" do
    context "when 2025" do
      let(:start_year) { 2025 }

      context "when all tenants are male" do
        it "shows the interruption screen" do
          record.age1 = 43
          record.sex1 = "M"
          record.preg_occ = 1
          record.hhmemb = 1
          record.age1_known = 0
          expect(record.all_male_tenants_in_a_pregnant_household?).to be true
        end
      end

      context "when there all tenants are male and age of tenants is unknown" do
        it "shows the interruption screen" do
          record.sex1 = "M"
          record.preg_occ = 1
          record.hhmemb = 1
          record.age1_known = 1
          expect(record.all_male_tenants_in_a_pregnant_household?).to be true
        end
      end

      context "when all tenants are male and more than 8 household members" do
        it "does not show the interruption screen" do
          (1..8).each do |n|
            record.send("sex#{n}=", "M")
            record.send("age#{n}=", 30)
            record.send("age#{n}_known=", 0)
            record.send("details_known_#{n}=", 0) unless n == 1
          end
          record.preg_occ = 1
          record.hhmemb = 9
          expect(record.all_male_tenants_in_a_pregnant_household?).to be false
        end
      end

      context "when female tenants are under 16" do
        it "shows the interruption screen" do
          record.age2 = 15
          record.sex2 = "F"
          record.preg_occ = 1
          record.hhmemb = 2
          record.details_known_2 = 0
          record.age2_known = 0
          record.age1 = 18
          record.sex1 = "M"
          record.age1_known = 0
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be true
        end
      end

      context "when female tenants are 16 and over" do
        it "does not show the interruption screen" do
          record.age1 = 16
          record.sex1 = "F"
          record.preg_occ = 1
          record.hhmemb = 1
          record.age1_known = 0
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be false
        end
      end

      context "when female tenants are over 50" do
        it "shows the interruption screen" do
          record.age1 = 51
          record.sex1 = "F"
          record.preg_occ = 1
          record.hhmemb = 1
          record.age1_known = 0
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be true
        end
      end

      context "when female tenants are 50 or under" do
        it "shows the interruption screen" do
          record.age1 = 50
          record.sex1 = "F"
          record.preg_occ = 1
          record.hhmemb = 1
          record.age1_known = 0
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be false
        end
      end

      context "when non-binary tenants are under 16" do
        it "does not show the interruption screen" do
          record.age2 = 15
          record.sex2 = "X"
          record.preg_occ = 1
          record.hhmemb = 2
          record.details_known_2 = 0
          record.age2_known = 0
          record.age1 = 18
          record.sex1 = "M"
          record.age1_known = 0
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be false
        end
      end

      context "when non-binary tenants are over 50" do
        it "does not show the interruption screen" do
          record.age1 = 51
          record.sex1 = "X"
          record.preg_occ = 1
          record.hhmemb = 1
          record.age1_known = 0
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be false
        end
      end

      context "when female tenants are outside of soft validation ranges" do
        it "does not show the interruption screen" do
          record.age1 = 44
          record.sex1 = "F"
          record.preg_occ = 1
          record.hhmemb = 1
          expect(record.all_male_tenants_in_a_pregnant_household?).to be false
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be false
        end
      end

      context "when the information about the tenants is not given" do
        it "does not show the interruption screen" do
          record.preg_occ = 1
          record.hhmemb = 2
          expect(record.all_male_tenants_in_a_pregnant_household?).to be false
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be false
        end
      end

      context "when number of household members is over 8" do
        it "does not show the interruption screen" do
          (1..8).each do |n|
            record.send("sex#{n}=", "F")
            record.send("age#{n}=", 50)
            record.send("age#{n}_known=", 0)
            record.send("details_known_#{n}=", 0) unless n == 1
          end
          record.preg_occ = 1
          record.hhmemb = 9
          expect(record.non_males_in_pregnant_household_not_in_pregnancy_range?).to be false
        end
      end
    end

    context "when 2026" do
      let(:start_year) { 2026 }

      before do
        record.age1 = 43
        record.age1_known = 0
        record.preg_occ = 1
        record.hhmemb = 1
      end

      context "when all tenants are male" do
        before do
          record.sexrab1 = "M"
          record.gender_same_as_sex1 = 1
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when there all tenants are male and age of tenants is unknown" do
        before do
          record.sexrab1 = "M"
          record.gender_same_as_sex1 = 1
          record.age1_known = 1
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when all tenants are male and more than 8 household members" do
        before do
          (1..8).each do |n|
            record.send("sexrab#{n}=", "M")
            record.send("gender_same_as_sex#{n}=", 1)
            record.send("age#{n}=", 30)
            record.send("age#{n}_known=", 0)
            record.send("details_known_#{n}=", 0) unless n == 1
          end
          record.preg_occ = 1
          record.hhmemb = 9
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when female tenants are 13 or over" do
        before do
          record.age1 = 13
          record.sexrab1 = "F"
          record.gender_same_as_sex1 = 1
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when female tenants are under 13" do
        before do
          record.age1 = 12
          record.sexrab1 = "F"
          record.gender_same_as_sex1 = 1
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when female tenants are 55 or under" do
        before do
          record.age1 = 55
          record.sexrab1 = "F"
          record.gender_same_as_sex1 = 1
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when female tenants are over 55" do
        before do
          record.age1 = 56
          record.sexrab1 = "F"
          record.gender_same_as_sex1 = 1
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when non binary tenants are 13 or over" do
        before do
          record.age1 = 13
          record.sexrab1 = "M"
          record.gender_same_as_sex1 = 2
          record.gender_description1 = "Non-binary"
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when non binary tenants are under 13" do
        before do
          record.age1 = 12
          record.sexrab1 = "M"
          record.gender_same_as_sex1 = 2
          record.gender_description1 = "Non-binary"
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when non binary tenants are 55 or under" do
        before do
          record.age1 = 55
          record.sexrab1 = "M"
          record.gender_same_as_sex1 = 2
          record.gender_description1 = "Non-binary"
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when non binary tenants are over 55" do
        before do
          record.age1 = 56
          record.sexrab1 = "M"
          record.gender_same_as_sex1 = 2
          record.gender_description1 = "Non-binary"
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when female tenants are outside of soft validation ranges" do
        before do
          record.age1 = 30
          record.sexrab1 = "F"
          record.gender_same_as_sex1 = 1
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when the information about the tenants is not given" do
        before do
          record.age1 = nil
          record.age1_known = nil
          record.sexrab1 = nil
          record.gender_same_as_sex1 = nil
          record.preg_occ = 1
          record.hhmemb = 1
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when number of household members is over 8" do
        before do
          (1..8).each do |n|
            record.send("sexrab#{n}=", "F")
            record.send("gender_same_as_sex#{n}=", 1)
            record.send("age#{n}=", 30)
            record.send("age#{n}_known=", 0)
            record.send("details_known_#{n}=", 0) unless n == 1
          end
          record.preg_occ = 1
          record.hhmemb = 9
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when a male household member is under 18 and has not answered gender same as sex" do
        before do
          record.sexrab1 = "M"
          record.gender_same_as_sex1 = 1
          record.hhmemb = 2
          record.details_known_2 = 0
          record.age2 = 10
          record.age2_known = 0
          record.sexrab2 = "M"
          record.gender_same_as_sex2 = nil
        end

        it "does not show the interruption screen, as gender same as sex is asked for all household members in 2026" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end
    end

    context "when 2027" do
      let(:start_year) { 2027 }

      before do
        record.age1 = 43
        record.age1_known = 0
        record.sexrab1 = "M"
        record.gender_same_as_sex1 = 1
        record.preg_occ = 1
        record.hhmemb = 2
        record.details_known_2 = 0
        record.age2_known = 0
        record.gender_same_as_sex2 = nil
      end

      context "when all tenants are male and a household member under 18 is not asked gender same as sex" do
        before do
          record.age2 = 10
          record.sexrab2 = "M"
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when all tenants are male and a household member aged 17 is not asked gender same as sex" do
        before do
          record.age2 = 17
          record.sexrab2 = "M"
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when all tenants are male and a household member whose age is not known is not asked gender same as sex" do
        before do
          record.age2_known = 1
          record.age2 = nil
          record.sexrab2 = "M"
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when a female household member under 18 who is not asked gender same as sex is 13 or over" do
        before do
          record.age2 = 15
          record.sexrab2 = "F"
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when a female household member under 18 who is not asked gender same as sex is under 13" do
        before do
          record.age2 = 10
          record.sexrab2 = "F"
        end

        it "shows the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be true
        end
      end

      context "when a household member aged 18 has not answered gender same as sex" do
        before do
          record.age2 = 18
          record.sexrab2 = "M"
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end

      context "when the lead tenant is under 18 and has not answered gender same as sex" do
        before do
          record.age1 = 17
          record.gender_same_as_sex1 = nil
          record.age2 = 10
          record.sexrab2 = "M"
        end

        it "does not show the interruption screen" do
          expect(record.no_household_member_likely_to_be_pregnant?).to be false
        end
      end
    end
  end

  describe "major repairs date soft validations" do
    context "when the major repairs date is within 10 years of the tenancy start date" do
      it "shows the interruption screen" do
        record.startdate = current_collection_start_date
        record.mrcdate = current_collection_start_date - 9.years
        expect(record.major_repairs_date_in_soft_range?).to be true
      end
    end

    context "when the major repairs date is less than 2 years before the tenancy start date" do
      it "does not show the interruption screen" do
        record.startdate = current_collection_start_date
        record.mrcdate = current_collection_start_date - 1.year
        expect(record.major_repairs_date_in_soft_range?).to be false
      end
    end

    context "with 2025 logs" do
      context "when the void date is within 20 years of the tenancy start date" do
        it "shows the interruption screen" do
          record.startdate = Time.zone.local(2026, 2, 1)
          record.mrcdate = Time.zone.local(2007, 2, 1)
          expect(record.major_repairs_date_in_soft_range?).to be true
        end
      end

      context "when the void date is less than 2 years before the tenancy start date" do
        it "does not show the interruption screen" do
          record.startdate = Time.zone.local(2026, 2, 1)
          record.mrcdate = Time.zone.local(2025, 2, 1)
          expect(record.major_repairs_date_in_soft_range?).to be false
        end
      end
    end
  end

  describe "void date soft validations" do
    context "when the void date is within 10 years of the tenancy start date" do
      it "shows the interruption screen" do
        record.startdate = current_collection_start_date
        record.voiddate = current_collection_start_date - 9.years
        expect(record.voiddate_in_soft_range?).to be true
      end
    end

    context "when the void date is less than 2 years before the tenancy start date" do
      it "does not show the interruption screen" do
        record.startdate = current_collection_start_date
        record.voiddate = current_collection_start_date - 1.year
        expect(record.voiddate_in_soft_range?).to be false
      end
    end

    context "with 2025 logs" do
      context "when the void date is within 20 years of the tenancy start date" do
        it "shows the interruption screen" do
          record.startdate = Time.zone.local(2026, 2, 1)
          record.voiddate = Time.zone.local(2007, 2, 1)
          expect(record.voiddate_in_soft_range?).to be true
        end
      end

      context "when the void date is less than 2 years before the tenancy start date" do
        it "does not show the interruption screen" do
          record.startdate = Time.zone.local(2026, 2, 1)
          record.voiddate = Time.zone.local(2025, 2, 1)
          expect(record.voiddate_in_soft_range?).to be false
        end
      end
    end
  end

  describe "old persons shared ownership soft validations" do
    context "when it is a joint purchase and both buyers are over 64" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 1, age1: 65, age2: 66, type: 24) }

      it "returns false" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be false
      end
    end

    context "when it is a joint purchase and first buyer is over 64" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 1, age1: 65, age2: 40, type: 24) }

      it "returns false" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be false
      end
    end

    context "when it is a joint purchase and second buyer is over 64" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 1, age1: 43, age2: 64, type: 24) }

      it "returns false" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be false
      end
    end

    context "when it is a joint purchase and neither of the buyers are over 64" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 1, age1: 43, age2: 33, type: 24) }

      it "returns true" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be true
      end
    end

    context "when it is a joint purchase and first buyer is under 64 and the second buyers' age is unknown" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 1, age1: 43, age2_known: 1, type: 24) }

      it "returns true" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be true
      end
    end

    context "when it is a joint purchase and neither of the buyers ages are known" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 1, age1_known: 1, age2_known: 1, type: 24) }

      it "returns true" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be true
      end
    end

    context "when it is not a joint purchase and the buyer is over 64" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 2, age1: 70, type: 24) }

      it "returns false" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be false
      end
    end

    context "when it is not a joint purchase and the buyer is under 64" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 2, age1: 20, type: 24) }

      it "returns true" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be true
      end
    end

    context "when it is not a joint purchase and the buyers age is not known" do
      let(:record) { FactoryBot.build(:sales_log, jointpur: 2, age1_known: 1, type: 24) }

      it "returns true" do
        expect(record.buyers_age_for_old_persons_shared_ownership_invalid?).to be true
      end
    end
  end

  describe "#care_home_charge_expected_not_provided?" do
    it "returns false if is_carehome is 'No'" do
      record.period = 3
      record.is_carehome = 0
      record.chcharge = nil

      expect(record).not_to be_care_home_charge_expected_not_provided
    end

    it "returns false if is_carehome is not given" do
      record.period = 3
      record.is_carehome = nil
      record.chcharge = nil

      expect(record).not_to be_care_home_charge_expected_not_provided
    end

    it "returns false if chcharge is given" do
      record.period = 3
      record.is_carehome = 1
      record.chcharge = 40

      expect(record).not_to be_care_home_charge_expected_not_provided
    end

    it "returns true if is_carehome is 'Yes' and chcharge is not given" do
      record.period = 3
      record.is_carehome = 1
      record.chcharge = nil

      expect(record).to be_care_home_charge_expected_not_provided
    end
  end

  describe "#la_referral_for_general_needs?" do
    it "returns false if needstype is 'Supported Housing'" do
      record.needstype = 2
      record.referral = 4

      expect(record).not_to be_la_referral_for_general_needs
    end

    it "returns false if needstype is not given" do
      record.needstype = nil
      record.referral = 4

      expect(record).not_to be_la_referral_for_general_needs
    end

    it "returns false if referral is not given" do
      record.needstype = 1
      record.referral = nil

      expect(record).not_to be_la_referral_for_general_needs
    end

    it "returns true if needstype is 'General needs' and referral is 4" do
      record.needstype = 1
      record.referral = 4

      expect(record).to be_la_referral_for_general_needs
    end
  end

  describe "scharge_in_soft_max_range?" do
    context "and organisation is PRP" do
      before do
        record.owning_organisation.update(provider_type: "PRP")
      end

      it "returns false if scharge is not given" do
        record.scharge = nil
        record.needstype = 1
        record.period = 1

        expect(record).not_to be_scharge_in_soft_max_range
      end

      it "returns false if period is not given" do
        record.scharge = 201
        record.needstype = 1
        record.period = nil

        expect(record).not_to be_scharge_in_soft_max_range
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 34,
        description: "under soft max (35)",
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 100,
         description: "under soft max (35)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 69,
         description: "under soft max (35)",
       },
       {
         period: { label: "weekly", value: 1 },
         scharge: 801,
         description: "over hard max (800)",
       },
       {
         period: { label: "monthly", value: 4 },
         scharge: 3471,
         description: "over hard max (800)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 1601,
         description: "over hard max (800)",
       }].each do |test_case|
        it "returns false if scharge is #{test_case[:description]} for general needs #{test_case[:period][:label]}" do
          record.scharge = test_case[:scharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).not_to be_scharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 199,
        description: "under soft max (200)",
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 400,
         description: "under soft max (200)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 399,
         description: "under soft max (200)",
       },
       {
         period: { label: "weekly", value: 1 },
         scharge: 801,
         description: "over hard max (800)",
       },
       {
         period: { label: "monthly", value: 4 },
         scharge: 3471,
         description: "over hard max (800)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 1601,
         description: "over hard max (800)",
       }].each do |test_case|
        it "returns false if scharge is #{test_case[:description]} for supported housing #{test_case[:period][:label]}" do
          record.scharge = test_case[:scharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).not_to be_scharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 36,
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 180,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 71,
       }].each do |test_case|
        it "returns true if scharge is over soft max for general needs #{test_case[:period][:label]} (35)" do
          record.scharge = test_case[:scharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).to be_scharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 201,
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 1000,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 401,
       }].each do |test_case|
        it "returns true if scharge is over soft max for supported housing #{test_case[:period][:label]} (200)" do
          record.scharge = test_case[:scharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).to be_scharge_in_soft_max_range
        end
      end
    end

    context "and organisation is LA" do
      before do
        record.owning_organisation.update(provider_type: "LA")
      end

      it "returns false if scharge is not given" do
        record.scharge = nil
        record.needstype = 1
        record.period = 1

        expect(record).not_to be_scharge_in_soft_max_range
      end

      it "returns false if period is not given" do
        record.scharge = 201
        record.needstype = 1
        record.period = nil

        expect(record).not_to be_scharge_in_soft_max_range
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 24,
        description: "under soft max (25)",
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 88,
         description: "under soft max (25)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 49,
         description: "under soft max (25)",
       },
       {
         period: { label: "weekly", value: 1 },
         scharge: 501,
         description: "over hard max (500)",
       },
       {
         period: { label: "monthly", value: 4 },
         scharge: 2167,
         description: "over hard max (500)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 1001,
         description: "over hard max (500)",
       }].each do |test_case|
        it "returns false if scharge is #{test_case[:description]} for general needs #{test_case[:period][:label]}" do
          record.scharge = test_case[:scharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).not_to be_scharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 99,
        description: "under soft max (100)",
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 400,
         description: "under soft max (100)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 199,
         description: "under soft max (100)",
       },
       {
         period: { label: "weekly", value: 1 },
         scharge: 501,
         description: "over hard max (500)",
       },
       {
         period: { label: "monthly", value: 4 },
         scharge: 2167,
         description: "over hard max (500)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 1001,
         description: "over hard max (500)",
       }].each do |test_case|
        it "returns false if scharge is #{test_case[:description]} for supported housing #{test_case[:period][:label]}" do
          record.scharge = test_case[:scharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).not_to be_scharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 26,
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 120,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 51,
       }].each do |test_case|
        it "returns true if scharge is over soft max for general needs #{test_case[:period][:label]} (25)" do
          record.scharge = test_case[:scharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).to be_scharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        scharge: 101,
      },
       {
         period: { label: "monthly", value: 4 },
         scharge: 450,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         scharge: 201,
       }].each do |test_case|
        it "returns true if scharge is over soft max for supported housing #{test_case[:period][:label]} (100)" do
          record.scharge = test_case[:scharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).to be_scharge_in_soft_max_range
        end
      end
    end
  end

  describe "pscharge_in_soft_max_range?" do
    context "and organisation is PRP" do
      before do
        record.owning_organisation.update(provider_type: "PRP")
      end

      it "returns false if pscharge is not given" do
        record.pscharge = nil
        record.needstype = 1
        record.period = 1

        expect(record).not_to be_pscharge_in_soft_max_range
      end

      it "returns false if period is not given" do
        record.pscharge = 201
        record.needstype = 1
        record.period = nil

        expect(record).not_to be_pscharge_in_soft_max_range
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 34,
        description: "under soft max (35)",
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 100,
         description: "under soft max (35)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 69,
         description: "under soft max (35)",
       },
       {
         period: { label: "weekly", value: 1 },
         pscharge: 701,
         description: "over hard max (700)",
       },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 3034,
         description: "over hard max (700)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 1401,
         description: "over hard max (700)",
       }].each do |test_case|
        it "returns false if pscharge is #{test_case[:description]} for general needs #{test_case[:period][:label]}" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).not_to be_pscharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 99,
        description: "under soft max (100)",
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 400,
         description: "under soft max (100)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 199,
         description: "under soft max (100)",
       },
       {
         period: { label: "weekly", value: 1 },
         pscharge: 701,
         description: "over hard max (700)",
       },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 3034,
         description: "over hard max (700)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 1401,
         description: "over hard max (700)",
       }].each do |test_case|
        it "returns false if pscharge is #{test_case[:description]} for supported housing #{test_case[:period][:label]}" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).not_to be_pscharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 36,
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 180,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 71,
       }].each do |test_case|
        it "returns true if pscharge is over soft max for general needs #{test_case[:period][:label]} (35)" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).to be_pscharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 101,
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 450,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 201,
       }].each do |test_case|
        it "returns true if pscharge is over soft max for supported housing #{test_case[:period][:label]} (100)" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).to be_pscharge_in_soft_max_range
        end
      end
    end

    context "and organisation is LA" do
      before do
        record.owning_organisation.update(provider_type: "LA")
      end

      it "returns false if pscharge is not given" do
        record.pscharge = nil
        record.needstype = 1
        record.period = 1

        expect(record).not_to be_pscharge_in_soft_max_range
      end

      it "returns false if period is not given" do
        record.pscharge = 201
        record.needstype = 1
        record.period = nil

        expect(record).not_to be_pscharge_in_soft_max_range
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 24,
        description: "under soft max (25)",
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 88,
         description: "under soft max (25)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 49,
         description: "under soft max (25)",
       },
       {
         period: { label: "weekly", value: 1 },
         pscharge: 201,
         description: "over hard max (200)",
       },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 867,
         description: "over hard max (200)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 401,
         description: "over hard max (200)",
       }].each do |test_case|
        it "returns false if pscharge is #{test_case[:description]} for general needs #{test_case[:period][:label]}" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).not_to be_pscharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 74,
        description: "under soft max (75)",
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 250,
         description: "under soft max (75)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 149,
         description: "under soft max (75)",
       },
       {
         period: { label: "weekly", value: 1 },
         pscharge: 201,
         description: "over hard max (200)",
       },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 867,
         description: "over hard max (200)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 401,
         description: "over hard max (200)",
       }].each do |test_case|
        it "returns false if pscharge is #{test_case[:description]} for supported housing #{test_case[:period][:label]}" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).not_to be_pscharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 26,
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 120,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 51,
       }].each do |test_case|
        it "returns true if pscharge is over soft max for general needs #{test_case[:period][:label]} (25)" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).to be_pscharge_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        pscharge: 76,
      },
       {
         period: { label: "monthly", value: 4 },
         pscharge: 350,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         pscharge: 151,
       }].each do |test_case|
        it "returns true if pscharge is over soft max for supported housing #{test_case[:period][:label]} (75)" do
          record.pscharge = test_case[:pscharge]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).to be_pscharge_in_soft_max_range
        end
      end
    end
  end

  describe "supcharg_in_soft_max_range?" do
    context "and organisation is PRP" do
      before do
        record.owning_organisation.update(provider_type: "PRP")
      end

      it "returns false if supcharg is not given" do
        record.supcharg = nil
        record.needstype = 1
        record.period = 1

        expect(record).not_to be_supcharg_in_soft_max_range
      end

      it "returns false if period is not given" do
        record.supcharg = 201
        record.needstype = 1
        record.period = nil

        expect(record).not_to be_supcharg_in_soft_max_range
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 34,
        description: "under soft max (35)",
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 100,
         description: "under soft max (35)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 69,
         description: "under soft max (35)",
       },
       {
         period: { label: "weekly", value: 1 },
         supcharg: 801,
         description: "over hard max (800)",
       },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 3467,
         description: "over hard max (800)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 1601,
         description: "over hard max (800)",
       }].each do |test_case|
        it "returns false if supcharg is #{test_case[:description]} for general needs #{test_case[:period][:label]}" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).not_to be_supcharg_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 84,
        description: "under soft max (85)",
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 320,
         description: "under soft max (85)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 169,
         description: "under soft max (85)",
       },
       {
         period: { label: "weekly", value: 1 },
         supcharg: 801,
         description: "over hard max (800)",
       },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 3467,
         description: "over hard max (800)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 1601,
         description: "over hard max (800)",
       }].each do |test_case|
        it "returns false if supcharg is #{test_case[:description]} for supported housing #{test_case[:period][:label]}" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).not_to be_supcharg_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 36,
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 180,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 71,
       }].each do |test_case|
        it "returns true if supcharg is over soft max for general needs #{test_case[:period][:label]} (35)" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).to be_supcharg_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 86,
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 400,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 171,
       }].each do |test_case|
        it "returns true if supcharg is over soft max for supported housing #{test_case[:period][:label]} (85)" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).to be_supcharg_in_soft_max_range
        end
      end
    end

    context "and organisation is LA" do
      before do
        record.owning_organisation.update(provider_type: "LA")
      end

      it "returns false if supcharg is not given" do
        record.supcharg = nil
        record.needstype = 1
        record.period = 1

        expect(record).not_to be_supcharg_in_soft_max_range
      end

      it "returns false if period is not given" do
        record.supcharg = 201
        record.needstype = 1
        record.period = nil

        expect(record).not_to be_supcharg_in_soft_max_range
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 24,
        description: "under soft max (25)",
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 88,
         description: "under soft max (25)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 49,
         description: "under soft max (25)",
       },
       {
         period: { label: "weekly", value: 1 },
         supcharg: 201,
         description: "over hard max (200)",
       },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 867,
         description: "over hard max (200)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 401,
         description: "over hard max (200)",
       }].each do |test_case|
        it "returns false if supcharg is #{test_case[:description]} for general needs #{test_case[:period][:label]}" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).not_to be_supcharg_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 74,
        description: "under soft max (75)",
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 250,
         description: "under soft max (75)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 149,
         description: "under soft max (75)",
       },
       {
         period: { label: "weekly", value: 1 },
         supcharg: 201,
         description: "over hard max (200)",
       },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 867,
         description: "over hard max (200)",
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 401,
         description: "over hard max (200)",
       }].each do |test_case|
        it "returns false if supcharg is #{test_case[:description]} for supported housing #{test_case[:period][:label]}" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).not_to be_supcharg_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 26,
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 120,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 51,
       }].each do |test_case|
        it "returns true if supcharg is over soft max for general needs #{test_case[:period][:label]} (25)" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 1
          record.period = test_case[:period][:value]

          expect(record).to be_supcharg_in_soft_max_range
        end
      end

      [{
        period: { label: "weekly", value: 1 },
        supcharg: 76,
      },
       {
         period: { label: "monthly", value: 4 },
         supcharg: 350,
       },
       {
         period: { label: "every 2 weeks", value: 2 },
         supcharg: 151,
       }].each do |test_case|
        it "returns true if supcharg is over soft max for supported housing #{test_case[:period][:label]} (75)" do
          record.supcharg = test_case[:supcharg]
          record.needstype = 2
          record.period = test_case[:period][:value]

          expect(record).to be_supcharg_in_soft_max_range
        end
      end
    end
  end

  describe "reasonother_might_be_existing_category?" do
    it "returns true if reasonother is exactly in the 'likely existing category' list" do
      record.reasonother = "Domestic Abuse"

      expect(record).to be_reasonother_might_be_existing_category
    end

    it "returns true if any word of reasonother is exactly in the 'likely existing category' list" do
      record.reasonother = "Was decanted from somewhere"

      expect(record).to be_reasonother_might_be_existing_category
    end

    it "is not case sensitive when matching" do
      record.reasonother = "domestic abuse"

      expect(record).to be_reasonother_might_be_existing_category
    end

    it "returns false if no part of reasonother is in the 'likely existing category' list" do
      record.reasonother = "other"

      expect(record).not_to be_reasonother_might_be_existing_category
    end

    it "returns false if match to the 'likely existing category' list is only part of a word" do
      record.reasonother = "wasdecanted"

      expect(record).not_to be_reasonother_might_be_existing_category
    end

    it "ignores neighbouring non-alphabet for matching" do
      record.reasonother = "1Domestic abuse."

      expect(record).to be_reasonother_might_be_existing_category
    end
  end

  describe "tenancyother_might_be_introductory_or_starter_period?" do
    it "returns true if tenancyother is exactly in the 'likely introductory/starter period' list" do
      record.tenancyother = "introductory"

      expect(record).to be_tenancyother_might_be_introductory_or_starter_period
    end

    it "returns true if any word of tenancyother is exactly in the 'likely introductory/starter period' list" do
      record.tenancyother = "a starter tenancy"

      expect(record).to be_tenancyother_might_be_introductory_or_starter_period
    end

    it "is not case sensitive when matching" do
      record.tenancyother = "Intro"

      expect(record).to be_tenancyother_might_be_introductory_or_starter_period
    end

    it "returns false if no part of tenancyother is in the 'likely introductory/starter period' list" do
      record.tenancyother = "other"

      expect(record).not_to be_tenancyother_might_be_introductory_or_starter_period
    end

    it "returns false if match to the 'likely introductory/starter period' list is only part of a word" do
      record.tenancyother = "wasintroductory"

      expect(record).not_to be_tenancyother_might_be_introductory_or_starter_period
    end

    it "ignores neighbouring non-alphabet for matching" do
      record.tenancyother = "1starter."

      expect(record).to be_tenancyother_might_be_introductory_or_starter_period
    end
  end

  describe "at_least_one_working_situation_is_sickness_and_household_sickness_is_no" do
    it "returns true if one person has working situation as illness and household sickness is no" do
      record.illness = 2
      record.hhmemb = 2
      record.ecstat1 = 8
      record.ecstat2 = 1

      expect(record.at_least_one_working_situation_is_sickness_and_household_sickness_is_no?).to be true
    end

    it "returns true if all people has working situation as illness and household sickness is no" do
      record.illness = 2
      record.hhmemb = 2
      record.ecstat1 = 8
      record.ecstat2 = 8

      expect(record.at_least_one_working_situation_is_sickness_and_household_sickness_is_no?).to be true
    end

    it "returns false if household sickness is yes" do
      record.illness = 1
      record.hhmemb = 2
      record.ecstat1 = 8
      record.ecstat2 = 1

      expect(record.at_least_one_working_situation_is_sickness_and_household_sickness_is_no?).to be false
    end

    it "returns false if no working situation is illness" do
      record.illness = 2
      record.hhmemb = 2
      record.ecstat1 = 1
      record.ecstat2 = 1

      expect(record.at_least_one_working_situation_is_sickness_and_household_sickness_is_no?).to be false
    end
  end

  describe "postcode_does_not_match_location_postcode?" do
    let(:location) { build(:location, postcode: "AA1 1AA") }

    it "returns true if the property postcode does not match the location postcode" do
      record.location = location
      record.postcode_full = "BB2 2BB"

      expect(record.postcode_does_not_match_location_postcode?).to be true
    end

    it "returns false if the property postcode matches the location postcode" do
      record.location = location
      record.postcode_full = "AA1 1AA"

      expect(record.postcode_does_not_match_location_postcode?).to be false
    end

    it "returns false if no property postcode has been given" do
      record.location = location
      record.postcode_full = nil

      expect(record.postcode_does_not_match_location_postcode?).to be false
    end

    it "returns false if there is no location" do
      record.location = nil
      record.postcode_full = "BB2 2BB"

      expect(record.postcode_does_not_match_location_postcode?).to be false
    end

    context "with a 2025 log" do
      let(:start_year) { 2025 }

      it "returns false even if the property postcode does not match the location postcode" do
        record.location = location
        record.postcode_full = "BB2 2BB"

        expect(record.postcode_does_not_match_location_postcode?).to be false
      end
    end
  end

  describe "london_rent_in_non_london_property?" do
    let(:start_year) { 2027 }
    let(:london_la) { "E09000001" }
    let(:non_london_la) { "E07000223" }

    before do
      record.rent_type = 0
      record.unitletas = 1
      record.la = non_london_la
    end

    [2, 4].each do |rent_type|
      it "returns true if rent type is #{rent_type} and the property is not in London" do
        record.rent_type = rent_type

        expect(record.london_rent_in_non_london_property?).to be true
      end

      it "returns false if rent type is #{rent_type} and the property is in London" do
        record.rent_type = rent_type
        record.la = london_la

        expect(record.london_rent_in_non_london_property?).to be false
      end
    end

    [5, 7].each do |unitletas|
      it "returns true if previous let type is #{unitletas} and the property is not in London" do
        record.unitletas = unitletas

        expect(record.london_rent_in_non_london_property?).to be true
      end

      it "returns false if previous let type is #{unitletas} and the property is in London" do
        record.unitletas = unitletas
        record.la = london_la

        expect(record.london_rent_in_non_london_property?).to be false
      end
    end

    it "returns false if neither rent type nor previous let type is a London rent" do
      expect(record.london_rent_in_non_london_property?).to be false
    end

    it "returns false if the local authority is not known" do
      record.rent_type = 2
      record.la = nil

      expect(record.london_rent_in_non_london_property?).to be false
    end

    context "with a 2026 log" do
      let(:start_year) { 2026 }

      it "returns false even if a London rent is selected for a non-London property" do
        record.rent_type = 2

        expect(record.london_rent_in_non_london_property?).to be false
      end
    end
  end
end
