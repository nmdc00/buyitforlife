class CreateReports < ActiveRecord::Migration[8.1]
  def change
    create_table :reports do |t|
      t.references :brand, null: false, foreign_key: true
      t.references :product, foreign_key: true
      t.references :source, foreign_key: true
      t.string :title
      t.text :body_excerpt
      t.string :permalink
      t.datetime :reported_at
      t.date :purchase_date
      t.date :failure_date
      t.integer :confidence_score
      t.string :status
      t.json :raw_data

      t.timestamps
    end

    add_index :reports, :reported_at
    add_index :reports, [ :brand_id, :product_id, :reported_at ]
  end
end
