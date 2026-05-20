class CreateReviews < ActiveRecord::Migration[8.1]
  def change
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
