require "rails_helper"

RSpec.describe Exports::LettingsLogExportService do
  include CollectionTimeHelper

  subject(:export_service) { described_class.new(storage_service, start_time) }

  let(:storage_service) { instance_double(Storage::S3Service) }

  let(:xml_export_file) { File.open("spec/fixtures/exports/general_needs_log_26_27.xml", "r:UTF-8") }
  let(:local_manifest_file) { File.open("spec/fixtures/exports/manifest.xml", "r:UTF-8") }

  let(:collection_year) { current_collection_start_year }
  let(:expected_zip_filename) { "core_#{collection_year}_#{collection_year + 1}_apr_mar_f0001_inc0001.zip" }
  let(:expected_data_filename) { "core_#{collection_year}_#{collection_year + 1}_apr_mar_f0001_inc0001_pt001.xml" }
  let(:expected_manifest_filename) { "manifest.xml" }
  let(:start_time) { Time.zone.local(current_collection_start_year, 5, 1) }
  let(:current_year_startdate) { Time.zone.local(current_collection_start_year, 4, 2, 10, 36, 49) }
  let(:previous_year_startdate) { Time.zone.local(previous_collection_start_year + 1, 2, 1) }
  let(:organisation) { create(:organisation, name: "MHCLG", housing_registration_no: 1234) }
  let(:user) { create(:user, email: "test1@example.com", organisation:) }

  def replace_entity_ids(lettings_log, export_template)
    export_template.sub!(/\{id\}/, (lettings_log["id"] + Exports::LettingsLogExportService::LOG_ID_OFFSET).to_s)
    export_template.sub!(/\{owning_org_id\}/, (lettings_log["owning_organisation_id"] + Exports::LettingsLogExportService::LOG_ID_OFFSET).to_s)
    export_template.sub!(/\{owning_org_name\}/, lettings_log.owning_organisation.name)
    export_template.sub!(/\{managing_org_id\}/, (lettings_log["managing_organisation_id"] + Exports::LettingsLogExportService::LOG_ID_OFFSET).to_s)
    export_template.sub!(/\{managing_org_name\}/, lettings_log.managing_organisation.name)
    export_template.sub!(/\{location_id\}/, lettings_log["location_id"].to_s) if lettings_log.needstype == 2
    export_template.sub!(/\{scheme_id\}/, lettings_log["scheme_id"].to_s) if lettings_log.needstype == 2
    export_template.sub!(/\{log_id\}/, lettings_log["id"].to_s)
  end

  def replace_record_number(export_template, record_number)
    export_template.sub!(/\{recno\}/, record_number.to_s)
  end

  # The years exported by default are the years of all the lettings forms that are available
  def exported_years
    FormHandler.instance.lettings_forms.values.map { |form| form.start_date.year }
  end

  def archive_name(year, base_number: 1, increment: 1)
    "core_#{year}_#{year + 1}_apr_mar_f#{base_number.to_s.rjust(4, '0')}_inc#{increment.to_s.rjust(4, '0')}"
  end

  def expect_export_runs_logged(archive_names_by_year)
    exported_years.each do |year|
      name = archive_names_by_year[year]
      expect(Rails.logger).to receive(:info).with("Building export run for lettings #{year}")
      if name
        expect(Rails.logger).to receive(:info).with("Creating #{name} - 1 resources")
        expect(Rails.logger).to receive(:info).with("Added #{name}_pt001.xml")
        expect(Rails.logger).to receive(:info).with("Writing #{name}.zip")
      else
        expect(Rails.logger).to receive(:info).with("Creating #{archive_name(year)} - 0 resources")
      end
    end
  end

  before do
    Timecop.freeze(start_time)
    Singleton.__init__(FormHandler)
    allow(storage_service).to receive(:write_file)
  end

  after do
    Timecop.return
    Singleton.__init__(FormHandler)
  end

  context "when exporting daily lettings logs in XML" do
    context "and no lettings logs is available for export" do
      it "returns an empty archives list" do
        expect(storage_service).not_to receive(:write_file)
        expect(export_service.export_xml_lettings_logs).to eq({})
      end
    end

    context "when one pending lettings log exists" do
      before do
        FactoryBot.create(
          :lettings_log,
          :completed,
          status: "pending",
          startdate: current_year_startdate,
        )
      end

      it "returns empty archives list for archives manifest" do
        expect(storage_service).not_to receive(:write_file)
        expect(export_service.export_xml_lettings_logs).to eq({})
      end
    end

    context "and one lettings log is available for export" do
      before do
        FactoryBot.create(:lettings_log, :completed, assigned_to: user, startdate: current_year_startdate)
      end

      it "generates a ZIP export file with the expected filename" do
        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)
        export_service.export_xml_lettings_logs
      end

      it "generates an XML export file with the expected filename within the ZIP file" do
        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
          entry = Zip::File.open_buffer(content).find_entry(expected_data_filename)
          expect(entry).not_to be_nil
          expect(entry.name).to eq(expected_data_filename)
        end
        export_service.export_xml_lettings_logs
      end

      it "generates an XML manifest file with the expected content within the ZIP file" do
        expected_content = replace_record_number(local_manifest_file.read, 1)
        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
          entry = Zip::File.open_buffer(content).find_entry(expected_manifest_filename)
          expect(entry).not_to be_nil
          expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
        end

        export_service.export_xml_lettings_logs
      end

      it "returns the list with correct archive" do
        expect(export_service.export_xml_lettings_logs).to eq({ expected_zip_filename.gsub(".zip", "") => start_time })
      end
    end

    context "and multiple lettings logs are available for export on different periods" do
      let(:previous_year) { previous_collection_start_year }
      let(:current_year) { current_collection_start_year }

      before do
        FactoryBot.create(:lettings_log, startdate: previous_year_startdate)
        FactoryBot.create(:lettings_log, startdate: Time.zone.local(current_year, 4, 1))
      end

      context "when lettings logs are across multiple quarters" do
        it "generates multiple ZIP export files with the expected filenames" do
          expect(storage_service).to receive(:write_file).with("#{archive_name(previous_year)}.zip", any_args)
          expect(storage_service).to receive(:write_file).with("#{archive_name(current_year)}.zip", any_args)
          expect_export_runs_logged({ previous_year => archive_name(previous_year), current_year => archive_name(current_year) })

          export_service.export_xml_lettings_logs
        end

        it "generates zip export files only for specified year" do
          expect(storage_service).to receive(:write_file).with("#{archive_name(current_year)}.zip", any_args)
          expect(Rails.logger).to receive(:info).with("Building export run for lettings #{current_year}")
          expect(Rails.logger).to receive(:info).with("Creating #{archive_name(current_year)} - 1 resources")
          expect(Rails.logger).to receive(:info).with("Added #{archive_name(current_year)}_pt001.xml")
          expect(Rails.logger).to receive(:info).with("Writing #{archive_name(current_year)}.zip")

          export_service.export_xml_lettings_logs(collection_year: current_year)
        end

        context "and previous full exports are different for previous years" do
          before do
            Export.new(started_at: Time.zone.yesterday, base_number: 7, increment_number: 3, collection: "lettings", year: previous_year).save!
          end

          it "generates multiple ZIP export files with different base numbers in the filenames" do
            previous_year_archive = archive_name(previous_year, base_number: 7, increment: 4)
            expect(storage_service).to receive(:write_file).with("#{previous_year_archive}.zip", any_args)
            expect(storage_service).to receive(:write_file).with("#{archive_name(current_year)}.zip", any_args)
            expect_export_runs_logged({ previous_year => previous_year_archive, current_year => archive_name(current_year) })

            export_service.export_xml_lettings_logs
          end
        end
      end
    end

    context "and multiple lettings logs are available for export on same quarter" do
      before do
        FactoryBot.create(:lettings_log, startdate: previous_year_startdate, needstype: 2)
        FactoryBot.create(:lettings_log, startdate: Time.zone.local(previous_collection_start_year + 1, 3, 20), owning_organisation: nil)
      end

      let(:collection_year) { previous_collection_start_year }

      it "generates an XML manifest file with the expected content within the ZIP file" do
        expected_content = replace_record_number(local_manifest_file.read, 2)
        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
          entry = Zip::File.open_buffer(content).find_entry(expected_manifest_filename)
          expect(entry).not_to be_nil
          expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
        end

        export_service.export_xml_lettings_logs
      end

      it "creates a logs export record in a database with correct time" do
        expect { export_service.export_xml_lettings_logs }
          .to change(Export, :count).by(exported_years.count)
        expect(Export.last.started_at).to be_within(2.seconds).of(start_time)
      end

      context "when this is the first export (full)" do
        it "returns a ZIP archive for the master manifest (existing lettings logs)" do
          expect(export_service.export_xml_lettings_logs).to eq({ expected_zip_filename.gsub(".zip", "").gsub(".zip", "") => start_time })
        end
      end

      context "and underlying data changes between getting the logs and writting the manifest" do
        before do
          FactoryBot.create(:lettings_log, startdate: previous_year_startdate)
          FactoryBot.create(:lettings_log, startdate: Time.zone.local(current_collection_start_year, 4, 1))
        end

        def remove_logs(logs)
          logs.each(&:destroy)
          file = Tempfile.new
          doc = Nokogiri::XML("<forms/>")
          doc.write_xml_to(file, encoding: "UTF-8")
          file.rewind
          file
        end

        def create_fake_maifest
          file = Tempfile.new
          doc = Nokogiri::XML("<forms/>")
          doc.write_xml_to(file, encoding: "UTF-8")
          file.rewind
          file
        end

        it "maintains the same record number" do
          # rubocop:disable RSpec/SubjectStub
          allow(export_service).to receive(:build_export_xml) do |logs|
            remove_logs(logs)
          end
          allow(export_service).to receive(:build_manifest_xml) do
            create_fake_maifest
          end

          expect(export_service).to receive(:build_manifest_xml).with(1)
          # rubocop:enable RSpec/SubjectStub
          export_service.export_xml_lettings_logs
        end
      end

      context "when this is a second export (partial)" do
        before do
          Export.new(started_at: start_time + 1.month, collection: "lettings", year: previous_collection_start_year).save!
        end

        it "does not add any entry for the master manifest (no lettings logs)" do
          expect(storage_service).not_to receive(:write_file)
          expect(export_service.export_xml_lettings_logs).to eq({})
        end
      end
    end

    context "and a previous export has run the same day having lettings logs" do
      let(:collection_year) { previous_collection_start_year }

      before do
        FactoryBot.create(:lettings_log, startdate: previous_year_startdate)
        export_service.export_xml_lettings_logs
      end

      context "and we trigger another full update" do
        it "increments the base number" do
          export_service.export_xml_lettings_logs(full_update: true)
          expect(Export.last.base_number).to eq(2)
        end

        it "resets the increment number" do
          export_service.export_xml_lettings_logs(full_update: true)
          expect(Export.last.increment_number).to eq(1)
        end

        it "returns a correct archives list for manifest file" do
          expect(export_service.export_xml_lettings_logs(full_update: true)).to eq({ archive_name(previous_collection_start_year, base_number: 2) => start_time })
        end

        it "generates a ZIP export file with the expected filename" do
          expect(storage_service).to receive(:write_file).with("#{archive_name(previous_collection_start_year, base_number: 2)}.zip", any_args)
          export_service.export_xml_lettings_logs(full_update: true)
        end
      end
    end

    context "and a previous export has run having no lettings logs" do
      before { export_service.export_xml_lettings_logs }

      it "doesn't increment the manifest number by 1" do
        export_service.export_xml_lettings_logs

        expect(Export.last.increment_number).to eq(1)
      end
    end

    context "and a log has been migrated since the previous partial export" do
      let(:collection_year) { previous_collection_start_year }

      before do
        FactoryBot.create(:lettings_log, startdate: previous_year_startdate, updated_at: start_time - 4.days, values_updated_at: start_time - 2.days)
        FactoryBot.create(:lettings_log, startdate: previous_year_startdate, updated_at: start_time - 4.days, values_updated_at: start_time - 2.days)
        Export.create!(started_at: start_time - 3.days, base_number: 1, increment_number: 1)
      end

      it "generates an XML manifest file with the expected content within the ZIP file" do
        expected_content = replace_record_number(local_manifest_file.read, 2)
        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
          entry = Zip::File.open_buffer(content).find_entry(expected_manifest_filename)
          expect(entry).not_to be_nil
          expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
        end

        expect(export_service.export_xml_lettings_logs).to eq({ expected_zip_filename.gsub(".zip", "") => start_time })
      end
    end

    context "with 24/25 collection period", metadata: { year: 24 } do
      let(:start_time) { Time.zone.local(2024, 4, 3) }

      before do
        Timecop.freeze(start_time)
        Singleton.__init__(FormHandler)
      end

      after do
        Timecop.unfreeze
        Singleton.__init__(FormHandler)
      end

      context "and one lettings log is available for export" do
        let!(:lettings_log) { FactoryBot.create(:lettings_log, :completed, assigned_to: user, age1: 35, sex1: "F", sexrab1: nil, age2: 32, sex2: "M", sexrab2: nil, ppostcode_full: "A1 1AA", nationality_all_group: 13, propcode: "123", postcode_full: "SE2 6RT", tenancycode: "BZ737", startdate: Time.zone.local(2024, 4, 2, 10, 36, 49), voiddate: Time.zone.local(2021, 11, 3), mrcdate: Time.zone.local(2022, 5, 5, 10, 36, 49), tenancylength: 5, underoccupation_benefitcap: 4, creation_method: 2, bulk_upload_id: 1, address_line1_as_entered: "address line 1 as entered", address_line2_as_entered: "address line 2 as entered", town_or_city_as_entered: "town or city as entered", county_as_entered: "county as entered", postcode_full_as_entered: "AB1 2CD", la_as_entered: "la as entered", manual_address_entry_selected: false, uprn: "1", uprn_known: 1) }
        let(:expected_zip_filename) { "core_2024_2025_apr_mar_f0001_inc0001.zip" }
        let(:expected_data_filename) { "core_2024_2025_apr_mar_f0001_inc0001_pt001.xml" }
        let(:xml_export_file) { File.open("spec/fixtures/exports/general_needs_log_24_25.xml", "r:UTF-8") }

        it "generates an XML export file with the expected content within the ZIP file" do
          expected_content = replace_entity_ids(lettings_log, xml_export_file.read)
          expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
            entry = Zip::File.open_buffer(content).find_entry(expected_data_filename)
            expect(entry).not_to be_nil
            expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
          end

          export_service.export_xml_lettings_logs
        end
      end
    end

    context "with 25/26 collection period", metadata: { year: 25 } do
      let(:start_time) { Time.zone.local(2025, 4, 3) }

      before do
        Timecop.freeze(start_time)
        Singleton.__init__(FormHandler)
      end

      after do
        Timecop.unfreeze
        Singleton.__init__(FormHandler)
      end

      context "and one lettings log is available for export" do
        let!(:lettings_log) { FactoryBot.create(:lettings_log, :completed, startdate: Time.zone.local(2025, 4, 3), assigned_to: user, age1: 35, sex1: "F", sexrab1: nil, age2: 32, sex2: "M", sexrab2: nil, ppostcode_full: "A1 1AA", nationality_all_group: 13, propcode: "123", postcode_full: "SE2 6RT", tenancycode: "BZ737", voiddate: Time.zone.local(2021, 11, 3), mrcdate: Time.zone.local(2022, 5, 5, 10, 36, 49), tenancylength: 5, underoccupation_benefitcap: 4, creation_method: 2, bulk_upload_id: 1, address_line1_as_entered: "address line 1 as entered", address_line2_as_entered: "address line 2 as entered", town_or_city_as_entered: "town or city as entered", county_as_entered: "county as entered", postcode_full_as_entered: "AB1 2CD", la_as_entered: "la as entered", manual_address_entry_selected: false, uprn: "1", uprn_known: 1) }
        let(:expected_zip_filename) { "core_2025_2026_apr_mar_f0001_inc0001.zip" }
        let(:expected_data_filename) { "core_2025_2026_apr_mar_f0001_inc0001_pt001.xml" }
        let(:xml_export_file) { File.open("spec/fixtures/exports/general_needs_log_25_26.xml", "r:UTF-8") }

        it "generates an XML export file with the expected content within the ZIP file" do
          expected_content = replace_entity_ids(lettings_log, xml_export_file.read)
          expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
            entry = Zip::File.open_buffer(content).find_entry(expected_data_filename)
            expect(entry).not_to be_nil
            expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
          end

          export_service.export_xml_lettings_logs
        end
      end
    end

    context "with 26/27 collection period", metadata: { year: 26 } do
      let(:start_time) { Time.zone.local(2026, 4, 3) }

      before do
        Timecop.freeze(start_time)
        Singleton.__init__(FormHandler)
      end

      after do
        Timecop.unfreeze
        Singleton.__init__(FormHandler)
      end

      context "and one lettings log is available for export" do
        let(:log_attributes) do
          {
            startdate: Time.zone.local(2026, 4, 3),
            assigned_to: user,
            age1: 35,
            sexrab1: "F",
            sex1: nil,
            age2: 32,
            sexrab2: "M",
            sex2: nil,
            ppostcode_full: "A1 1AA",
            nationality_all_group: 13,
            propcode: "123",
            postcode_full: "SE2 6RT",
            tenancycode: "BZ737",
            voiddate: Time.zone.local(2021, 11, 3),
            mrcdate: Time.zone.local(2022, 5, 5, 10, 36, 49),
            tenancylength: 5,
            underoccupation_benefitcap: 4,
            creation_method: 2,
            bulk_upload_id: 1,
            address_line1_as_entered: "address line 1 as entered",
            address_line2_as_entered: "address line 2 as entered",
            town_or_city_as_entered: "town or city as entered",
            county_as_entered: "county as entered",
            postcode_full_as_entered: "AB1 2CD",
            la_as_entered: "la as entered",
            manual_address_entry_selected: false,
            uprn: "1",
            uprn_known: 1,
            gender_description2: "Non-binary",
          }
        end
        let!(:lettings_log) { FactoryBot.create(:lettings_log, :completed, **log_attributes) }
        let(:expected_zip_filename) { "core_2026_2027_apr_mar_f0001_inc0001.zip" }
        let(:expected_data_filename) { "core_2026_2027_apr_mar_f0001_inc0001_pt001.xml" }
        let(:xml_export_file) { File.open("spec/fixtures/exports/general_needs_log_26_27.xml", "r:UTF-8") }

        it "generates an XML export file with the expected content within the ZIP file" do
          expected_content = replace_entity_ids(lettings_log, xml_export_file.read)
          expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
            entry = Zip::File.open_buffer(content).find_entry(expected_data_filename)
            expect(entry).not_to be_nil
            expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
          end

          export_service.export_xml_lettings_logs(collection_year: 2026)
        end

        context "and the log has unknown details for another household member" do
          let!(:lettings_log) { FactoryBot.create(:lettings_log, :completed, **log_attributes, details_known_2: 1) }

          def replace_person_details(export_file)
            export_file.sub!("<age2>32</age2>", "<age2>-9</age2>")
            export_file.sub!("<ecstat2>6</ecstat2>", "<ecstat2>10</ecstat2>")
            export_file.sub!("<sexrab2>M</sexrab2>", "<sexrab2>R</sexrab2>")
            export_file.sub!("<gender_same_as_sex2>2</gender_same_as_sex2>", "<gender_same_as_sex2/>")
            export_file.sub!("<gender_description2>Non-binary</gender_description2>", "<gender_description2/>")
            export_file.sub!("<relat2>P</relat2>", "<relat2>R</relat2>")
            export_file.sub!("<refused>0</refused>", "<refused>1</refused>")
            export_file.sub!("<hhtype>4</hhtype>", "<hhtype>3</hhtype>")
            export_file.sub!("<totadult>2</totadult>", "<totadult>1</totadult>")
          end

          it "generates an XML export file with the expected content within the ZIP file" do
            expected_content = replace_entity_ids(lettings_log, xml_export_file.read)
            expected_content = replace_person_details(expected_content)
            expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
              entry = Zip::File.open_buffer(content).find_entry(expected_data_filename)
              expect(entry).not_to be_nil
              expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
            end

            export_service.export_xml_lettings_logs(collection_year: 2026)
          end
        end

        context "and the log has a duplicate reference" do
          let!(:lettings_log) { FactoryBot.create(:lettings_log, :completed, **log_attributes, duplicate_set_id: 123) }

          def replace_duplicate_set_id(export_file)
            export_file.sub!("<duplicate_set_id/>", "<duplicate_set_id>123</duplicate_set_id>")
          end

          it "generates an XML export file with the expected content within the ZIP file" do
            expected_content = replace_entity_ids(lettings_log, xml_export_file.read)
            expected_content = replace_duplicate_set_id(expected_content)
            expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
              entry = Zip::File.open_buffer(content).find_entry(expected_data_filename)
              expect(entry).not_to be_nil
              expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
            end

            export_service.export_xml_lettings_logs(collection_year: 2026)
          end
        end
      end
    end

    context "and one lettings log has not been updated in the time range" do
      let(:expected_zip_filename) { "core_#{current_collection_start_year}_#{current_collection_end_year}_apr_mar_f0001_inc0001.zip" }
      let(:start_time) { current_collection_start_date }
      let!(:owning_organisation) { create(:organisation, name: "MHCLG owning", housing_registration_no: 1234) }
      let!(:managing_organisation) { create(:organisation, name: "MHCLG managing", housing_registration_no: 1234) }
      let!(:created_by_user) { create(:user, email: "test-created-by@example.com", organisation: managing_organisation) }
      let!(:updated_by_user) { create(:user, email: "test-updated-by@example.com", organisation: managing_organisation) }
      let!(:assigned_to_user) { create(:user, email: "test-assigned-to@example.com", organisation: managing_organisation) }
      let!(:lettings_log) { create(:lettings_log, :completed, startdate: current_collection_start_date, created_by: created_by_user, updated_by: updated_by_user, assigned_to: assigned_to_user, owning_organisation:, managing_organisation:) }

      before do
        # touch all the related records to ensure their updated_at value is outside the export range
        Timecop.freeze(start_time + 1.month)
        owning_organisation.touch
        managing_organisation.touch
        created_by_user.touch
        updated_by_user.touch
        assigned_to_user.touch
        lettings_log.touch
        Timecop.freeze(start_time)
      end

      it "does not export the lettings log" do
        expect(storage_service).not_to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end

      it "does export the lettings log if created_by_user is updated" do
        created_by_user.touch

        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end

      it "does export the lettings log if updated_by_user is updated" do
        updated_by_user.touch

        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end

      it "does export the lettings log if assigned_to_user is updated" do
        assigned_to_user.touch

        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end

      it "does export the lettings log if owning_organisation is updated" do
        owning_organisation.touch

        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end

      it "does export the lettings log if managing_organisation is updated" do
        managing_organisation.touch

        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end

      it "does export the lettings log if owning_organisation name change is created" do
        create(:organisation_name_change, organisation: owning_organisation)

        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end

      it "does export the lettings log if managing_organisation name change is created" do
        create(:organisation_name_change, organisation: managing_organisation)

        expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args)

        export_service.export_xml_lettings_logs(collection_year: current_collection_start_year)
      end
    end
  end

  context "when exporting a supported housing lettings logs in XML with 26/27 collection period", metadata: { year: 26 } do
    let(:start_time) { Time.zone.local(2026, 4, 3) }
    let(:expected_zip_filename) { "core_2026_2027_apr_mar_f0001_inc0001.zip" }
    let(:expected_data_filename) { "core_2026_2027_apr_mar_f0001_inc0001_pt001.xml" }
    let(:export_file) { File.open("spec/fixtures/exports/supported_housing_logs_26_27.xml", "r:UTF-8") }
    let(:organisation) { FactoryBot.create(:organisation, name: "MHCLG", provider_type: "LA", housing_registration_no: 1234) }
    let(:user) { FactoryBot.create(:user, organisation:, email: "fake@email.com") }
    let(:other_user) { FactoryBot.create(:user, organisation:, email: "other@email.com") }
    let(:scheme) { FactoryBot.create(:scheme, :export, owning_organisation: organisation) }
    let(:location) { FactoryBot.create(:location, :export, scheme:, startdate: Time.zone.local(2021, 4, 1), old_id: "1a") }

    let(:lettings_log) { FactoryBot.create(:lettings_log, :completed, :export, :sh, scheme:, location:, assigned_to: user, updated_by: other_user, owning_organisation: organisation, age1: 35, sexrab1: "F", sex1: nil, age2: 32, sexrab2: "M", sex2: nil, gender_description2: "Non-binary", startdate: Time.zone.local(2026, 4, 3), voiddate: Time.zone.local(2025, 5, 5), mrcdate: Time.zone.local(2025, 11, 3, 10, 36, 49), underoccupation_benefitcap: 4, sheltered: 2) }

    before do
      lettings_log.postcode_full = nil
      lettings_log.la = nil
      lettings_log.save!(validate: false)
      FactoryBot.create(:location, scheme:, startdate: Time.zone.local(2021, 4, 1), units: nil)
    end

    it "generates an XML export file with the expected content" do
      expected_content = replace_entity_ids(lettings_log, export_file.read)
      expect(storage_service).to receive(:write_file).with(expected_zip_filename, any_args) do |_, content|
        entry = Zip::File.open_buffer(content).find_entry(expected_data_filename)
        expect(entry).not_to be_nil
        expect(entry.get_input_stream.read).to have_same_xml_contents_as(expected_content)
      end
      export_service.export_xml_lettings_logs(full_update: true, collection_year: 2026)
    end
  end
end
