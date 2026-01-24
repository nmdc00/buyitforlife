class AddCountryToReports < ActiveRecord::Migration[8.1]
  def change
    add_column :reports, :country, :string
    add_index :reports, :country
  end
end
