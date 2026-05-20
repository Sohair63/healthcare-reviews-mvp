class Role < ApplicationRecord
  has_many :users, dependent: :restrict_with_error
  has_many :reviews, dependent: :restrict_with_error

  validates :code, :name, presence: true
  validates :code, uniqueness: true
end
