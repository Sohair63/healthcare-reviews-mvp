class Hospital < ApplicationRecord
  has_many :units, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :users, dependent: :nullify

  validates :name, presence: true
end
