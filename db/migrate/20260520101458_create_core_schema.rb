class CreateCoreSchema < ActiveRecord::Migration[8.1]
  def change
    create_table :roles do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.timestamps
    end
    add_index :roles, :code, unique: true

    create_table :hospitals do |t|
      t.string :name, null: false
      t.string :city
      t.string :state
      t.timestamps
    end
    add_index :hospitals, :name

    create_table :units do |t|
      t.references :hospital, null: false, foreign_key: true
      t.string :name, null: false
      t.timestamps
    end
    add_index :units, [:hospital_id, :name], unique: true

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

    create_table :verification_submissions do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.string :reviewer_action
      t.float :confidence_score
      t.text :notes
      t.datetime :reviewed_at
      t.timestamps
    end

    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :hospital, null: false, foreign_key: true
      t.references :role, null: false, foreign_key: true
      t.references :unit, foreign_key: true
      t.integer :rating, null: false
      t.text :body
      t.timestamps
    end
    add_index :reviews, [:hospital_id, :rating]
  end
end
