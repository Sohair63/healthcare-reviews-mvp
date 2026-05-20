class Unit < ApplicationRecord
  belongs_to :hospital
  has_many :reviews, dependent: :nullify

  validates :name, presence: true, uniqueness: { scope: :hospital_id }
end
