require "rails_helper"

RSpec.shared_examples "shared examples for derived fields" do |log_type|
  describe "sets ethnic based on the value of ethnic_refused" do
    it "is set to 17 when ethnic_group is 17" do
      log = FactoryBot.build(log_type, ethnic_group: 17, ethnic: nil)

      expect { log.set_derived_fields! }.to change(log, :ethnic).from(nil).to(17)
    end

    it "is is not modified otherwise" do
      log = FactoryBot.build(log_type, ethnic_group: nil, ethnic: nil)

      expect { log.set_derived_fields! }.not_to change(log, :ethnic)
    end
  end

  context "when uprn is not confirmed" do
    it "derives other uprn fields correctly" do
      log = FactoryBot.build(log_type, uprn_known: 1, uprn: 1, uprn_confirmed: 0)

      expect { log.set_derived_fields! }.to change(log, :uprn_known).from(1).to(0)
                                        .and change(log, :uprn).from("1").to(nil)
                                        .and change(log, :uprn_confirmed).from(0).to(nil)
    end
  end

  describe "clearing gender_description" do
    let(:date_attribute) { log_type == :lettings_log ? :startdate : :saledate }
    let(:log) { FactoryBot.build(log_type, date_attribute => Time.zone.local(2026, 5, 1)) }

    it "clears an empty gender_description when gender_same_as_sex is blank" do
      log.assign_attributes(gender_same_as_sex1: nil, gender_description1: "")

      expect { log.set_derived_fields! }.to change(log, :gender_description1).from("").to(nil)
    end

    it "clears gender_description when gender is the same as sex" do
      log.assign_attributes(gender_same_as_sex1: 1, gender_description1: "Non-binary")

      expect { log.set_derived_fields! }.to change(log, :gender_description1).to(nil)
    end

    it "keeps gender_description when gender is not the same as sex" do
      log.assign_attributes(gender_same_as_sex1: 2, gender_description1: "Non-binary")

      expect { log.set_derived_fields! }.not_to change(log, :gender_description1)
    end
  end
end
