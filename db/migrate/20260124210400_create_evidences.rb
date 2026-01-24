class CreateEvidences < ActiveRecord::Migration[8.1]
  def change
    create_table :evidences do |t|
      t.references :report, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :url
      t.text :description

      t.timestamps
    end
  end
end
