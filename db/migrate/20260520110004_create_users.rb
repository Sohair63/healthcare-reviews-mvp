class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :name
      t.references :role, foreign_key: true
      t.references :hospital, foreign_key: true
      t.integer :verification_status, null: false, default: 0
      t.datetime :verified_at
      t.timestamps
    end
    add_index :users, :email, unique: true
  end
end
