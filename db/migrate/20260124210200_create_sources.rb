class CreateSources < ActiveRecord::Migration[8.1]
  def change
    create_table :sources do |t|
      t.string :source_type, null: false
      t.string :external_id
      t.string :url
      t.string :author
      t.datetime :created_at_source
      t.json :metadata

      t.timestamps
    end

    add_index :sources, [ :source_type, :external_id ], unique: true
  end
end
