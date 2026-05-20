module Verifications
  class Create
    include Interactor

    delegate :user, :badge, :selfie, :notes, to: :context

    def call
      ActiveRecord::Base.transaction do
        submission = user.verification_submissions.new(notes: notes)
        submission.badge.attach(badge)
        submission.selfie.attach(selfie)
        submission.save!
        context.submission = submission
      end
    end
  end
end
