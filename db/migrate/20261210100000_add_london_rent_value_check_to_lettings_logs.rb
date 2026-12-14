class AddLondonRentValueCheckToLettingsLogs < ActiveRecord::Migration[7.2]
  def change
    add_column :lettings_logs, :london_rent_value_check, :integer
  end
end
