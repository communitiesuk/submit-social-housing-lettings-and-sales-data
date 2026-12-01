require "rails_helper"
require_relative "helpers"
require_relative "../../request_helper"

RSpec.describe "Checkboxes" do
  include Helpers
  let(:user) { FactoryBot.create(:user) }
  let(:lettings_log) do
    FactoryBot.create(
      :lettings_log,
      :in_progress,
      assigned_to: user,
    )
  end
  let(:id) { lettings_log.id }

  around do |example|
    Singleton.__init__(FormHandler)
    example.run
    Singleton.__init__(FormHandler)
  end

  before do
    allow(lettings_log.form).to receive(:new_logs_end_date).and_return(Time.zone.today + 1.day)
    RequestHelper.stub_http_requests
    sign_in user
  end

  context "when exclusive checkbox is selected", :js do
    it "deselects all other checkboxes" do
      visit("/lettings-logs/#{id}/allocation-system")
      page.check("lettings-log-letting-allocation-cbl-field", allow_label_click: true)
      click_button("Save and continue")

      lettings_log.reload
      expect(lettings_log["cbl"]).to eq(1)

      visit("/lettings-logs/#{id}/allocation-system")
      page.check("lettings-log-letting-allocation-letting-allocation-unknown-field", allow_label_click: true)
      click_button("Save and continue")

      lettings_log.reload
      expect(lettings_log["cbl"]).to eq(0)
      expect(lettings_log["letting_allocation_unknown"]).to eq(1)
    end
  end

  context "when a checkbox question is submitted with invalid answers" do
    before do
      lettings_log.illness = 1
      lettings_log.save!(validate: false)
      # The page is only routed to when illness is 1, which is also what makes the condition effects valid,
      # so force the validation to fail to check that errors are displayed and the selections persisted
      allow_any_instance_of(LettingsLogValidator).to receive(:household_no_illness?).and_return(true) # rubocop:disable RSpec/AnyInstance
    end

    it "shows an error summary" do
      visit("/lettings-logs/#{id}/health-condition-effects")
      page.check("lettings-log-condition-effects-illness-type-1-field")
      page.check("lettings-log-condition-effects-illness-type-2-field")
      click_button("Save and continue")
      expect(page).to have_title("Error")
    end

    it "persists the original selections" do
      visit("/lettings-logs/#{id}/health-condition-effects")
      page.check("lettings-log-condition-effects-illness-type-1-field")
      page.check("lettings-log-condition-effects-illness-type-2-field")
      click_button("Save and continue")
      expect(page).to have_checked_field("lettings-log-condition-effects-illness-type-2-field")
    end
  end
end
