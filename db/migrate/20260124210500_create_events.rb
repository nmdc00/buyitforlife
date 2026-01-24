class CreateEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :events do |t|
      t.references :brand, null: false, foreign_key: true
      t.references :product, foreign_key: true
      t.string :kind, null: false
      t.date :occurred_on
      t.text :description
      t.string :source_url
      t.integer :confidence_score

      t.timestamps
    end
  end
end
