class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.references :brand, null: false, foreign_key: true
      t.string :name, null: false
      t.string :slug, null: false
      t.string :category
      t.text :description

      t.timestamps
    end

    add_index :products, [ :brand_id, :slug ], unique: true
  end
end
