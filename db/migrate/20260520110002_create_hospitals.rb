class CreateHospitals < ActiveRecord::Migration[8.1]
  def change
    create_table :hospitals do |t|
      t.string :name, null: false
      t.string :city
      t.string :state
      t.timestamps
    end
    add_index :hospitals, :name
  end
end
