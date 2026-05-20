class User < ApplicationRecord
  enum :verification_status, { pending: 0, verified: 1, rejected: 2 }, prefix: true

  belongs_to :role, optional: true
  belongs_to :hospital, optional: true
  has_many :reviews, dependent: :destroy
  has_many :verification_submissions, dependent: :destroy

  validates :email, presence: true, uniqueness: { case_sensitive: false }

  def verified?
    verification_status_verified?
  end
end
