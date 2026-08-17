class CreateProperties < ActiveRecord::Migration[7.1]
  def change
    create_table :properties do |t|
      t.string :title, null: false
      t.text :description, null: false
      t.decimal :price, precision: 12, scale: 2, null: false
      t.integer :bedrooms, default: 0, null: false
      t.integer :bathrooms, default: 0, null: false
      t.float :area, null: false

      t.string :address_street, null: false
      t.string :address_number
      t.string :address_neighborhood, null: false
      t.string :address_city, null: false
      t.string :address_state, null: false
      t.string :address_zip_code, null: false

      t.integer :status, default: 0, null: false
      t.integer :property_type, default: 0, null: false

      t.float :latitude
      t.float :longitude
      t.references :broker, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :properties, :status
    add_index :properties, :property_type
    add_index :properties, :price
  end
end
