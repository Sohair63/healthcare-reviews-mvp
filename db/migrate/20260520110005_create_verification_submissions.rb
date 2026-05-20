class CreateVerificationSubmissions < ActiveRecord::Migration[8.1]
  def change
    create_table :verification_submissions do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.string :reviewer_action
      t.float :confidence_score
      t.text :notes
      t.datetime :reviewed_at
      t.timestamps
    end
  end
end
