require "rails_helper"
require_relative "helpers"

RSpec.describe "Form Conditional Questions" do
  around do |example|
    Singleton.__init__(FormHandler)
    example.run
    Singleton.__init__(FormHandler)
  end

  include Helpers
  let(:user) { FactoryBot.create(:user) }
  let(:lettings_log) do
    FactoryBot.create(
      :lettings_log,
      :in_progress,
      assigned_to: user,
    )
  end
  let(:sales_log) do
    FactoryBot.create(
      :sales_log,
      :completed,
      assigned_to: user,
    )
  end
  let(:id) { lettings_log.id }

  before do
    sign_in user
  end

  context "with a page where some questions are only conditionally shown, depending on how you answer the first question" do
    before do
      allow(sales_log.form).to receive(:new_logs_end_date).and_return(Time.zone.today + 1.day)
      allow(lettings_log.form).to receive(:new_logs_end_date).and_return(Time.zone.today + 1.day)
    end

    it "initially hides conditional questions" do
      visit("/lettings-logs/#{id}/lead-tenant-age")
      expect(page).to have_css(".govuk-radios__conditional--hidden", visible: :all)
    end

    it "shows conditional questions if the required answer is selected and hides it again when a different answer option is selected", :js do
      visit("/lettings-logs/#{id}/lead-tenant-age")
      # Something about our styling makes the selenium webdriver think the actual radio buttons are not visible so we allow label click here
      choose("lettings-log-age1-known-0-field", allow_label_click: true)
      fill_in("lettings-log-age1-field", with: "30")
      choose("lettings-log-age1-known-1-field", allow_label_click: true)
      expect(page).not_to have_field("lettings-log-age1-field")
      choose("lettings-log-age1-known-0-field", allow_label_click: true)
      expect(page).to have_field("lettings-log-age1-field", with: "")
    end
  end

  context "when a conditional question has a saved answer", :js do
    before do
      allow(sales_log.form).to receive(:new_logs_end_date).and_return(Time.zone.today + 1.day)
      allow(lettings_log.form).to receive(:new_logs_end_date).and_return(Time.zone.today + 1.day)
    end

    it "is displayed correctly" do
      lettings_log.update!(tenancy: 3, tenancyother: "Other tenancy")
      visit("/lettings-logs/#{id}/tenancy-type")
      expect(page).to have_field("lettings-log-tenancyother-field", with: "Other tenancy")
    end

    it "gets cleared if the conditional question is hidden after editing the answer" do
      sales_log.update!(age1_known: 0, age1: 50)
      visit("/sales-logs/#{sales_log.id}/buyer-1-age")
      expect(page).to have_field("sales-log-age1-field", with: 50)

      choose("sales-log-age1-known-1-field", allow_label_click: true)
      choose("sales-log-age1-known-0-field", allow_label_click: true)
      expect(page).to have_field("sales-log-age1-field", with: "")
    end
  end

  context "when a conditional question has an error" do
    let(:lettings_log) do
      FactoryBot.create(
        :lettings_log,
        :completed,
        assigned_to: user,
      )
    end

    it "shows conditional questions if the required answer is selected and hides it again when a different answer option is selected", :js do
      visit("/lettings-logs/#{id}/lead-tenant-age")
      choose("lettings-log-age1-known-0-field", allow_label_click: true)
      fill_in("lettings-log-age1-field", with: "200")
      click_button("Save and continue")
      expect(page).not_to have_field("lettings-log-age1-field")
      expect(page).to have_field("lettings-log-age1-field-error")
      choose("lettings-log-age1-known-1-field", allow_label_click: true)
      expect(page).not_to have_field("lettings-log-age1-field")
      expect(page).not_to have_field("lettings-log-age1-field-error")
      choose("lettings-log-age1-known-0-field", allow_label_click: true)
      expect(page).not_to have_field("lettings-log-age1-field")
      expect(page).to have_field("lettings-log-age1-field-error", with: "")
    end
  end
end
