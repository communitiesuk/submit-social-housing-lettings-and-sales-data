require "rails_helper"

RSpec.describe BulkUpload::Lettings::Year2027::RowParser do
  subject(:parser) { described_class.new(attributes) }

  let(:now) { Time.zone.local(2027, 4, 5) }

  let(:attributes) { { bulk_upload: } }
  let(:bulk_upload) { create(:bulk_upload, :lettings, user:, needstype: nil, year: 2027) }
  let(:user) { create(:user, organisation: owning_org) }

  let(:owning_org) { create(:organisation, :with_old_visible_id) }
  let(:managing_org) { create(:organisation, :with_old_visible_id, rent_periods: [4, 1]) }
  # Pinned non-confidential so the address/UPRN validations run as these tests expect;
  # the confidential scheme behaviour is covered by its own describe below (sensitive: 1).
  let(:scheme) { create(:scheme, :with_old_visible_id, owning_organisation: owning_org, sensitive: 0) }
  let(:postcode_first_part) { "AA1".freeze }
  let(:postcode_second_part) { "1AA".freeze }
  let(:postcode) { "#{postcode_first_part} #{postcode_second_part}" }
  let(:location) { create(:location, :with_old_visible_id, scheme:, postcode:) }
  let(:confidential_suffix) { I18n.t("validations.lettings.2027.bulk_upload.address.confidential_scheme_suffix") }

  let(:setup_section_params) do
    {
      bulk_upload:,
      field_1: owning_org.old_visible_id,
      field_2: managing_org.old_visible_id,
      field_4: "1",
      field_7: "2",
      field_8: now.day.to_s,
      field_9: now.month.to_s,
      field_10: now.strftime("%g"),
      field_11: "1",
      field_15: "1",
    }
  end

  before do
    allow(FormHandler.instance).to receive(:lettings_in_crossover_period?).and_return(true)
    create(:organisation_relationship, parent_organisation: owning_org, child_organisation: managing_org)

    LaRentRange.create!(
      ranges_rent_id: "1",
      la: "E09000008",
      beds: 1,
      lettype: 7,
      soft_min: 12.41,
      soft_max: 118.85,
      hard_min: 9.87,
      hard_max: 200.99,
      start_year: 2027,
    )
  end

  around do |example|
    Timecop.freeze(Date.new(2027, 10, 1)) do
      FormHandler.instance.use_real_forms!
      example.run
    end
    Timecop.return
  end

  describe "#blank_row?" do
    context "when a new object" do
      it "returns true" do
        expect(parser).to be_blank_row
      end
    end

    context "when the only populated fields are whitespace" do
      before do
        parser.field_18 = " "
      end

      it "returns true" do
        expect(parser).to be_blank_row
      end
    end

    context "when any field is populated with something other than whitespace" do
      before do
        parser.field_1 = "1"
      end

      it "returns false" do
        expect(parser).not_to be_blank_row
      end
    end
  end

  describe "validations" do
    before do
      stub_request(:get, /api\.postcodes\.io/)
      .to_return(status: 200, body: "{\"status\":200,\"result\":{\"admin_district\":\"Manchester\", \"codes\":{\"admin_district\": \"E08000003\"}}}", headers: {})

      stub_request(:get, /api\.os\.uk\/search\/places\/v1\/find/)
        .to_return(status: 200, body: { results: [{ DPA: { MATCH: 0.9, BUILDING_NAME: "result address line 1", POST_TOWN: "result town or city", POSTCODE: postcode, UPRN: "12345" } }] }.to_json, headers: {})

      stub_request(:get, /api\.os\.uk\/search\/places\/v1\/uprn/)
        .to_return(status: 200, body: '{"status":200,"results":[{"DPA":{
          "PO_BOX_NUMBER": "fake",
      "ORGANISATION_NAME": "org",
      "DEPARTMENT_NAME": "name",
      "SUB_BUILDING_NAME": "building",
      "BUILDING_NAME": "name",
      "BUILDING_NUMBER": "number",
      "DEPENDENT_THOROUGHFARE_NAME": "data",
      "THOROUGHFARE_NAME": "thing",
      "POST_TOWN": "London",
      "POSTCODE": "' + postcode + '"

         }}]}', headers: {})
    end

    describe "#valid?" do
      context "when the row is blank" do
        let(:attributes) { { bulk_upload: } }

        it "returns true" do
          expect(parser).to be_valid
        end
      end

      context "when calling the method multiple times" do
        let(:attributes) { { bulk_upload:, field_147: 2 } }

        it "does not add keep adding errors to the pile" do
          parser.valid?
          expect { parser.valid? }.not_to change(parser.errors, :count)
        end
      end

      describe "valid/invalid attributes" do
        let(:valid_attributes) do
          {
            bulk_upload:,
            field_13: "123",
            field_8: now.day.to_s,
            field_9: now.month.to_s,
            field_10: now.strftime("%g"),
            field_23: "EC1N",
            field_24: "2TD",
            field_1: owning_org.old_visible_id,
            field_2: managing_org.old_visible_id,
            field_11: "1",
            field_7: "2",
            field_26: "2",
            field_27: "1",
            field_28: "1",
            field_36: "2",
            field_37: "1",
            field_38: "2",
            field_15: "1",

            field_41: "42",
            field_48: "41",
            field_54: "17",
            field_60: "18",
            field_66: "16",
            field_72: "14",
            field_78: "12",
            field_84: "20",

            field_42: "F",
            field_50: "M",
            field_56: "F",
            field_62: "M",
            field_68: "F",
            field_74: "M",
            field_80: "F",
            field_86: "M",

            field_45: "17",
            field_46: "826",

            field_49: "1",
            field_55: "2",
            field_61: "2",
            field_67: "3",
            field_73: "2",
            field_79: "2",
            field_85: "2",

            field_47: "1",
            field_53: "2",
            field_59: "7",
            field_65: "7",
            field_71: "8",
            field_77: "9",
            field_83: "0",
            field_89: "10",

            field_90: "1",
            field_91: "4",
            field_92: "1",

            field_93: "1",

            field_94: "1",
            field_95: "0",
            field_96: "0",
            field_97: "1",
            field_98: "0",

            field_100: "3",

            field_111: "11",
            field_112: "2",
            field_113: "31",
            field_115: "3",
            field_116: "11",

            field_117: "1",
            field_118: "EC1N",
            field_119: "2TD",

            field_121: "1",
            field_122: "1",
            field_123: "",
            field_124: "1",
            field_125: "",
            field_126: "",

            field_127: "1",
            field_128: "2",
            field_129: "2",
            field_130: "2",

            field_131: "1",

            field_135: "1",
            field_136: "2",
            field_137: "2300",
            field_138: "1",
            field_139: "4",

            field_141: "4",
            field_142: "1234.56",
            field_143: "43.32",
            field_144: "13.14",
            field_145: "101.11",
            field_146: "1",
            field_147: "34.56",

            field_16: "15",
            field_29: now.day.to_s,
            field_30: now.month.to_s,
            field_31: now.strftime("%g"),

            field_4: "1",

            field_18: "12",

            field_43: "1",
            field_44: "",
            field_51: "2",
            field_52: "identity",
            field_57: "3",
            field_58: "",
            field_63: "1",
            field_64: "",
            field_69: "2",
            field_70: "identity",
            field_75: "3",
            field_76: "",
            field_81: "1",
            field_82: "",
            field_87: "2",
            field_88: "identity",
          }
        end

        context "when valid row" do
          before do
            allow(FeatureToggle).to receive(:bulk_upload_duplicate_log_check_enabled?).and_return(true)
          end

          let(:attributes) { valid_attributes }

          it "returns true" do
            expect(parser).to be_valid
          end

          it "instantiates a log with everything completed", :aggregate_failures do
            parser.valid?

            questions = parser.send(:questions).reject do |q|
              parser.send(:log).optional_fields.include?(q.id) || q.completed?(parser.send(:log))
            end

            expect(questions.map(&:id).size).to eq(0)
            expect(questions.map(&:id)).to eql([])
          end

          context "when a general needs log already exists in the db" do
            before do
              parser.log.save!
              parser.instance_variable_set(:@valid, nil)
            end

            it "is not a valid row" do
              expect(parser).not_to be_valid
            end

            it "adds an error to all (and only) the fields used to determine duplicates" do
              parser.valid?

              error_message = I18n.t("validations.lettings.2027.bulk_upload.duplicate")

              [
                :field_1, # owning_organisation
                :field_8, # startdate
                :field_9, # startdate
                :field_10, # startdate
                :field_13, # tenancycode
                :field_23, # postcode_full
                :field_24, # postcode_full
                :field_25, # LA
                :field_41, # age1
                :field_42, # sexrab1
                :field_47, # ecstat1
                :field_142, # brent
                :field_143, # scharge
                :field_144, # pscharge
                :field_145, # supcharg
              ].each do |field|
                expect(parser.errors[field]).to include(error_message), "field: #{field}"
              end

              expect(parser.errors[:field_6]).not_to include(error_message)
              expect(parser.errors[:field_43]).not_to include(error_message)
            end
          end

          context "when a general needs log already exists in the db but has a different tcharge" do
            let(:attributes) { valid_attributes.merge({ field_13: "tenant_code" }) }

            before do
              parser.log.save!
              saved_log = LettingsLog.find_by(tenancycode: "tenant_code")
              saved_log.update!(brent: saved_log.brent + 5)
              parser.instance_variable_set(:@valid, nil)
            end

            it "is a valid row (and not a duplicate)" do
              expect(parser).to be_valid
            end
          end

          context "when a supported housing log already exists in the db" do
            let(:attributes) { valid_attributes.merge({ field_4: "2", field_5: "S#{scheme.id}", field_6: location.old_visible_id }) }

            before do
              parser.log.save!
              parser.instance_variable_set(:@valid, nil)
            end

            it "is not a valid row" do
              expect(parser).not_to be_valid
            end

            it "adds an error to all the fields used to determine duplicates" do
              parser.valid?

              error_message = I18n.t("validations.lettings.2027.bulk_upload.duplicate")

              [
                :field_1, # owning_organisation
                :field_8, # startdate
                :field_9, # startdate
                :field_10, # startdate
                :field_13, # tenancycode
                :field_18, # uprn
                :field_19, # address_line_1
                :field_23, # postcode_full
                :field_24, # postcode_full
                :field_25, # la
                :field_41, # age1
                :field_42, # sexrab1
                :field_47, # ecstat1
                :field_142, # brent
                :field_143, # scharge
                :field_144, # pscharge
                :field_145, # supcharg
              ].each do |field|
                expect(parser.errors[field]).to include(error_message), "field: #{field}"
              end

              expect(parser.errors[:field_6]).not_to include(error_message)
            end
          end

          context "when the rent range validation is triggered but the log has no scheme or location id" do
            let(:attributes) do
              setup_section_params.merge({ field_5: nil,
                                           field_6: nil,
                                           field_142: 300,
                                           field_141: 1,
                                           field_28: 1,
                                           field_4: 1,
                                           field_11: "2",
                                           field_25: "E09000008" })
            end

            it "is not a valid row" do
              expect(parser).not_to be_valid
            end
          end

          context "when a hidden log already exists in db" do
            before do
              parser.log.status = "pending"
              parser.log.save!
            end

            it "is a valid row" do
              expect(parser).to be_valid
            end

            it "does not add duplicate errors" do
              parser.valid?

              [
                :field_1, # owning_organisation
                :field_8, # startdate
                :field_9, # startdate
                :field_10, # startdate
                :field_6, # location
                :field_23, # postcode_full
                :field_24, # postcode_full
                :field_25, # LA
                :field_41, # age1
                :field_42, # sexrab1
                :field_47, # ecstat1
              ].each do |field|
                expect(parser.errors[field]).to be_blank
              end
            end
          end

          context "and case insensitive fields are set to lowercase" do
            let(:case_insensitive_fields) { %w[field_42 field_50 field_56 field_62 field_68 field_74 field_80 field_86] }
            let(:case_insensitive_integer_fields_with_r_option) { %w[field_41 field_48 field_54 field_60 field_66 field_72 field_78 field_84] }
            let(:attributes) do
              valid_attributes
                .merge(case_insensitive_fields.each_with_object({}) { |field, h| h[field.to_sym] = valid_attributes[field.to_sym]&.downcase })
                .merge(case_insensitive_integer_fields_with_r_option.each_with_object({}) { |field, h| h[field.to_sym] = "r" })
            end

            it "is still valid" do
              expect(parser).to be_valid
            end
          end
        end

        context "when gender identity is given for a household member who is not the lead tenant" do
          before do
            parser.valid?
          end

          context "and the person is under 18" do
            let(:attributes) { valid_attributes.merge(field_48: "17", field_51: "2", field_52: "identity") }

            it "is valid" do
              expect(parser).to be_valid
            end

            it "does not add errors to the gender fields" do
              expect(parser.errors[:field_51]).to be_empty
              expect(parser.errors[:field_52]).to be_empty
            end

            it "does not save the gender answers" do
              expect(parser.log.gender_same_as_sex2).to be_nil
              expect(parser.log.gender_description2).to be_nil
            end
          end

          context "and the person is 18" do
            let(:attributes) { valid_attributes.merge(field_48: "18", field_51: "2", field_52: "identity") }

            it "saves the gender answers" do
              expect(parser.log.gender_same_as_sex2).to eq(2)
              expect(parser.log.gender_description2).to eq("identity")
            end
          end

          context "and the person's age is not known" do
            let(:attributes) { valid_attributes.merge(field_48: "R", field_51: "2", field_52: "identity") }

            it "is valid" do
              expect(parser).to be_valid
            end

            it "does not add errors to the gender fields" do
              expect(parser.errors[:field_51]).to be_empty
              expect(parser.errors[:field_52]).to be_empty
            end

            it "does not save the gender answers" do
              expect(parser.log.gender_same_as_sex2).to be_nil
              expect(parser.log.gender_description2).to be_nil
            end
          end
        end

        context "when valid row with valid decimal (integer) field_11" do
          before do
            allow(FeatureToggle).to receive(:bulk_upload_duplicate_log_check_enabled?).and_return(true)
          end

          let(:attributes) { valid_attributes.merge(field_11: "1.00") }

          it "returns true" do
            expect(parser).to be_valid
          end
        end

        context "when valid row with invalid decimal (non-integer) field_11" do
          before do
            allow(FeatureToggle).to receive(:bulk_upload_duplicate_log_check_enabled?).and_return(true)
          end

          let(:attributes) { valid_attributes.merge(field_11: "1.56") }

          it "returns false" do
            expect(parser).not_to be_valid
          end
        end

        context "with a valid ethnic value" do
          context "when field_45 is 20" do
            let(:attributes) { valid_attributes.merge({ field_45: "20" }) }

            it "is correctly sets ethnic and ethnic group" do
              expect(parser.log.ethnic).to eq(20)
              expect(parser.log.ethnic_group).to eq(0)
            end
          end
        end

        context "when the privacy notice is not accepted" do
          let(:attributes) { valid_attributes.merge({ field_15: nil }) }

          it "cannot be nulled" do
            parser.valid?
            expect(parser.errors[:field_15]).to eq(["You must show or give the tenant access to the MHCLG privacy notice before you can submit this log."])
          end
        end

        context "when there is a :skip_bu_error error" do
          let(:managing_org) { create(:organisation, :with_old_visible_id, rent_periods: [4, 1]) }
          let(:attributes) { valid_attributes.merge({ field_141: 3, field_145: 80 }) }

          it "does not add that error" do
            parser.valid?

            expect(parser.log.errors.map(&:attribute).sort).to eql(%i[managing_organisation_id period])
            expect(parser.errors.map(&:attribute)).to eql(%i[field_141])
          end
        end

        context "when a disabled access needs type is an invalid value and other access needs is blank" do
          let(:attributes) { valid_attributes.merge({ field_94: "2", field_97: nil }) }

          it "adds an invalid option error to the invalid field and not answered errors to the other fields" do
            parser.valid?
            not_answered = I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "disabled access needs type.")
            expect(parser.errors[:field_94]).to eql([I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "disabled access needs — a) Fully wheelchair-accessible housing.")])
            %i[field_95 field_96].each do |field|
              expect(parser.errors[field]).to eql([not_answered])
            end
            expect(parser.errors[:field_97]).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "other access needs.")])
          end
        end
      end

      describe "#validate_nulls" do
        context "when non-setup questions are null" do
          let(:attributes) { setup_section_params.merge({ field_42: "" }) }

          it "fetches the question's check_answer_label if it exists" do
            parser.valid?
            expect(parser.errors[:field_42]).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "lead tenant’s sex registered at birth.")])
          end
        end

        context "when other null error is added" do
          let(:attributes) { setup_section_params.merge({ field_127: nil }) }

          it "only has one error added to the field" do
            parser.valid?
            expect(parser.errors[:field_127]).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "was the letting made under the Choice-Based Lettings (CBL)?")])
          end
        end

        context "when an invalid value error has been added" do
          let(:attributes) { setup_section_params.merge({ field_130: "100" }) }

          it "does not add an additional error" do
            parser.valid?
            expect(parser.errors[:field_130].length).to eq(1)
            expect(parser.errors[:field_130]).to include(match I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: ""))
          end
        end
      end

      describe "invalid fields" do
        context "when a field has been marked as invalid" do
          let(:attributes) { setup_section_params.merge({ field_46: 0 }) }

          before do
            parser.add_invalid_field("field_46")
          end

          it "sets a single error on that field" do
            parser.valid?
            expect(parser.errors[:field_46].size).to eq(1)
            expect(parser.errors[:field_46]).to include(match(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "What is the lead tenant’s nationality?")))
          end
        end

        context "when a field has been marked as invalid but it is not routed to" do
          let(:attributes) { setup_section_params.merge({ field_135: 2 }) }

          before do
            parser.add_invalid_field("field_136")
          end

          it "does not set an error on that field" do
            parser.valid?
            expect(parser.errors[:field_136].size).to eq(0)
          end
        end
      end
    end

    context "when setup section not complete" do
      let(:attributes) { { bulk_upload:, field_13: "123" } }

      it "has errors on setup fields" do
        parser.valid?

        errors = parser.errors.select { |e| e.options[:category] == :setup }.map(&:attribute).sort

        expect(errors).to eql(%i[field_1 field_10 field_11 field_15 field_2 field_4 field_7 field_8 field_9])
      end
    end

    describe "#field_3" do # assigned_to
      context "when blank" do
        let(:attributes) { { bulk_upload:, field_3: "", field_4: 1 } }

        it "is permitted" do
          parser.valid?
          expect(parser.errors[:field_3]).to be_blank
        end

        it "sets assigned to to bulk upload user" do
          expect(parser.log.assigned_to).to eq(bulk_upload.user)
        end

        it "sets created by to bulk upload user" do
          expect(parser.log.created_by).to eq(bulk_upload.user)
        end
      end

      context "when blank and bulk upload user is support" do
        let(:bulk_upload) { create(:bulk_upload, :sales, user: create(:user, :support), year: 2027) }

        let(:attributes) { setup_section_params.merge(bulk_upload:, field_3: nil) }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_3]).to be_present
          expect(parser.errors[:field_3]).to include(I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "what is the CORE username of the account this letting log should be assigned to?"))
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when user could not be found" do
        let(:attributes) { { bulk_upload:, field_3: "idonotexist@example.com" } }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_3]).to be_present
        end
      end

      context "when an unaffiliated user" do
        let(:other_user) { create(:user) }

        let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_3: other_user.email, field_2: managing_org.old_visible_id } }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_3]).to be_present
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when a user part of owning org" do
        let(:other_user) { create(:user, organisation: owning_org) }

        let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_3: other_user.email, field_2: managing_org.old_visible_id } }

        it "is permitted" do
          parser.valid?
          expect(parser.errors[:field_3]).to be_blank
        end

        it "sets assigned to to the user" do
          expect(parser.log.assigned_to).to eq(other_user)
        end

        it "sets created by to bulk upload user" do
          expect(parser.log.created_by).to eq(bulk_upload.user)
        end
      end

      context "when email matches other than casing" do
        let(:other_user) { create(:user, organisation: owning_org) }

        let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_3: other_user.email.upcase!, field_2: managing_org.old_visible_id } }

        it "is permitted" do
          parser.valid?
          expect(parser.errors[:field_3]).to be_blank
        end
      end

      context "when an user part of managing org" do
        let(:other_user) { create(:user, organisation: managing_org) }

        let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_3: other_user.email, field_2: managing_org.old_visible_id } }

        it "is permitted" do
          parser.valid?
          expect(parser.errors[:field_3]).to be_blank
        end
      end
    end

    describe "#field_5, field_6" do # scheme and location fields
      context "when nullable not permitted" do
        let(:attributes) { { bulk_upload:, field_4: "2", field_11: "2", field_5: nil, field_6: nil } }

        it "cannot be nulled" do
          parser.valid?
          expect(parser.errors[:field_5]).to eq([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "scheme code.")])
          expect(parser.errors[:field_6]).to eq([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "location code.")])
        end
      end

      context "when nullable permitted" do
        let(:attributes) { { bulk_upload:, field_4: "1", field_11: "1", field_5: nil, field_6: nil } }

        it "can be nulled" do
          parser.valid?
          expect(parser.errors[:field_5]).to be_blank
          expect(parser.errors[:field_6]).to be_blank
        end
      end

      context "when using New CORE ids" do
        let(:scheme) { create(:scheme, :with_old_visible_id, owning_organisation: owning_org) }
        let!(:location) { create(:location, :with_old_visible_id, scheme:) }

        before do
          parser.valid?
        end

        context "when matching scheme cannot be found" do
          let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_4: "2", field_11: "2", field_5: "S123", field_6: location.id } }

          it "returns a setup error" do
            expect(parser.errors.where(:field_5, category: :setup).map(&:message)).to eq([I18n.t("validations.lettings.2027.bulk_upload.scheme.must_relate_to_org")])
            expect(parser.errors[:field_6]).to be_blank
          end
        end

        context "when missing location" do
          let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_4: "2", field_11: "2", field_5: "S#{scheme.id}", field_6: nil } }

          it "returns a setup error" do
            expect(parser.errors[:field_5]).to be_blank
            expect(parser.errors.where(:field_6, category: :setup).map(&:message)).to eq([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "location code.")])
            expect(parser.errors[:field_6].count).to eq(1)
          end
        end

        context "when matching location cannot be found" do
          let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_4: "2", field_11: "2", field_5: "S#{scheme.id}", field_6: "123" } }

          it "returns a setup error" do
            expect(parser.errors[:field_5]).to be_blank
            expect(parser.errors.where(:field_6, category: :setup).map(&:message)).to eq([I18n.t("validations.lettings.2027.bulk_upload.location.must_relate_to_org")])
          end
        end

        context "when matching location exists" do
          let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_4: "2", field_11: "2", field_5: "S#{scheme.id}", field_6: location.id } }

          it "does not return an error" do
            expect(parser.errors[:field_5]).to be_blank
            expect(parser.errors[:field_6]).to be_blank
          end
        end

        context "when scheme ID has leading spaces" do
          let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_4: "2", field_11: "1", field_5: " S#{scheme.id}", field_6: location.id } }

          it "does not return an error" do
            expect(parser.errors[:field_5]).to be_blank
            expect(parser.errors[:field_6]).to be_blank
          end
        end

        context "when location exists but not related" do
          let(:other_scheme) { create(:scheme, :with_old_visible_id) }
          let(:other_location) { create(:location, :with_old_visible_id, scheme: other_scheme) }
          let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_4: "2", field_11: "2", field_5: "S#{scheme.id}", field_6: other_location.id } }

          it "returns a setup error" do
            expect(parser.errors[:field_5]).to be_blank
            expect(parser.errors.where(:field_6, category: :setup).map(&:message)).to eq([I18n.t("validations.lettings.2027.bulk_upload.location.must_relate_to_org")])
          end
        end

        context "when scheme belongs to someone else" do
          let(:other_scheme) { create(:scheme, :with_old_visible_id) }
          let(:other_location) { create(:location, :with_old_visible_id, scheme: other_scheme) }
          let(:attributes) { { bulk_upload:, field_4: "2", field_11: "2", field_5: "S#{other_scheme.id}", field_6: other_location.id, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id } }

          it "returns a setup error" do
            expect(parser.errors.where(:field_5, category: :setup).map(&:message)).to eq([I18n.t("validations.lettings.2027.bulk_upload.scheme.must_relate_to_org")])
            expect(parser.errors[:field_6]).to be_blank
          end
        end

        context "when scheme belongs to owning org" do
          let(:attributes) { { bulk_upload:, field_4: "2", field_11: "2", field_5: "S#{scheme.id}", field_6: location.id, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id } }

          it "does not return an error" do
            expect(parser.errors[:field_5]).to be_blank
            expect(parser.errors[:field_6]).to be_blank
          end
        end

        context "when scheme belongs to managing org" do
          let(:managing_org_scheme) { create(:scheme, :with_old_visible_id, owning_organisation: managing_org) }
          let(:managing_org_location) { create(:location, :with_old_visible_id, scheme: managing_org_scheme) }
          let(:attributes) { { bulk_upload:, field_4: "2", field_11: "2", field_5: "S#{managing_org_scheme.id}", field_6: managing_org_location.id, field_2: managing_org.old_visible_id } }

          it "clears the scheme answer" do
            expect(parser.errors[:field_5]).to include("You must answer scheme name.")
            expect(parser.errors[:field_6]).to be_blank
          end
        end

        context "when matching location exists but is incomplete" do
          let(:incomplete_location) { create(:location, :with_old_visible_id, :incomplete, scheme:) }
          let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_4: "2", field_11: "2", field_5: "S#{scheme.id}", field_6: incomplete_location.id } }

          it "returns a setup error for scheme" do
            expect(parser.errors.where(:field_5).map(&:message)).to eq(["This location is incomplete. Select another location or update this one."])
            expect(parser.errors.where(:field_6).map(&:message)).to eq(["This location is incomplete. Select another location or update this one."])
          end
        end
      end
    end

    describe "#field_113" do # leaving reason
      context "when field_7 is 1 meaning it is a renewal" do
        context "when field_113 is 50" do
          let(:attributes) { { bulk_upload:, field_113: "50", field_7: "1" } }

          it "is permitted" do
            parser.valid?
            expect(parser.errors[:field_113]).to be_blank
          end
        end

        context "when field_113 is 51" do
          let(:attributes) { { bulk_upload:, field_113: "51", field_7: "1" } }

          it "is permitted" do
            parser.valid?
            expect(parser.errors[:field_113]).to be_blank
          end
        end

        context "when field_113 is 52" do
          let(:attributes) { { bulk_upload:, field_113: "52", field_7: "1" } }

          it "is permitted" do
            parser.valid?
            expect(parser.errors[:field_113]).to be_blank
          end
        end

        context "when field_113 is 53" do
          let(:attributes) { { bulk_upload:, field_113: "53", field_7: "1" } }

          it "is permitted" do
            parser.valid?
            expect(parser.errors[:field_113]).to be_blank
          end
        end

        context "when field_113 is not 50, 51, 52 or 53" do
          let(:attributes) { { bulk_upload:, field_113: "1", field_7: "1" } }

          it "is not permitted" do
            parser.valid?
            expect(parser.errors[:field_113]).to include(I18n.t("validations.lettings.2027.bulk_upload.reason.renewal_reason_needed"))
          end
        end
      end

      context "when no longer a valid option from previous year" do
        let(:attributes) { setup_section_params.merge({ field_113: "7" }) }

        it "returns an error" do
          parser.valid?
          expect(parser.errors[:field_113]).to include(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "what is the tenant’s main reason for the household leaving their last settled home?"))
        end
      end
    end

    describe "#field_94, #field_95, #field_96" do
      context "when one item selected" do
        let(:attributes) { { bulk_upload:, field_94: "1" } }

        it "is permitted" do
          parser.valid?
          expect(parser.errors[:field_94]).to be_blank
          expect(parser.errors[:field_95]).to be_blank
          expect(parser.errors[:field_96]).to be_blank
        end
      end

      context "when more than one item selected" do
        let(:attributes) { { bulk_upload:, field_94: "1", field_95: "1" } }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_94]).to be_present
          expect(parser.errors[:field_95]).to be_present
        end
      end
    end

    describe "#field_98" do
      context "when 1 and another disability field selected" do
        let(:attributes) { { bulk_upload:, field_98: "1", field_97: "1" } }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_98]).to be_present
        end
      end
    end

    describe "#field_99" do
      context "when 1 and another disability field selected" do
        let(:attributes) { { bulk_upload:, field_99: "1", field_97: "1" } }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_99]).to be_present
        end
      end
    end

    describe "#field_98, #field_99" do
      context "when both 1" do
        let(:attributes) { { bulk_upload:, field_98: "1", field_99: "1" } }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_98]).to be_present
          expect(parser.errors[:field_99]).to be_present
        end
      end
    end

    describe "#field_94 - #field_99" do
      context "when all blank" do
        let(:attributes) { setup_section_params.merge({ field_94: nil, field_95: nil, field_96: nil, field_97: nil, field_98: nil, field_99: nil }) }

        it "adds errors to correct fields" do
          parser.valid?
          expect(parser.errors[:field_94]).to be_present
          expect(parser.errors[:field_95]).to be_present
          expect(parser.errors[:field_96]).to be_present
          expect(parser.errors[:field_97]).to be_present
          expect(parser.errors[:field_98]).to be_present
        end
      end

      context "when one item selected and field_97 is blank" do
        let(:attributes) { setup_section_params.merge({ field_94: "1", field_97: nil }) }

        it "sets other disabled access needs as no" do
          parser.valid?
          expect(parser.errors[:field_94]).to be_blank
          expect(parser.errors[:field_97]).to be_blank
          expect(parser.log.housingneeds_other).to eq(0)
        end
      end

      context "when no disabled access option is selected but some fields are 0" do
        let(:attributes) { setup_section_params.merge({ field_94: "0", field_98: "0", field_97: nil }) }

        it "adds the same not answered errors as when all fields are blank" do
          parser.valid?
          expect(parser.errors[:field_98]).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "anybody with disabled access needs.")])
          expect(parser.errors[:field_97]).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "other access needs.")])
          %i[field_94 field_95 field_96].each do |field|
            expect(parser.errors[field]).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "disabled access needs type.")])
          end
        end
      end

      context "when a field is not 0, 1 or blank" do
        let(:attributes) { setup_section_params.merge({ field_94: "1", field_97: "0", field_99: "2" }) }

        it "adds an invalid option error to that field only" do
          parser.valid?
          expect(parser.errors[:field_99]).to eql([I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "disabled access needs — h) Don’t know.")])
          expect(parser.errors[:field_94]).to be_blank
          expect(parser.errors[:field_97]).to be_blank
        end
      end

      context "when a type and other access needs are given" do
        let(:attributes) { setup_section_params.merge({ field_94: "1", field_97: "1", field_98: "0" }) }

        it "does not add any disabled access needs errors" do
          parser.valid?
          %i[field_94 field_95 field_96 field_97 field_98 field_99].each do |field|
            expect(parser.errors[field]).to be_blank
          end
        end
      end
    end

    describe "#field_100, field_109 - 99" do
      context "when no illness but illnesses answered" do
        let(:attributes) { { bulk_upload:, field_100: "2", field_101: "1", field_102: "1", field_103: "1" } }

        it "errors added to correct fields" do
          parser.valid?
          expect(parser.errors[:field_101]).to be_present
          expect(parser.errors[:field_102]).to be_present
          expect(parser.errors[:field_103]).to be_present
          expect(parser.errors[:field_104]).not_to be_present
          expect(parser.errors[:field_105]).not_to be_present
          expect(parser.errors[:field_106]).not_to be_present
          expect(parser.errors[:field_107]).not_to be_present
          expect(parser.errors[:field_108]).not_to be_present
          expect(parser.errors[:field_109]).not_to be_present
          expect(parser.errors[:field_110]).not_to be_present
        end
      end

      context "when illness but no illnesses answered" do
        let(:attributes) { { bulk_upload:, field_100: "1", field_101: nil, field_102: nil, field_103: nil, field_104: nil, field_105: nil, field_106: nil, field_107: nil, field_108: nil, field_109: nil, field_110: nil } }

        it "errors added to correct fields" do
          parser.valid?
          expect(parser.errors[:field_101]).to be_present
          expect(parser.errors[:field_102]).to be_present
          expect(parser.errors[:field_103]).to be_present
          expect(parser.errors[:field_104]).to be_present
          expect(parser.errors[:field_105]).to be_present
          expect(parser.errors[:field_106]).to be_present
          expect(parser.errors[:field_107]).to be_present
          expect(parser.errors[:field_108]).to be_present
          expect(parser.errors[:field_109]).to be_present
          expect(parser.errors[:field_110]).to be_present
        end
      end
    end

    describe "#field_115" do
      context "when log is a renewal and field 100 is an invalid value" do
        let(:attributes) { { bulk_upload:, field_7: 1, field_115: 4 } }

        it "adds an error to field 100" do
          parser.valid?
          expect(parser.errors[:field_115]).to be_present
          expect(parser.errors[:field_115]).to include(I18n.t("validations.lettings.2027.bulk_upload.prevten.invalid"))
        end
      end

      context "when log is a renewal and field 100 is a valid value" do
        let(:attributes) { { bulk_upload:, field_7: 1, field_115: 38 } }

        it "does not add an error" do
          parser.valid?
          expect(parser.errors[:field_115]).to be_blank
        end
      end
    end

    describe "#field_127 - 115 (lettings allocation methods)" do
      %i[field_127 field_128 field_129 field_130].each do |field|
        context "when only #{field} is not given" do
          let(:attributes) do
            override = {}
            override[field] = ""
            { bulk_upload:, field_127: "2", field_128: "1", field_129: "2", field_130: "1" }.merge(override)
          end

          it "adds an error to #{field}" do
            parser.valid?
            expect(parser.errors[field]).to be_present
          end
        end
      end
    end

    describe "#field_116, field_121 - 15" do
      context "when there is a reasonable preference but none is given" do
        let(:attributes) { { bulk_upload:, field_121: "1", field_122: nil, field_123: nil, field_124: nil, field_125: nil, field_126: nil } }

        it "is not permitted" do
          parser.valid?
          expect(parser.errors[:field_122]).to be_present
          expect(parser.errors[:field_123]).to be_present
          expect(parser.errors[:field_124]).to be_present
          expect(parser.errors[:field_125]).to be_present
          expect(parser.errors[:field_126]).to be_present
        end
      end

      context "when some reasonable preference options are set as invalid values" do
        let(:attributes) { setup_section_params.merge({ bulk_upload:, field_121: "2", field_122: "2", field_123: "3", field_124: "2", field_125: "3", field_126: "-4" }) }

        it "adds errors" do
          parser.valid?
          expect(parser.errors[:field_122]).to be_present
          expect(parser.errors[:field_123]).to be_present
          expect(parser.errors[:field_124]).to be_present
          expect(parser.errors[:field_125]).to be_present
          expect(parser.errors[:field_126]).to be_present
        end
      end

      context "when some reasonable preference options are selected" do
        let(:attributes) { setup_section_params.merge({ bulk_upload:, field_121: "1", field_122: "1", field_123: nil, field_124: "1", field_125: nil, field_126: nil }) }

        it "sets the rest of the options to 0" do
          parser.valid?
          expect(parser.log.rp_homeless).to eq(1)
          expect(parser.log.rp_insan_unsat).to eq(0)
          expect(parser.log.rp_medwel).to eq(1)
          expect(parser.log.rp_hardship).to eq(0)
          expect(parser.log.rp_dontknow).to eq(0)
        end
      end
    end

    describe "#field_131, field_132, field_133, field_134, field_148" do # referral
      context "when org is LA" do
        let(:owning_org) { create(:organisation, :la, :with_old_visible_id) }

        let(:org_attributes) { { bulk_upload:, field_1: owning_org.old_visible_id } }

        context "and not renewal" do
          let(:renewal_attributes) { org_attributes.merge({ field_7: nil }) }

          context "and field_131 is valid" do
            let(:attributes) { renewal_attributes.merge({ field_131: 1 }) }

            it "does not add an error" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_blank
              expect(parser.errors[:field_132]).to be_blank
              expect(parser.errors[:field_133]).to be_blank
              expect(parser.errors[:field_134]).to be_blank
              expect(parser.errors[:field_148]).to be_blank
            end
          end

          context "and field_131 is invalid" do
            let(:attributes) { renewal_attributes.merge({ field_131: 5 }) } # PRP option

            it "adds errors to all referral fields" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_present
              expect(parser.errors[:field_132]).to be_present
              expect(parser.errors[:field_133]).to be_present
              expect(parser.errors[:field_134]).to be_present
              expect(parser.errors[:field_148]).to be_present
            end
          end

          context "and field_131 is blank" do
            let(:attributes) { renewal_attributes.merge({ field_131: nil }) }

            it "adds errors to all referral fields" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_present
              expect(parser.errors[:field_132]).to be_present
              expect(parser.errors[:field_133]).to be_present
              expect(parser.errors[:field_134]).to be_present
              expect(parser.errors[:field_148]).to be_present
            end
          end

          context "and field_131 is valid and does not expect an answer for field_148" do
            context "and field_148 is given" do
              let(:attributes) { renewal_attributes.merge({ field_131: 1, field_148: 21 }) }

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end
          end

          context "and field_131 is 3 and expects an answer for field_148" do
            let(:field_131_attributes) { renewal_attributes.merge({ field_131: 3 }) }

            context "and field_148 is valid" do
              let(:attributes) { field_131_attributes.merge({ field_148: 24 }) }

              it "does not add an error" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_blank
                expect(parser.errors[:field_132]).to be_blank
                expect(parser.errors[:field_133]).to be_blank
                expect(parser.errors[:field_134]).to be_blank
                expect(parser.errors[:field_148]).to be_blank
              end

              it "sets referral_register and referral_org" do
                parser.valid?
                expect(parser.log.referral_register).to eq(3)
                expect(parser.log.referral_org).to eq(24)
              end
            end

            context "and field_148 is invalid" do
              let(:attributes) { field_131_attributes.merge({ field_148: 35 }) } # needs field_131 to be 10

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end

            context "and field_148 is blank" do
              let(:attributes) { field_131_attributes.merge({ field_148: nil }) }

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end
          end

          context "and field_131 is 10 and expects an answer for field_148" do
            let(:field_131_attributes) { renewal_attributes.merge({ field_131: 10 }) }

            context "and field_148 is valid" do
              let(:attributes) { field_131_attributes.merge({ field_148: 35 }) }

              it "does not add an error" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_blank
                expect(parser.errors[:field_132]).to be_blank
                expect(parser.errors[:field_133]).to be_blank
                expect(parser.errors[:field_134]).to be_blank
                expect(parser.errors[:field_148]).to be_blank
              end

              it "sets referral_register and referral_org" do
                parser.valid?
                expect(parser.log.referral_register).to eq(10)
                expect(parser.log.referral_org).to eq(35)
              end
            end

            context "and field_148 is invalid" do
              let(:attributes) { field_131_attributes.merge({ field_148: 24 }) } # needs field_131 to be 3

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end

            context "and field_148 is blank" do
              let(:attributes) { field_131_attributes.merge({ field_148: nil }) }

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end
          end

          context "and other fields are given" do
            let(:attributes) { renewal_attributes.merge({ field_131: 1, field_132: 5, field_133: 1, field_87: 1 }) }

            it "adds errors to all referral fields" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_present
              expect(parser.errors[:field_132]).to be_present
              expect(parser.errors[:field_133]).to be_present
              expect(parser.errors[:field_134]).to be_present
              expect(parser.errors[:field_148]).to be_present
            end
          end
        end

        context "and is renewal" do
          let(:attributes) { org_attributes.merge({ field_7: 1, field_131: 1, field_132: 5, field_133: 1, field_134: 1, field_148: 21 }) }

          it "does not add an error for referral fields" do
            parser.valid?
            expect(parser.errors[:field_131]).to be_blank
            expect(parser.errors[:field_132]).to be_blank
            expect(parser.errors[:field_133]).to be_blank
            expect(parser.errors[:field_134]).to be_blank
            expect(parser.errors[:field_148]).to be_blank
          end
        end
      end

      context "when org is PRP" do
        let(:owning_org) { create(:organisation, :prp, :with_old_visible_id) }

        let(:org_attributes) { { bulk_upload:, field_1: owning_org.old_visible_id } }

        context "and not renewal" do
          let(:renewal_attributes) { org_attributes.merge({ field_7: nil }) }

          context "and field_132 is valid and does not expect an answer for field_133" do
            let(:attributes) { renewal_attributes.merge({ field_132: 5 }) }

            it "does not add an error" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_blank
              expect(parser.errors[:field_132]).to be_blank
              expect(parser.errors[:field_133]).to be_blank
              expect(parser.errors[:field_134]).to be_blank
              expect(parser.errors[:field_148]).to be_blank
            end

            context "and later fields are given" do
              let(:attributes) { renewal_attributes.merge({ field_132: 5, field_133: 1, field_134: 1 }) }

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end
          end

          context "and field_132 is valid and field_148 is given" do
            let(:attributes) { renewal_attributes.merge({ field_132: 5, field_148: 21 }) }

            it "adds errors to all referral fields" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_present
              expect(parser.errors[:field_132]).to be_present
              expect(parser.errors[:field_133]).to be_present
              expect(parser.errors[:field_134]).to be_present
              expect(parser.errors[:field_148]).to be_present
            end
          end

          context "and field_132 is invalid" do
            let(:attributes) { renewal_attributes.merge({ field_132: 1 }) } # LA option

            it "adds errors to all referral fields" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_present
              expect(parser.errors[:field_132]).to be_present
              expect(parser.errors[:field_133]).to be_present
              expect(parser.errors[:field_134]).to be_present
              expect(parser.errors[:field_148]).to be_present
            end
          end

          context "and field_132 is blank" do
            let(:attributes) { renewal_attributes.merge({ field_132: nil }) }

            it "adds errors to all referral fields" do
              parser.valid?
              expect(parser.errors[:field_131]).to be_present
              expect(parser.errors[:field_132]).to be_present
              expect(parser.errors[:field_133]).to be_present
              expect(parser.errors[:field_134]).to be_present
              expect(parser.errors[:field_148]).to be_present
            end
          end

          context "and field_132 is valid and expects an answer for field_133" do
            let(:field_146_attributes) { renewal_attributes.merge({ field_132: 6 }) }

            context "and field_133 is valid and does not expect an answer for field_134" do
              let(:attributes) { field_146_attributes.merge({ field_133: 2 }) }

              it "does not add an error" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_blank
                expect(parser.errors[:field_132]).to be_blank
                expect(parser.errors[:field_133]).to be_blank
                expect(parser.errors[:field_134]).to be_blank
                expect(parser.errors[:field_148]).to be_blank
              end

              context "and later fields are given" do
                let(:attributes) { field_146_attributes.merge({ field_133: 2, field_134: 1 }) }

                it "adds errors to all referral fields" do
                  parser.valid?
                  expect(parser.errors[:field_131]).to be_present
                  expect(parser.errors[:field_132]).to be_present
                  expect(parser.errors[:field_133]).to be_present
                  expect(parser.errors[:field_134]).to be_present
                  expect(parser.errors[:field_148]).to be_present
                end
              end
            end

            context "and field_133 is invalid" do
              let(:attributes) { field_146_attributes.merge({ field_133: 5 }) } # needs field_132 to be 7

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end

            context "and field_133 is blank" do
              let(:attributes) { field_146_attributes.merge({ field_133: nil }) }

              it "adds errors to all referral fields" do
                parser.valid?
                expect(parser.errors[:field_131]).to be_present
                expect(parser.errors[:field_132]).to be_present
                expect(parser.errors[:field_133]).to be_present
                expect(parser.errors[:field_134]).to be_present
                expect(parser.errors[:field_148]).to be_present
              end
            end

            context "and field_133 is valid and expects an answer for field_134" do
              let(:field_147_attributes) { field_146_attributes.merge({ field_133: 1 }) }

              context "and field_134 is valid" do
                let(:attributes) { field_147_attributes.merge({ field_134: 1 }) }

                it "does not add an error" do
                  parser.valid?
                  expect(parser.errors[:field_131]).to be_blank
                  expect(parser.errors[:field_132]).to be_blank
                  expect(parser.errors[:field_133]).to be_blank
                  expect(parser.errors[:field_134]).to be_blank
                  expect(parser.errors[:field_148]).to be_blank
                end
              end

              context "and field_134 is invalid" do
                let(:attributes) { field_147_attributes.merge({ field_134: 11 }) } # needs field_133 to be 7

                it "adds errors to all referral fields" do
                  parser.valid?
                  expect(parser.errors[:field_131]).to be_present
                  expect(parser.errors[:field_132]).to be_present
                  expect(parser.errors[:field_133]).to be_present
                  expect(parser.errors[:field_134]).to be_present
                  expect(parser.errors[:field_148]).to be_present
                end
              end

              context "and field_134 is blank" do
                let(:attributes) { field_147_attributes.merge({ field_134: nil }) }

                it "adds errors to all referral fields" do
                  parser.valid?
                  expect(parser.errors[:field_131]).to be_present
                  expect(parser.errors[:field_132]).to be_present
                  expect(parser.errors[:field_133]).to be_present
                  expect(parser.errors[:field_134]).to be_present
                  expect(parser.errors[:field_148]).to be_present
                end
              end
            end
          end
        end

        context "and is renewal" do
          let(:attributes) { org_attributes.merge({ field_7: 1, field_131: 1, field_132: 5, field_133: 1, field_134: 1, field_148: 21 }) }

          it "does not add an error for referral fields" do
            parser.valid?
            expect(parser.errors[:field_131]).to be_blank
            expect(parser.errors[:field_132]).to be_blank
            expect(parser.errors[:field_133]).to be_blank
            expect(parser.errors[:field_134]).to be_blank
            expect(parser.errors[:field_148]).to be_blank
          end
        end
      end
    end

    describe "fields 7, 8, 9 => startdate" do
      context "when any one of these fields is blank" do
        let(:attributes) { { bulk_upload:, field_11: "1", field_8: nil, field_9: nil, field_10: nil } }

        it "returns an error" do
          parser.valid?
          expect(parser.errors[:field_8]).to be_present
          expect(parser.errors[:field_9]).to be_present
          expect(parser.errors[:field_10]).to be_present
        end
      end

      context "when field_10 is 4 digits instead of 2" do
        let(:attributes) { setup_section_params.merge({ bulk_upload:, field_10: "2027", field_9: "4", field_8: "5" }) }

        it "correctly sets the date" do
          parser.valid?
          expect(parser.errors[:field_10]).to be_empty
          expect(parser.log.startdate).to eq(Time.zone.local(2027, 4, 5))
        end
      end

      context "when field_10 is not 4 or 2 digits" do
        let(:attributes) { { bulk_upload:, field_10: "204" } }

        it "returns an error" do
          parser.valid?
          expect(parser.errors[:field_10]).to include(I18n.t("validations.lettings.2027.bulk_upload.startdate.year_not_two_or_four_digits"))
        end
      end

      context "when invalid date given" do
        let(:attributes) { { bulk_upload:, field_11: "1", field_8: "a", field_9: "12", field_10: "23" } }

        it "does not raise an error" do
          expect { parser.valid? }.not_to raise_error
        end
      end

      context "when inside of collection year" do
        let(:attributes) { { bulk_upload:, field_8: "1", field_9: "10", field_10: "27" } }
        let(:bulk_upload) { create(:bulk_upload, :lettings, user:, year: 2027) }

        it "does not return errors" do
          parser.valid?
          expect(parser.errors[:field_8]).not_to be_present
          expect(parser.errors[:field_9]).not_to be_present
          expect(parser.errors[:field_10]).not_to be_present
        end
      end

      context "when outside of collection year" do
        around do |example|
          Timecop.freeze(Date.new(2024, 4, 2)) do
            example.run
          end
        end

        let(:attributes) { { bulk_upload:, field_8: "1", field_9: "1", field_10: "23" } }

        let(:bulk_upload) { create(:bulk_upload, :lettings, user:, year: 2024) }

        it "returns setup errors" do
          parser.valid?
          expect(parser.errors.where(:field_8, category: :setup)).to be_present
          expect(parser.errors.where(:field_9, category: :setup)).to be_present
          expect(parser.errors.where(:field_10, category: :setup)).to be_present
        end
      end
    end

    describe "#field_1" do # owning org
      context "when blank" do
        let(:attributes) { { bulk_upload:, field_1: "", field_4: 1 } }

        it "is not permitted as setup error" do
          parser.valid?
          expect(parser.errors.where(:field_1, category: :setup).map(&:message)).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "owning organisation.")])
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when cannot find owning org" do
        let(:attributes) { { bulk_upload:, field_1: "donotexist" } }

        it "is not permitted as setup error" do
          parser.valid?

          setup_errors = parser.errors.select { |e| e.options[:category] == :setup }

          expect(setup_errors.find { |e| e.attribute == :field_1 }.message).to eql(I18n.t("validations.lettings.2027.bulk_upload.owning_organisation.not_found"))
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when org is not stock owning" do
        let(:owning_org) { create(:organisation, :with_old_visible_id, :does_not_own_stock) }

        let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id } }

        it "is not permitted as setup error" do
          parser.valid?

          setup_errors = parser.errors.select { |e| e.options[:category] == :setup }

          expect(setup_errors.find { |e| e.attribute == :field_1 }.message).to eql(I18n.t("validations.lettings.2027.bulk_upload.owning_organisation.not_stock_owner"))
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when not affiliated with owning org" do
        let(:unaffiliated_org) { create(:organisation, :with_old_visible_id) }

        let(:attributes) { { bulk_upload:, field_1: unaffiliated_org.old_visible_id } }

        it "is not permitted as setup error" do
          parser.valid?

          setup_errors = parser.errors.select { |e| e.options[:category] == :setup }

          expect(setup_errors.find { |e| e.attribute == :field_1 }.message).to eql(I18n.t("validations.lettings.2027.bulk_upload.owning_organisation.not_permitted.not_support"))
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when user's org has absorbed owning organisation" do
        let(:merged_org) { create(:organisation, :with_old_visible_id, holds_own_stock: true) }
        let(:merged_org_stock_owner) { create(:organisation, :with_old_visible_id, holds_own_stock: true) }

        let(:attributes) { { bulk_upload:, field_1: merged_org_stock_owner.old_visible_id, field_2: merged_org.old_visible_id, field_3: user.email } }

        before do
          create(:organisation_relationship, parent_organisation: merged_org_stock_owner, child_organisation: merged_org)
          merged_org.update!(absorbing_organisation: user.organisation, merge_date: Time.zone.today)
          merged_org.reload
          user.organisation.reload
        end

        it "is permitted" do
          parser = described_class.new(attributes)

          parser.valid?
          expect(parser.errors.where(:field_1)).not_to be_present
          expect(parser.errors.where(:field_3)).not_to be_present
        end
      end

      context "when user's org has absorbed owning organisation before the startdate" do
        let(:merged_org) { create(:organisation, :with_old_visible_id, holds_own_stock: true) }

        let(:attributes) { setup_section_params.merge({ field_1: merged_org.old_visible_id, field_2: merged_org.old_visible_id, field_3: user.email }) }

        before do
          merged_org.update!(absorbing_organisation: user.organisation, merge_date: Time.zone.today - 5.years)
          merged_org.reload
          user.organisation.reload
        end

        it "is not permitted" do
          parser = described_class.new(attributes)

          parser.valid?
          expect(parser.errors[:field_1]).to include(/The owning organisation must be active on the tenancy start date/)
          expect(parser.errors[:field_2]).to include(/The managing organisation must be active on the tenancy start date/)
          expect(parser.errors[:field_8]).to include(/Enter a date when the owning and managing organisation was active/)
          expect(parser.errors[:field_9]).to include(/Enter a date when the owning and managing organisation was active/)
          expect(parser.errors[:field_10]).to include(/Enter a date when the owning and managing organisation was active/)
        end
      end

      context "when user is an unaffiliated non-support user and bulk upload organisation is affiliated with the owning organisation" do
        let(:affiliated_org) { create(:organisation, :with_old_visible_id) }
        let(:unaffiliated_user) { create(:user, organisation: create(:organisation)) }
        let(:attributes) { { bulk_upload:, field_1: affiliated_org.old_visible_id } }
        let(:organisation_id) { unaffiliated_user.organisation_id }

        before do
          create(:organisation_relationship, parent_organisation: owning_org, child_organisation: affiliated_org)
          bulk_upload.update!(organisation_id:, user: unaffiliated_user)
        end

        it "blocks log creation and adds an error to field_1" do
          parser = described_class.new(attributes)
          parser.valid?
          expect(parser).to be_block_log_creation
          expect(parser.errors[:field_1]).to include(I18n.t("validations.lettings.2027.bulk_upload.owning_organisation.not_permitted.not_support"))
        end
      end

      context "when user is an unaffiliated support user and bulk upload organisation is affiliated with the owning organisation" do
        let(:affiliated_org) { create(:organisation, :with_old_visible_id) }
        let(:unaffiliated_support_user) { create(:user, :support, organisation: create(:organisation)) }
        let(:attributes) { { bulk_upload:, field_1: affiliated_org.old_visible_id } }
        let(:organisation_id) { affiliated_org.id }

        before do
          create(:organisation_relationship, parent_organisation: owning_org, child_organisation: affiliated_org)
          bulk_upload.update!(organisation_id:, user: unaffiliated_support_user)
        end

        it "does not block log creation and does not add an error to field_1" do
          parser = described_class.new(attributes)
          parser.valid?
          expect(parser.errors[:field_1]).not_to include(I18n.t("validations.lettings.2027.bulk_upload.owning_organisation.not_permitted"))
        end
      end
    end

    describe "#field_2" do # managing org
      context "when blank" do
        let(:attributes) { { bulk_upload:, field_2: "", field_4: 1 } }

        it "is not permitted as setup error" do
          parser.valid?

          setup_errors = parser.errors.select { |e| e.options[:category] == :setup }

          expect(setup_errors.find { |e| e.attribute == :field_2 }.message).to eql(I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "managing organisation."))
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when cannot find managing org" do
        let(:attributes) { { bulk_upload:, field_2: "donotexist" } }

        it "is not permitted as setup error" do
          parser.valid?

          setup_errors = parser.errors.select { |e| e.options[:category] == :setup }

          expect(setup_errors.find { |e| e.attribute == :field_2 }.message).to eql(I18n.t("validations.lettings.2027.bulk_upload.managing_organisation.not_found"))
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end

      context "when not affiliated with managing org" do
        let(:unaffiliated_org) { create(:organisation, :with_old_visible_id) }

        let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: unaffiliated_org.old_visible_id } }

        it "is not permitted as setup error" do
          parser.valid?

          setup_errors = parser.errors.select { |e| e.options[:category] == :setup }

          expect(setup_errors.find { |e| e.attribute == :field_2 }.message).to eql(I18n.t("validations.lettings.2027.bulk_upload.managing_organisation.no_relationship"))
        end

        it "blocks log creation" do
          parser.valid?
          expect(parser).to be_block_log_creation
        end
      end
    end

    describe "#field_4" do # needs type
      context "when blank" do
        let(:attributes) { { bulk_upload:, field_4: nil, field_13: "123" } }

        it "is reported as a setup error" do
          parser.valid?
          expect(parser.errors.where(:field_4, category: :setup).map(&:message)).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "needs type.")])
        end
      end
    end

    describe "#field_11" do # rent type
      context "when Key Worker Living Rent" do
        let(:attributes) { setup_section_params.merge({ field_11: "8" }) }

        it "does not add a setup error" do
          parser.valid?
          expect(parser.errors.where(:field_11, category: :setup)).to be_empty
        end
      end

      context "when not a valid option" do
        let(:attributes) { setup_section_params.merge({ field_11: "9" }) }

        it "adds a setup error" do
          parser.valid?
          expect(parser.errors.where(:field_11, category: :setup).map(&:message)).to include(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "rent type."))
        end
      end
    end

    describe "#field_7" do # renewal
      context "when blank" do
        let(:attributes) { { bulk_upload:, field_1: owning_org.old_visible_id, field_2: owning_org.old_visible_id, field_7: "" } }

        it "has setup errors on the field" do
          parser.valid?
          expect(parser.errors.where(:field_7, category: :setup).map(&:message)).to eql([I18n.t("validations.lettings.2027.bulk_upload.not_answered", question: "property renewal.")])
        end
      end

      context "when none possible option selected" do
        let(:attributes) { setup_section_params.merge({ field_7: "101" }) }

        it "adds a setup error" do
          parser.valid?
          expect(parser.errors.where(:field_7, category: :setup).map(&:message)).to include(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "is this letting a renewal of social housing to the same tenant in the same property?"))
        end
      end
    end

    describe "UPRN and address fields" do
      let(:location_postcode_soft_validation_message) do
        [
          I18n.t("forms.2027.lettings.soft_validations.location_postcode_value_check.title_text", postcode_full: "BB2 2BB", location_postcode: postcode),
          I18n.t("forms.2027.lettings.soft_validations.location_postcode_value_check.informative_text"),
        ].join(" ")
      end

      %i[
        general_needs
        supported_housing
      ].each do |needs_type|
        context "with a #{needs_type.to_s.tr('_', ' ')} log" do
          let(:base_attributes) do
            setup_section_params.merge({
              field_4: needs_type == :supported_housing ? 2 : 1,
              field_5: needs_type == :supported_housing ? "S#{scheme.id}" : nil,
              field_6: needs_type == :supported_housing ? location.old_visible_id : nil,
            }.compact)
          end

          context "when a valid UPRN is given" do
            context "and address fields are not given" do
              let(:attributes) { base_attributes.merge({ field_18: "123456789012" }) }

              it "does not add errors" do
                parser.valid?
                %i[field_18 field_19 field_20 field_21 field_22 field_23 field_24].each do |field|
                  expect(parser.errors[field]).to be_empty
                end
              end

              if needs_type == :supported_housing
                context "and the postcode associated with the UPRN does not match the postcode associated with the location" do
                  before do
                    stub_request(:get, /api\.os\.uk\/search\/places\/v1\/uprn/)
                      .to_return(status: 200, body: '{"status":200,"results":[{"DPA":{
                        "PO_BOX_NUMBER": "fake",
                        "ORGANISATION_NAME": "org",
                        "DEPARTMENT_NAME": "name",
                        "SUB_BUILDING_NAME": "building",
                        "BUILDING_NAME": "name",
                        "BUILDING_NUMBER": "number",
                        "DEPENDENT_THOROUGHFARE_NAME": "data",
                        "THOROUGHFARE_NAME": "thing",
                        "POST_TOWN": "London",
                        "POSTCODE": "BB2 2BB"
                       }}]}', headers: {})
                  end

                  it "adds a soft validation error to the UPRN field" do
                    parser.valid?
                    expect(parser.errors.where(:field_18, category: :soft_validation).map(&:message)).to eql([location_postcode_soft_validation_message])
                  end

                  it "does not add a hard error to the UPRN or location fields" do
                    parser.valid?
                    expect(parser.errors.where(:field_18).reject { |e| e.options[:category] == :soft_validation }).to be_empty
                    expect(parser.errors.where(:field_6)).to be_empty
                  end
                end
              end
            end
          end

          context "when an invalid UPRN is given" do
            context "and address fields are not given" do
              let(:attributes) { base_attributes.merge({ field_18: "1234567890123" }) }

              it "adds an appropriate error to the UPRN field" do
                parser.valid?
                expect(parser.errors[:field_18]).to eql(["UPRN must be 12 digits or less."])
              end

              it "adds errors to missing key address fields" do
                parser.valid?
                expect(parser.errors[:field_19]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.not_answered', question: 'address line 1.')} #{confidential_suffix}"])
                expect(parser.errors[:field_21]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.not_answered', question: 'town or city.')} #{confidential_suffix}"])
                expect(parser.errors[:field_23]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.not_answered', question: 'part 1 of postcode.')} #{confidential_suffix}"])
                expect(parser.errors[:field_24]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.not_answered', question: 'part 2 of postcode.')} #{confidential_suffix}"])
              end
            end

            context "and address fields are given" do
              let(:attributes) { base_attributes.merge({ field_18: "1234567890123", field_19: "address line 1", field_21: "town or city", field_23: postcode_first_part, field_24: postcode_second_part }) }

              it "adds an error to the UPRN field only" do
                parser.valid?
                expect(parser.errors[:field_18]).to eql(["UPRN must be 12 digits or less."])
                %i[field_19 field_21 field_23 field_24].each do |field|
                  expect(parser.errors[field]).to be_empty
                end
              end

              it "does not do an address search" do
                parser.valid?
                expect(a_request(:any, /api\.os\.uk\/search\/places\/v1\/find/)).not_to have_been_made
              end
            end
          end

          context "when no UPRN is given" do
            context "and no address fields are given" do
              let(:attributes) { base_attributes.merge({ field_4: 1 }) }

              it "adds appropriate errors to UPRN and key address fields" do
                parser.valid?
                expect(parser.errors[:field_18]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.address.not_answered')} #{confidential_suffix}"])
                expect(parser.errors[:field_19]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.address.not_answered')} #{confidential_suffix}"])
                expect(parser.errors[:field_21]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.address.not_answered')} #{confidential_suffix}"])
                expect(parser.errors[:field_23]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.address.not_answered')} #{confidential_suffix}"])
                expect(parser.errors[:field_24]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.address.not_answered')} #{confidential_suffix}"])
              end

              it "appends the confidential scheme guidance to each address error" do
                parser.valid?
                %i[field_18 field_19 field_21 field_23 field_24].each do |field|
                  expect(parser.errors[field].first).to end_with(
                    "If your letting is in a confidential scheme, check the scheme you chose. A coordinator can edit a scheme to confidential on the ‘Schemes' page.",
                  )
                end
              end
            end

            context "and some key address field is missing" do
              let(:attributes) { base_attributes.merge({ field_21: "town or city", field_23: postcode_first_part, field_24: postcode_second_part }) }

              it "adds errors to UPRN and the missing key address field" do
                parser.valid?
                expect(parser.errors[:field_18]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.address.not_answered')} #{confidential_suffix}"])
                expect(parser.errors[:field_19]).to eql(["#{I18n.t('validations.lettings.2027.bulk_upload.address.not_answered')} #{confidential_suffix}"])
                expect(parser.errors[:field_21]).to be_empty
                expect(parser.errors[:field_23]).to be_empty
                expect(parser.errors[:field_24]).to be_empty
              end
            end

            context "and all key address fields are present" do
              let(:attributes) { base_attributes.merge({ field_18: nil, field_19: "address line 1", field_21: "town or city", field_23: postcode_first_part, field_24: postcode_second_part }) }

              context "and an address can be found with a high enough match rating" do
                before do
                  stub_request(:get, /api\.os\.uk\/search\/places\/v1\/find/)
                    .to_return(status: 200, body: { results: [{ DPA: { MATCH: 0.7, BUILDING_NAME: "", POST_TOWN: "", POSTCODE: postcode, UPRN: "1" } }] }.to_json, headers: {})
                end

                it "does not add errors" do
                  parser.valid?
                  %i[field_18 field_19 field_20 field_21 field_22 field_23 field_24].each do |field|
                    expect(parser.errors[field]).to be_empty
                  end
                end

                it "does not set manual address input" do
                  parser.valid?
                  expect(parser.log.manual_address_entry_selected).to be_falsey
                end
              end

              context "when no address can be found" do
                before do
                  stub_request(:get, /api\.os\.uk\/search\/places\/v1\/find/)
                    .to_return(status: 200, body: { results: [] }.to_json, headers: {})
                end

                it "does not add errors" do
                  parser.valid?
                  %i[field_18 field_19 field_20 field_21 field_22 field_23 field_24].each do |field|
                    expect(parser.errors[field]).to be_empty
                  end
                end

                it "sets manual address input" do
                  parser.valid?
                  expect(parser.log.manual_address_entry_selected).to be_truthy
                  expect(parser.log.address_line1).to eq("address line 1")
                  expect(parser.log.town_or_city).to eq("town or city")
                  expect(parser.log.postcode_full).to eq(postcode)
                end

                if needs_type == :supported_housing
                  context "and the postcode entered manually does not match the postcode associated with the location" do
                    let(:attributes) { base_attributes.merge({ field_18: nil, field_19: "address line 1", field_21: "town or city", field_23: "BB2", field_24: "2BB" }) }

                    it "adds a soft validation error to the postcode fields" do
                      parser.valid?
                      soft_validation_messages = %i[field_23 field_24 field_25].flat_map { |field| parser.errors.where(field, category: :soft_validation).map(&:message) }
                      expect(soft_validation_messages).to eql([location_postcode_soft_validation_message])
                    end

                    it "does not add hard errors to the postcode, LA or location fields" do
                      parser.valid?
                      %i[field_23 field_24 field_25].each do |field|
                        expect(parser.errors.where(field).reject { |e| e.options[:category] == :soft_validation }).to be_empty
                      end
                      expect(parser.errors.where(:field_6)).to be_empty
                    end
                  end
                end
              end

              context "when a single address with not a high enough match rating is returned" do
                before do
                  stub_request(:get, /api\.os\.uk\/search\/places\/v1\/find/)
                    .to_return(status: 200, body: { results: [{ DPA: { MATCH: 0.6, BUILDING_NAME: "", POST_TOWN: "", POSTCODE: postcode, UPRN: "1" } }] }.to_json, headers: {})
                end

                it "does not add errors" do
                  parser.valid?
                  %i[field_18 field_19 field_20 field_21 field_22 field_23 field_24].each do |field|
                    expect(parser.errors[field]).to be_empty
                  end
                end

                it "sets manual address input" do
                  parser.valid?
                  expect(parser.log.manual_address_entry_selected).to be_truthy
                  expect(parser.log.address_line1).to eq("address line 1")
                  expect(parser.log.town_or_city).to eq("town or city")
                  expect(parser.log.postcode_full).to eq(postcode)
                end

                if needs_type == :supported_housing
                  context "and the postcode entered manually does not match the postcode associated with the location" do
                    let(:attributes) { base_attributes.merge({ field_18: nil, field_19: "address line 1", field_21: "town or city", field_23: "BB2", field_24: "2BB" }) }

                    it "adds a soft validation error to the postcode fields" do
                      parser.valid?
                      soft_validation_messages = %i[field_23 field_24 field_25].flat_map { |field| parser.errors.where(field, category: :soft_validation).map(&:message) }
                      expect(soft_validation_messages).to eql([location_postcode_soft_validation_message])
                    end

                    it "does not add hard errors to the postcode, LA or location fields" do
                      parser.valid?
                      %i[field_23 field_24 field_25].each do |field|
                        expect(parser.errors.where(field).reject { |e| e.options[:category] == :soft_validation }).to be_empty
                      end
                      expect(parser.errors.where(:field_6)).to be_empty
                    end
                  end
                end
              end

              context "when no addresses have a high enough match rating" do
                before do
                  stub_request(:get, /api\.os\.uk\/search\/places\/v1\/find/)
                    .to_return(status: 200, body: { results: [{ DPA: { MATCH: 0.6, BUILDING_NAME: "", POST_TOWN: "", POSTCODE: postcode, UPRN: "1" } }, { DPA: { MATCH: 0.8, BUILDING_NAME: "", POST_TOWN: "", POSTCODE: "BB2 2BB", UPRN: "2" } }] }.to_json, headers: {})
                end

                it "does not add errors" do
                  parser.valid?
                  %i[field_18 field_19 field_20 field_21 field_22 field_23 field_24].each do |field|
                    expect(parser.errors[field]).to be_empty
                  end
                end

                it "sets manual address input" do
                  parser.valid?
                  expect(parser.log.manual_address_entry_selected).to be_truthy
                  expect(parser.log.manual_address_entry_selected).to be_truthy
                  expect(parser.log.address_line1).to eq("address line 1")
                  expect(parser.log.town_or_city).to eq("town or city")
                  expect(parser.log.postcode_full).to eq(postcode)
                end

                if needs_type == :supported_housing
                  context "and the postcode entered manually does not match the postcode associated with the location" do
                    let(:attributes) { base_attributes.merge({ field_18: nil, field_19: "address line 1", field_21: "town or city", field_23: "BB2", field_24: "2BB" }) }

                    it "adds a soft validation error to the postcode fields" do
                      parser.valid?
                      soft_validation_messages = %i[field_23 field_24 field_25].flat_map { |field| parser.errors.where(field, category: :soft_validation).map(&:message) }
                      expect(soft_validation_messages).to eql([location_postcode_soft_validation_message])
                    end

                    it "does not add hard errors to the postcode, LA or location fields" do
                      parser.valid?
                      %i[field_23 field_24 field_25].each do |field|
                        expect(parser.errors.where(field).reject { |e| e.options[:category] == :soft_validation }).to be_empty
                      end
                      expect(parser.errors.where(:field_6)).to be_empty
                    end
                  end
                end
              end
            end
          end
        end
      end
    end

    describe "UPRN and address fields for a supported housing log in a confidential scheme" do
      let(:scheme) { create(:scheme, :with_old_visible_id, owning_organisation: owning_org, sensitive: 1) }
      let(:base_attributes) do
        setup_section_params.merge({
          field_4: 2,
          field_5: "S#{scheme.id}",
          field_6: location.old_visible_id,
        })
      end

      context "when no UPRN or address fields are provided" do
        let(:attributes) { base_attributes.merge({ field_18: nil, field_19: nil, field_20: nil, field_21: nil, field_22: nil, field_23: nil, field_24: nil }) }

        it "does not require the address or UPRN (no not answered errors)" do
          parser.valid?
          %i[field_18 field_19 field_20 field_21 field_22 field_23 field_24].each do |field|
            expect(parser.errors[field]).to be_empty
          end
        end

        it "does not import any address or UPRN fields" do
          log = parser.log
          log.valid?
          expect(log.read_attribute(:uprn)).to be_nil
          expect(log.read_attribute(:address_line1)).to be_nil
          expect(log.read_attribute(:address_line2)).to be_nil
          expect(log.read_attribute(:town_or_city)).to be_nil
          expect(log.read_attribute(:county)).to be_nil
          expect(log.read_attribute(:postcode_full)).to be_nil
        end

        it "derives the local authority from the scheme's location" do
          log = parser.log
          log.valid?
          expect(log.la).to eq(location.location_code)
        end
      end

      context "when address and UPRN fields are provided in the template" do
        let(:attributes) do
          base_attributes.merge({
            field_18: "123456789012",
            field_19: "1 Test Street",
            field_20: "Test District",
            field_21: "Testville",
            field_22: "Testshire",
            field_23: postcode_first_part,
            field_24: postcode_second_part,
            field_25: "E09000008",
          })
        end

        it "ignores them and does not import the address or UPRN fields" do
          log = parser.log
          log.valid?
          expect(log.read_attribute(:uprn)).to be_nil
          expect(log.read_attribute(:address_line1)).to be_nil
          expect(log.read_attribute(:address_line2)).to be_nil
          expect(log.read_attribute(:town_or_city)).to be_nil
          expect(log.read_attribute(:county)).to be_nil
          expect(log.read_attribute(:postcode_full)).to be_nil
        end

        it "still derives the local authority from the scheme's location, ignoring the template LA" do
          log = parser.log
          log.valid?
          expect(log.la).to eq(location.location_code)
        end
      end
    end

    describe "#field_17" do # unitletas
      context "when no longer a valid option from previous year" do
        let(:attributes) { setup_section_params.merge({ field_17: "4" }) }

        it "returns an error" do
          parser.valid?
          expect(parser.errors[:field_17]).to be_present
        end
      end

      context "when Key Worker Living Rent basis" do
        let(:attributes) { setup_section_params.merge({ field_17: "10" }) }

        it "does not return an error" do
          parser.valid?
          expect(parser.errors[:field_17]).to be_empty
        end
      end
    end

    describe "#field_48" do # age2
      context "when null but gender given" do
        let(:attributes) { setup_section_params.merge({ field_48: "", field_50: "F" }) }

        it "returns an error" do
          parser.valid?
          expect(parser.errors[:field_48]).to be_present
        end
      end
    end

    describe "#field_46" do
      context "when field_46 is a 3 digit nationality code" do
        let(:attributes) { setup_section_params.merge({ field_46: "036" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(36)
          expect(parser.log.nationality_all_group).to be(12)
        end
      end

      context "when field_46 is a nationality code without the trailing 0s" do
        let(:attributes) { setup_section_params.merge({ field_46: "36" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(36)
          expect(parser.log.nationality_all_group).to be(12)
        end
      end

      context "when field_46 is a nationality code with trailing 0s" do
        let(:attributes) { setup_section_params.merge({ field_46: "0036" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(36)
          expect(parser.log.nationality_all_group).to be(12)
        end
      end

      context "when field_46 is 0" do
        let(:attributes) { setup_section_params.merge({ field_46: "0" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(0)
          expect(parser.log.nationality_all_group).to be(0)
        end
      end

      context "when field_46 is 000" do
        let(:attributes) { setup_section_params.merge({ field_46: "000" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(0)
          expect(parser.log.nationality_all_group).to be(0)
        end
      end

      context "when field_46 is 0000" do
        let(:attributes) { setup_section_params.merge({ field_46: "0000" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(0)
          expect(parser.log.nationality_all_group).to be(0)
        end
      end

      context "when field_46 is 826" do
        let(:attributes) { setup_section_params.merge({ field_46: "826" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(826)
          expect(parser.log.nationality_all_group).to be(826)
        end
      end

      context "when field_46 is 826 with trailing 0s" do
        let(:attributes) { setup_section_params.merge({ field_46: "0826" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be(826)
          expect(parser.log.nationality_all_group).to be(826)
        end
      end

      context "when field_46 is not a valid option" do
        let(:attributes) { setup_section_params.merge({ field_46: "123123" }) }

        it "is correctly set" do
          expect(parser.log.nationality_all).to be_nil
          expect(parser.log.nationality_all_group).to be_nil
        end

        it "adds an error to field_46" do
          parser.valid?
          expect(parser.errors["field_46"]).to include(I18n.t("validations.lettings.2027.bulk_upload.nationality.invalid"))
        end
      end
    end

    describe "soft validations" do
      context "when soft validation is triggered" do
        let(:attributes) { setup_section_params.merge({ field_41: 22, field_47: 5 }) }

        it "adds an error to the relevant fields" do
          parser.valid?
          expect(parser.errors.where(:field_41, category: :soft_validation)).to be_present
          expect(parser.errors.where(:field_47, category: :soft_validation)).to be_present
        end

        it "populates with correct error message" do
          parser.valid?
          expect(parser.errors.where(:field_41, category: :soft_validation).first.message).to eql("You told us this person is aged 22 years and retired. The minimum expected retirement age in England is 66.")
          expect(parser.errors.where(:field_47, category: :soft_validation).first.message).to eql("You told us this person is aged 22 years and retired. The minimum expected retirement age in England is 66.")
        end
      end

      context "when a soft validation is triggered that relates both to fields that are and are not routed to" do
        let(:attributes) { setup_section_params.merge({ field_93: "1", field_42: "M", field_48: "30", field_50: "M", field_56: "M", field_43: 1, field_51: 1, field_57: 1 }) }

        it "adds errors to fields that are routed to" do
          parser.valid?
          expect(parser.errors.where(:field_42, category: :soft_validation)).to be_present
          expect(parser.errors.where(:field_43, category: :soft_validation)).to be_present
          expect(parser.errors.where(:field_50, category: :soft_validation)).to be_present
          expect(parser.errors.where(:field_51, category: :soft_validation)).to be_present
        end

        it "does not add errors to fields that are not routed to" do
          parser.valid?
          expect(parser.errors.where(:field_62, category: :soft_validation)).not_to be_present
          expect(parser.errors.where(:field_63, category: :soft_validation)).not_to be_present
          expect(parser.errors.where(:field_68, category: :soft_validation)).not_to be_present
          expect(parser.errors.where(:field_69, category: :soft_validation)).not_to be_present
        end
      end

      context "when soft validation is triggered and not required" do
        let(:attributes) { setup_section_params.merge({ field_142: 120, field_143: 120, field_144: 120, field_145: 120, field_141: 1, field_28: 1, field_4: 1, field_11: "2", field_25: "E09000008" }) }

        it "adds an error to the relevant fields" do
          parser.valid?
          expect(parser.errors.where(:field_142, category: :soft_validation)).to be_present
        end

        it "populates with correct error message" do
          parser.valid?
          expect(parser.errors.where(:field_142, category: :soft_validation).count).to be(1)
          expect(parser.errors.where(:field_142, category: :soft_validation).first.message).to eql("You told us the rent is £120.00 every week. This is higher than we would expect.")
        end
      end

      context "when an invalid ecstat1 is given" do
        let(:attributes) { setup_section_params.merge({ field_47: 11, field_137: 123, field_136: 1 }) }

        it "does not run net income soft validations validation" do
          parser.valid?
          expect(parser.errors.where(:field_47).count).to be(1)
        end
      end
    end

    describe "log_already_exists?" do
      let(:attributes) { { bulk_upload: } }

      before do
        build(:lettings_log, owning_organisation: nil, startdate: nil, tenancycode: nil, location: nil, age1: nil, sexrab1: nil, sex1: nil, ecstat1: nil, brent: nil, scharge: nil, pscharge: nil, supcharg: nil).save(validate: false)
      end

      it "does not add duplicate logs validation to the blank row" do
        expect(parser.log_already_exists?).to be(false)
      end
    end
  end

  describe "#log" do
    describe "#assigned_to" do
      context "when blank" do
        let(:attributes) { setup_section_params }

        it "takes the user that is uploading" do
          expect(parser.log.assigned_to).to eql(bulk_upload.user)
        end
      end

      context "when email specified" do
        let(:other_user) { create(:user, organisation: owning_org) }

        let(:attributes) { setup_section_params.merge(field_3: other_user.email) }

        it "sets to user with specified email" do
          expect(parser.log.assigned_to).to eql(other_user)
        end
      end
    end

    describe "address-related fields" do
      %i[
        general_needs
        supported_housing
      ].each do |needs_type|
        context "with a #{needs_type.to_s.tr('_', ' ')} log" do
          let(:base_attributes) do
            {
              bulk_upload:,
              field_4: needs_type == :supported_housing ? 2 : 1,
              field_5: needs_type == :supported_housing ? "S#{scheme.id}" : nil,
              field_6: needs_type == :supported_housing ? location.old_visible_id : nil,
            }.compact
          end

          describe "#uprn" do
            let(:attributes) { base_attributes.merge({ field_18: "12" }) }

            it "sets to given value" do
              expect(parser.log.uprn).to eql("12")
            end
          end

          describe "#uprn_known" do
            context "when uprn specified" do
              let(:attributes) { base_attributes.merge({ field_18: "12" }) }

              it "sets to 1" do
                expect(parser.log.uprn_known).to be(1)
                expect(parser.log.uprn_confirmed).to be(1)
              end
            end

            context "when uprn blank" do
              let(:attributes) { base_attributes.merge({ field_18: "" }) }

              it "sets to 0" do
                expect(parser.log.uprn_known).to be(0)
              end
            end
          end

          describe "#address_line1" do
            let(:attributes) { base_attributes.merge({ field_19: "123 Sesame Street" }) }

            it "sets to given value" do
              expect(parser.log.address_line1).to eql("123 Sesame Street")
            end
          end

          describe "#address_line2" do
            let(:attributes) { base_attributes.merge({ field_20: "Cookie Town" }) }

            it "sets to given value" do
              expect(parser.log.address_line2).to eql("Cookie Town")
            end
          end

          describe "#town_or_city" do
            let(:attributes) { base_attributes.merge({ field_21: "London" }) }

            it "sets to given value" do
              expect(parser.log.town_or_city).to eql("London")
            end
          end

          describe "#county" do
            let(:attributes) { base_attributes.merge({ field_22: "Greater London" }) }

            it "sets to given value" do
              expect(parser.log.county).to eql("Greater London")
            end
          end
        end
      end
    end

    [
      %w[age1_known details_known_1 age1 field_41 field_49 field_50],
      %w[age2_known details_known_2 age2 field_48 field_49 field_50],
      %w[age3_known details_known_3 age3 field_54 field_55 field_56],
      %w[age4_known details_known_4 age4 field_60 field_61 field_62],
      %w[age5_known details_known_5 age5 field_66 field_67 field_68],
      %w[age6_known details_known_6 age6 field_72 field_73 field_74],
      %w[age7_known details_known_7 age7 field_78 field_79 field_80],
      %w[age8_known details_known_8 age8 field_84 field_85 field_86],
    ].each do |known, details_known, age, field, relationship, gender|
      describe "##{known} and ##{age}" do
        context "when #{field} is blank" do
          context "and person details are not given" do
            let(:attributes) { { bulk_upload:, field.to_sym => nil, field_4: 1, relationship.to_sym => nil, gender.to_sym => nil } }

            it "does not set ##{known}" do
              unless known == "age1_known"
                expect(parser.log.public_send(known)).to be_nil
              end
            end

            it "sets ##{details_known} to no" do
              unless details_known == "details_known_1"
                expect(parser.log.public_send(details_known)).to eq(1)
              end
            end

            it "sets ##{age} to nil" do
              expect(parser.log.public_send(age)).to be_nil
            end
          end

          context "and person details are given" do
            let(:attributes) { { bulk_upload:, field.to_sym => nil, field_4: 1, relationship.to_sym => "C", gender.to_sym => "X" } }

            it "does not set ##{age}" do
              parser.valid?
              expect(parser.errors[field.to_sym]).to include(/must be a number or the letter R/)
            end
          end
        end

        context "when #{field} is R" do
          let(:attributes) { { bulk_upload:, field.to_s => "R" } }

          it "sets ##{known} 1" do
            expect(parser.log.public_send(known)).to be(1)
          end

          it "sets ##{age} to nil" do
            expect(parser.log.public_send(age)).to be_nil
          end
        end

        context "when #{field} is a number" do
          let(:attributes) { { bulk_upload:, field.to_s => "50" } }

          it "sets ##{known} to 0" do
            expect(parser.log.public_send(known)).to be(0)
          end

          it "sets ##{age} to given age" do
            expect(parser.log.public_send(age)).to be(50)
          end
        end
      end
    end

    describe "#location" do
      context "when lookup is via new core id" do
        let(:attributes) { { bulk_upload:, field_5: "S#{scheme.id}", field_6: location.id, field_1: "ORG#{owning_org.id}", field_2: "ORG#{owning_org.id}" } }

        it "assigns the correct location" do
          expect(parser.log.location).to eql(location)
        end
      end
    end

    describe "#scheme" do
      context "when lookup is via new core id" do
        let(:attributes) { { bulk_upload:, field_5: "S#{scheme.id}", field_1: "ORG#{owning_org.id}", field_2: "ORG#{owning_org.id}" } }

        it "assigns the correct scheme" do
          expect(parser.log.scheme).to eql(scheme)
        end
      end
    end

    describe "#owning_organisation" do
      context "when lookup is via id prefixed with ORG" do
        let(:attributes) { { bulk_upload:, field_1: "ORG#{owning_org.id}" } }

        it "assigns the correct org" do
          expect(parser.log.owning_organisation).to eql(owning_org)
        end
      end
    end

    describe "#managing_organisation" do
      context "when lookup is via id prefixed with ORG" do
        let(:attributes) { { bulk_upload:, field_2: "ORG#{managing_org.id}" } }

        it "assigns the correct org" do
          expect(parser.log.managing_organisation).to eql(managing_org)
        end
      end
    end

    describe "#beds" do
      context "when property is a bedsit" do
        let(:attributes) { setup_section_params.merge({ field_26: 2, field_28: 2 }) }

        it "sets value to 1 even if field_28 contradicts this" do
          expect(parser.log.beds).to be(1)
        end
      end

      context "when property is not a bedsit" do
        let(:attributes) { setup_section_params.merge({ field_26: 1, field_28: 2 }) }

        it "sets value to field_28" do
          expect(parser.log.beds).to be(2)
        end
      end
    end

    describe "#cbl" do
      context "when field_127 is yes ie 1" do
        let(:attributes) { { bulk_upload:, field_127: 1 } }

        it "sets value to 1" do
          expect(parser.log.cbl).to be(1)
        end
      end

      context "when field_127 is no ie 2" do
        let(:attributes) { { bulk_upload:, field_127: 2 } }

        it "sets value to 0" do
          expect(parser.log.cbl).to be(0)
        end
      end

      context "when field_127 is not a permitted value" do
        let(:attributes) { { bulk_upload:, field_127: 3 } }

        it "adds an error" do
          parser.valid?
          expect(parser.errors[:field_127]).to include(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "was the letting made under the Choice-Based Lettings (CBL)?"))
        end
      end
    end

    describe "#chr" do
      context "when field_129 is yes ie 1" do
        let(:attributes) { { bulk_upload:, field_129: 1 } }

        it "sets value to 1" do
          expect(parser.log.chr).to be(1)
        end
      end

      context "when field_129 is no ie 2" do
        let(:attributes) { { bulk_upload:, field_129: 2 } }

        it "sets value to 0" do
          expect(parser.log.chr).to be(0)
        end
      end

      context "when field_129 is not a permitted value" do
        let(:attributes) { { bulk_upload:, field_129: 3 } }

        it "adds an error" do
          parser.valid?
          expect(parser.errors[:field_129]).to include(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "was the letting made under the Common Housing Register (CHR)?"))
        end
      end
    end

    describe "#cap" do
      context "when field_128 is yes ie 1" do
        let(:attributes) { { bulk_upload:, field_128: 1 } }

        it "sets value to 1" do
          expect(parser.log.cap).to be(1)
        end
      end

      context "when field_128 is no ie 2" do
        let(:attributes) { { bulk_upload:, field_128: 2 } }

        it "sets value to 0" do
          expect(parser.log.cap).to be(0)
        end
      end

      context "when field_128 is not a permitted value" do
        let(:attributes) { { bulk_upload:, field_128: 3 } }

        it "adds an error" do
          parser.valid?
          expect(parser.errors[:field_128]).to include(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "was the letting made under the Common Allocation Policy (CAP)?"))
        end
      end
    end

    describe "#accessible_register" do
      context "when field_130 is yes ie 1" do
        let(:attributes) { { bulk_upload:, field_130: 1 } }

        it "sets value to 1" do
          expect(parser.log.accessible_register).to be(1)
        end
      end

      context "when field_130 is no ie 2" do
        let(:attributes) { { bulk_upload:, field_130: 2 } }

        it "sets value to 0" do
          expect(parser.log.accessible_register).to be(0)
        end
      end

      context "when field_130 is not a permitted value" do
        let(:attributes) { { bulk_upload:, field_130: 3 } }

        it "adds an error" do
          parser.valid?
          expect(parser.errors[:field_130]).to include(I18n.t("validations.lettings.2027.bulk_upload.invalid_option", question: "was the letting made under the Accessible Register?"))
        end
      end
    end

    describe "#letting_allocation_unknown" do
      context "when field_127, 113, 114, 115 are no ie 2" do
        let(:attributes) { { bulk_upload:, field_127: 2, field_128: 2, field_129: 2, field_130: 2 } }

        it "sets value to 1" do
          expect(parser.log.letting_allocation_unknown).to be(1)
        end
      end

      context "when any one of field_127, 113, 114, 115 is yes ie 1" do
        let(:attributes) { { bulk_upload:, field_130: 1 } }

        it "sets value to 0" do
          expect(parser.log.letting_allocation_unknown).to be(0)
        end
      end
    end

    describe "#renewal" do
      context "when field_7 is no ie 2" do
        let(:attributes) { { bulk_upload:, field_7: 2 } }

        it "sets value to 0" do
          expect(parser.log.renewal).to eq(0)
        end
      end
    end

    describe "#sexrabN fields" do
      let(:attributes) do
        {
          bulk_upload:,
          field_42: "F",
          field_50: "M",
          field_56: "X",
          field_62: "R",
          field_68: "F",
          field_74: "M",
          field_80: "X",
          field_86: "R",
        }
      end

      it "sets value from correct mapping" do
        expect(parser.log.sexrab1).to eql("F")
        expect(parser.log.sexrab2).to eql("M")
        expect(parser.log.sexrab3).to eql("X")
        expect(parser.log.sexrab4).to eql("R")
        expect(parser.log.sexrab5).to eql("F")
        expect(parser.log.sexrab6).to eql("M")
        expect(parser.log.sexrab7).to eql("X")
        expect(parser.log.sexrab8).to eql("R")
      end
    end

    describe "#ecstatN fields" do
      let(:attributes) do
        {
          bulk_upload:,
          field_47: "1",
          field_53: "2",
          field_59: "6",
          field_65: "7",
          field_71: "8",
          field_77: "9",
          field_83: "0",
          field_89: "10",
        }
      end

      it "sets value from correct mapping", :aggregate_failures do
        expect(parser.log.ecstat1).to eq(1)
        expect(parser.log.ecstat2).to eq(2)
        expect(parser.log.ecstat3).to eq(6)
        expect(parser.log.ecstat4).to eq(7)
        expect(parser.log.ecstat5).to eq(8)
        expect(parser.log.ecstat6).to eq(9)
        expect(parser.log.ecstat7).to eq(0)
        expect(parser.log.ecstat8).to eq(10)
      end
    end

    describe "#relatN fields" do
      let(:attributes) do
        {
          bulk_upload:,
          field_49: "1",
          field_55: "2",
          field_61: "2",
          field_67: "3",
          field_73: "1",
          field_79: "2",
          field_85: "2",
        }
      end

      it "sets value from correct mapping", :aggregate_failures do
        expect(parser.log.relat2).to eq("P")
        expect(parser.log.relat3).to eq("X")
        expect(parser.log.relat4).to eq("X")
        expect(parser.log.relat5).to eq("R")
        expect(parser.log.relat6).to eq("P")
        expect(parser.log.relat7).to eq("X")
        expect(parser.log.relat8).to eq("X")
      end
    end

    describe "#net_income_known" do
      context "when 1" do
        let(:attributes) { { bulk_upload:, field_135: "1" } }

        it "sets value from correct mapping" do
          expect(parser.log.net_income_known).to eq(0)
        end
      end

      context "when 2" do
        let(:attributes) { { bulk_upload:, field_135: "2" } }

        it "sets value from correct mapping" do
          expect(parser.log.net_income_known).to eq(1)
        end
      end

      context "when 3" do
        let(:attributes) { { bulk_upload:, field_135: "3" } }

        it "sets value from correct mapping" do
          expect(parser.log.net_income_known).to eq(2)
        end
      end
    end

    describe "#unitletas" do
      let(:attributes) { { bulk_upload:, field_17: "1" } }

      it "sets value from correct mapping" do
        expect(parser.log.unitletas).to eq(1)
      end
    end

    describe "#rsnvac" do
      let(:attributes) { { bulk_upload:, field_16: "5" } }

      it "sets value from correct mapping" do
        expect(parser.log.rsnvac).to eq(5)
      end
    end

    describe "#sheltered" do
      let(:attributes) { { bulk_upload:, field_35: "1" } }

      it "sets value from correct mapping" do
        expect(parser.log.sheltered).to eq(1)
      end
    end

    describe "illness fields" do
      mapping = [
        { attribute: :illness_type_1, field: :field_109 },
        { attribute: :illness_type_2, field: :field_103 },
        { attribute: :illness_type_3, field: :field_106 },
        { attribute: :illness_type_4, field: :field_101 },
        { attribute: :illness_type_5, field: :field_102 },
        { attribute: :illness_type_6, field: :field_104 },
        { attribute: :illness_type_7, field: :field_105 },
        { attribute: :illness_type_8, field: :field_108 },
        { attribute: :illness_type_9, field: :field_107 },
        { attribute: :illness_type_10, field: :field_110 },
      ]

      mapping.each do |hash|
        describe "##{hash[:attribute]}" do
          context "when yes" do
            let(:attributes) { { bulk_upload:, hash[:field] => "1" } }

            it "sets value from correct mapping" do
              expect(parser.log.public_send(hash[:attribute])).to eq(1)
            end
          end

          context "when no" do
            let(:attributes) { { bulk_upload:, hash[:field] => "", field_4: 1 } }

            it "sets value from correct mapping" do
              expect(parser.log.public_send(hash[:attribute])).to be_nil
            end
          end
        end
      end
    end

    describe "#rent_type" do
      context "when field_11 is Key Worker Living Rent ie 8" do
        let(:attributes) { { bulk_upload:, field_11: 8 } }

        it "sets value to 7" do
          expect(parser.log.rent_type).to eq(7)
        end
      end
    end

    describe "#irproduct_other" do
      let(:attributes) { { bulk_upload:, field_11: 6, field_12: "some other product" } }

      it "sets value to given free text string" do
        expect(parser.log.irproduct_other).to eql("some other product")
      end
    end

    describe "#tenancyother" do
      let(:attributes) { { bulk_upload:, field_39: "some other tenancy" } }

      it "sets value to given free text string" do
        expect(parser.log.tenancyother).to eql("some other tenancy")
      end
    end

    describe "#tenancylength" do
      let(:attributes) { { bulk_upload:, field_40: "2" } }

      it "sets value to given free text string" do
        expect(parser.log.tenancylength).to eq(2)
      end
    end

    describe "#earnings" do
      let(:attributes) { { bulk_upload:, field_137: "104.50" } }

      it "rounds to the nearest whole pound" do
        expect(parser.log.earnings).to eq(105)
      end
    end

    describe "#reasonother" do
      context "when reason is 'Other'" do
        let(:attributes) { { bulk_upload:, field_113: "20", field_114: "some other reason" } }

        it "is set to given free text string" do
          expect(parser.log.reasonother).to eql("some other reason")
        end
      end

      context "when reason is not 'Other'" do
        let(:attributes) { { bulk_upload:, field_113: "50", field_114: "some other reason" } }

        it "is set to nil" do
          expect(parser.log.reasonother).to be_nil
        end
      end
    end

    describe "#ppcodenk" do
      let(:attributes) { { bulk_upload:, field_117: "2" } }

      it "sets correct value from mapping" do
        expect(parser.log.ppcodenk).to eq(1)
      end
    end

    describe "#household_charge" do
      context "when log is general needs" do
        let(:attributes) { { bulk_upload:, field_4: 1, field_140: "1" } }

        it "sets correct value from mapping" do
          expect(parser.log.household_charge).to be_nil
        end
      end

      context "when log is supported housing" do
        let(:attributes) { { bulk_upload:, field_4: 2, field_140: "1" } }

        it "sets correct value from mapping" do
          expect(parser.log.household_charge).to eq(1)
        end
      end
    end

    describe "#supcharg" do
      let(:attributes) { setup_section_params.merge({ field_142: "330", field_143: "0", field_144: "0", field_145: "123.45" }) }

      it "sets value given" do
        expect(parser.log.supcharg).to eq(123.45)
      end

      context "when other charges are not given" do
        let(:attributes) { setup_section_params.merge({ field_145: "123.45", field_142: nil, field_143: nil, field_144: nil }) }

        it "does not set charges values" do
          parser.log.save!
          expect(parser.log.tcharge).to be_nil
          expect(parser.log.brent).to be_nil
          expect(parser.log.supcharg).to be_nil
          expect(parser.log.pscharge).to be_nil
          expect(parser.log.scharge).to be_nil
        end

        it "adds an error to all missing charges" do
          parser.valid?
          expect(parser.errors[:field_142]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.missing_charges", sentence_fragment: "basic rent")])
          expect(parser.errors[:field_143]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.missing_charges", sentence_fragment: "service charge")])
          expect(parser.errors[:field_144]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.missing_charges", sentence_fragment: "personal service charge")])
          expect(parser.errors[:field_145]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.related_to_missing_charge")])
        end
      end

      context "when supscharg is not given" do
        let(:attributes) { setup_section_params.merge({ field_141: 1, field_142: "350.45", field_143: "0", field_144: "0", field_145: nil }) }

        it "does not set charges values" do
          parser.log.save!
          expect(parser.log.period).not_to be_nil
          expect(parser.log.tcharge).to be_nil
          expect(parser.log.brent).to be_nil
          expect(parser.log.supcharg).to be_nil
          expect(parser.log.pscharge).to be_nil
          expect(parser.log.scharge).to be_nil
        end

        it "adds an error to all charges" do
          parser.valid?
          expect(parser.errors[:field_142]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.related_to_missing_charge")])
          expect(parser.errors[:field_143]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.related_to_missing_charge")])
          expect(parser.errors[:field_144]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.related_to_missing_charge")])
          expect(parser.errors[:field_145]).to eql([I18n.t("validations.lettings.2027.bulk_upload.charges.missing_charges", sentence_fragment: "support charge")])
        end
      end
    end

    describe "#pscharge" do
      let(:attributes) { { bulk_upload:, field_142: "111.45", field_143: "0", field_144: "123.45", field_145: "0" } }

      it "sets value given" do
        expect(parser.log.pscharge).to eq(123.45)
      end
    end

    describe "#scharge" do
      let(:attributes) { { bulk_upload:, field_142: "111.45", field_143: "123.45", field_144: "0", field_145: "0" } }

      it "sets value given" do
        expect(parser.log.scharge).to eq(123.45)
      end
    end

    describe "#propcode" do
      let(:attributes) { { bulk_upload:, field_14: "abc123" } }

      it "sets value given" do
        expect(parser.log.propcode).to eq("abc123")
      end
    end

    describe "#mrcdate" do
      context "when valid" do
        let(:attributes) { { bulk_upload:, field_32: "13", field_33: "12", field_34: "22" } }

        it "sets value given" do
          expect(parser.log.mrcdate).to eq(Date.new(2022, 12, 13))
        end
      end

      context "when valid (4 digit year)" do
        let(:attributes) { { bulk_upload:, field_32: "13", field_33: "12", field_34: "2022" } }

        it "sets value given" do
          expect(parser.log.mrcdate).to eq(Date.new(2022, 12, 13))
        end
      end

      context "when invalid" do
        let(:attributes) { { bulk_upload:, field_32: "13", field_33: "13", field_34: "22" } }

        it "does not raise an error" do
          expect { parser.log.mrcdate }.not_to raise_error
        end
      end
    end

    describe "#majorrepairs" do
      context "when mrcdate given" do
        let(:attributes) { { bulk_upload:, field_32: "13", field_33: "12", field_34: "22" } }

        it "sets #majorrepairs to 1" do
          expect(parser.log.majorrepairs).to eq(1)
        end
      end

      context "when mrcdate not given" do
        let(:attributes) { { bulk_upload:, field_32: "", field_33: "", field_34: "", field_4: 1 } }

        it "sets #majorrepairs to 0" do
          expect(parser.log.majorrepairs).to eq(0)
        end
      end
    end

    describe "#voiddate" do
      context "when valid" do
        let(:attributes) { { bulk_upload:, field_29: "13", field_30: "12", field_31: "22" } }

        it "sets value given" do
          expect(parser.log.voiddate).to eq(Date.new(2022, 12, 13))
        end
      end

      context "when valid (4 digit year)" do
        let(:attributes) { { bulk_upload:, field_29: "13", field_30: "12", field_31: "2022" } }

        it "sets value given" do
          expect(parser.log.voiddate).to eq(Date.new(2022, 12, 13))
        end
      end

      context "when invalid" do
        let(:attributes) { { bulk_upload:, field_29: "13", field_30: "13", field_31: "22" } }

        it "does not raise an error" do
          expect { parser.log.voiddate }.not_to raise_error
        end
      end
    end

    describe "#startdate" do
      let(:attributes) { { bulk_upload:, field_8: now.day.to_s, field_9: now.month.to_s, field_10: now.strftime("%g") } }

      it "sets value given" do
        expect(parser.log.startdate).to eq(now)
      end
    end

    describe "#postcode_full" do
      let(:attributes) { { bulk_upload:, field_4: 1, field_23: " EC1N ", field_24: " 2TD " } }

      it "strips whitespace" do
        expect(parser.log.postcode_full).to eql("EC1N 2TD")
      end

      context "when a partial postcode is provided" do
        let(:attributes) { { bulk_upload:, field_4: 1, field_23: "EC1N", field_24: "" } }

        it "is set to the partial value" do
          expect(parser.log.postcode_full).to eql("EC1N")
        end
      end
    end

    describe "#la" do
      let(:attributes) { { bulk_upload:, field_4: 1, field_25: "E07000223" } }

      it "sets to given value" do
        expect(parser.log.la).to eql("E07000223")
      end
    end

    describe "#prevloc" do
      let(:attributes) { { bulk_upload:, field_120: "E07000223" } }

      it "sets to given value" do
        expect(parser.log.prevloc).to eql("E07000223")
      end
    end

    describe "#previous_la_known" do
      context "when known" do
        let(:attributes) { { bulk_upload:, field_120: "E07000223" } }

        it "sets to 1" do
          expect(parser.log.previous_la_known).to eq(1)
        end
      end

      context "when not known" do
        let(:attributes) { { bulk_upload:, field_120: "", field_4: 1 } }

        it "sets to 0" do
          expect(parser.log.previous_la_known).to eq(0)
        end
      end
    end

    describe "#first_time_property_let_as_social_housing" do
      context "when field_16 is 15, 16, or 17" do
        let(:attributes) { { bulk_upload:, field_16: %w[15 16 17].sample } }

        it "sets to 1" do
          expect(parser.log.first_time_property_let_as_social_housing).to eq(1)
        end
      end

      context "when field_16 is not 15, 16, or 17" do
        let(:attributes) { { bulk_upload:, field_16: "1" } }

        it "sets to 0" do
          expect(parser.log.first_time_property_let_as_social_housing).to eq(0)
        end
      end
    end

    describe "#housingneeds" do
      context "when no disabled needs" do
        let(:attributes) { { bulk_upload:, field_98: "1" } }

        it "sets to 2" do
          expect(parser.log.housingneeds).to eq(2)
        end
      end

      context "when dont know about disabled needs" do
        let(:attributes) { { bulk_upload:, field_99: "1" } }

        it "sets to 3" do
          expect(parser.log.housingneeds).to eq(3)
        end
      end

      context "when housingneeds are given" do
        let(:attributes) { { bulk_upload:, field_98: "0", field_96: "1", field_97: "1" } }

        it "sets correct housingneeds" do
          expect(parser.log.housingneeds).to eq(1)
          expect(parser.log.housingneeds_type).to eq(2)
          expect(parser.log.housingneeds_other).to eq(1)
        end
      end

      context "when housingneeds are given and field_97 is nil" do
        let(:attributes) { { bulk_upload:, field_98: nil, field_96: "1", field_97: "1" } }

        it "sets correct housingneeds" do
          expect(parser.log.housingneeds).to eq(1)
          expect(parser.log.housingneeds_type).to eq(2)
          expect(parser.log.housingneeds_other).to eq(1)
        end
      end

      context "when housingneeds are not given" do
        let(:attributes) { { bulk_upload:, field_94: nil, field_95: nil, field_96: nil, field_98: nil } }

        it "sets correct housingneeds" do
          expect(parser.log.housingneeds).to eq(1)
          expect(parser.log.housingneeds_type).to eq(3)
        end
      end

      context "when housingneeds a and b are selected" do
        let(:attributes) { { bulk_upload:, field_94: "1", field_95: "1" } }

        it "sets error on housingneeds a and b" do
          parser.valid?
          expect(parser.errors[:field_94]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds_type.only_one_option_permitted"))
          expect(parser.errors[:field_95]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds_type.only_one_option_permitted"))
          expect(parser.errors[:field_96]).to be_blank
        end
      end

      context "when housingneeds a and c are selected" do
        let(:attributes) { { bulk_upload:, field_94: "1", field_96: "1" } }

        it "sets error on housingneeds a and c" do
          parser.valid?
          expect(parser.errors[:field_94]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds_type.only_one_option_permitted"))
          expect(parser.errors[:field_96]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds_type.only_one_option_permitted"))
          expect(parser.errors[:field_95]).to be_blank
        end
      end

      context "when housingneeds b and c are selected" do
        let(:attributes) { { bulk_upload:, field_95: "1", field_96: "1" } }

        it "sets error on housingneeds b and c" do
          parser.valid?
          expect(parser.errors[:field_95]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds_type.only_one_option_permitted"))
          expect(parser.errors[:field_96]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds_type.only_one_option_permitted"))
          expect(parser.errors[:field_94]).to be_blank
        end
      end

      context "when housingneeds a and g are selected" do
        let(:attributes) { { bulk_upload:, field_94: "1", field_98: "1" } }

        it "sets error on housingneeds a and g" do
          parser.valid?
          expect(parser.errors[:field_98]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds.no_disabled_needs_conjunction"))
          expect(parser.errors[:field_94]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds.no_disabled_needs_conjunction"))
          expect(parser.errors[:field_95]).to be_blank
          expect(parser.errors[:field_96]).to be_blank
        end
      end

      context "when only housingneeds g is selected" do
        let(:attributes) { { bulk_upload:, field_94: "0", field_98: "1" } }

        it "does not add any housingneeds errors" do
          parser.valid?
          expect(parser.errors[:field_61]).to be_blank
          expect(parser.errors[:field_94]).to be_blank
          expect(parser.errors[:field_95]).to be_blank
          expect(parser.errors[:field_96]).to be_blank
        end
      end

      context "when housingneeds a and h are selected" do
        let(:attributes) { { bulk_upload:, field_94: "1", field_99: "1" } }

        it "sets error on housingneeds a and h" do
          parser.valid?
          expect(parser.errors[:field_99]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds.dont_know_disabled_needs_conjunction"))
          expect(parser.errors[:field_94]).to include(I18n.t("validations.lettings.2027.bulk_upload.housingneeds.dont_know_disabled_needs_conjunction"))
          expect(parser.errors[:field_95]).to be_blank
          expect(parser.errors[:field_96]).to be_blank
        end
      end

      context "when only housingneeds h is selected" do
        let(:attributes) { { bulk_upload:, field_94: "0", field_99: "1" } }

        it "does not add any housingneeds errors" do
          parser.valid?
          expect(parser.errors[:field_99]).to be_blank
          expect(parser.errors[:field_94]).to be_blank
          expect(parser.errors[:field_95]).to be_blank
          expect(parser.errors[:field_96]).to be_blank
        end
      end
    end

    describe "#housingneeds_type" do
      context "when field_94 is 1" do
        let(:attributes) { { bulk_upload:, field_94: "1" } }

        it "set to 0" do
          expect(parser.log.housingneeds_type).to eq(0)
        end
      end

      context "when field_95 is 1" do
        let(:attributes) { { bulk_upload:, field_95: "1" } }

        it "set to 1" do
          expect(parser.log.housingneeds_type).to eq(1)
        end
      end

      context "when field_96 is 1" do
        let(:attributes) { { bulk_upload:, field_96: "1" } }

        it "set to 2" do
          expect(parser.log.housingneeds_type).to eq(2)
        end
      end
    end

    describe "#housingneeds_other" do
      context "when field_59 is 1" do
        let(:attributes) { { bulk_upload:, field_97: "1" } }

        it "sets to 1" do
          expect(parser.log.housingneeds_other).to eq(1)
        end
      end
    end
  end

  describe "#startdate" do
    context "when year of 9 is passed to represent 2009" do
      let(:attributes) { { bulk_upload:, field_8: "1", field_9: "1", field_10: "9" } }

      it "uses the year 2009" do
        expect(parser.send(:startdate)).to eql(Date.new(2009, 1, 1))
      end
    end
  end

  describe "#spreadsheet_duplicate_hash" do
    it "returns a hash" do
      expect(parser.spreadsheet_duplicate_hash).to be_a(Hash)
    end
  end

  describe "#add_duplicate_found_in_spreadsheet_errors" do
    it "adds errors" do
      expect { parser.add_duplicate_found_in_spreadsheet_errors }.to change(parser.errors, :size)
    end
  end
end
