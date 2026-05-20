class Review < ApplicationRecord
  RATING_RANGE = 1..5

  belongs_to :user
  belongs_to :hospital
  belongs_to :role
  belongs_to :unit, optional: true

  validates :rating, presence: true,
    numericality: { only_integer: true, in: RATING_RANGE }
  validates :body, length: { maximum: 5_000 }, allow_blank: true

  validate :unit_matches_hospital

  scope :recent, -> { order(created_at: :desc) }

  private

  def unit_matches_hospital
    return if unit.blank?
    errors.add(:unit, :hospital_mismatch) if unit.hospital_id != hospital_id
  end
end
