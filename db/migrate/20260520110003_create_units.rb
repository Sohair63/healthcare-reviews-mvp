class CreateUnits < ActiveRecord::Migration[8.1]
  def change
    create_table :units do |t|
      t.references :hospital, null: false, foreign_key: true
      t.string :name, null: false
      t.timestamps
    end
    add_index :units, [:hospital_id, :name], unique: true
  end
end
