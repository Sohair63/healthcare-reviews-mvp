class VerificationSubmission < ApplicationRecord
  enum :status, { submitted: 0, approved: 1, rejected: 2 }, prefix: true

  belongs_to :user
  has_one_attached :badge
  has_one_attached :selfie

  validates :badge, :selfie, presence: true
end
