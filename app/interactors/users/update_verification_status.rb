module Users
  class UpdateVerificationStatus
    include Interactor

    SUBMISSION_STATUS = {
      "verified" => :approved,
      "rejected" => :rejected,
      "pending"  => :submitted
    }.freeze

    delegate :user, :status, :reviewer, :submission_id, to: :context

    def call
      unless User.verification_statuses.key?(status.to_s)
        context.fail!(error: :invalid_status)
      end

      ActiveRecord::Base.transaction do
        update_user!
        update_submission! if submission_id.present?
      end
    rescue ActiveRecord::RecordNotFound
      context.fail!(error: :submission_not_found)
    end

    private

    def update_user!
      user.update!(
        verification_status: status,
        verified_at: status.to_s == "verified" ? Time.current : nil
      )
    end

    def update_submission!
      submission = user.verification_submissions.find(submission_id)
      submission.update!(
        status: SUBMISSION_STATUS.fetch(status.to_s),
        reviewer_action: reviewer&.email,
        reviewed_at: Time.current
      )
      context.submission = submission
    end
  end
end
