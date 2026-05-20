require "rails_helper"

RSpec.describe Users::UpdateVerificationStatus do
  let(:reviewer) { create(:user, :verified) }
  let(:user) { create(:user) }

  it "verifies the user and stamps verified_at" do
    result = described_class.call(user: user, status: "verified", reviewer: reviewer)
    expect(result).to be_success
    expect(user.reload).to be_verified
    expect(user.verified_at).to be_present
  end

  it "rejects an invalid status" do
    result = described_class.call(user: user, status: "frozen", reviewer: reviewer)
    expect(result).to be_failure
    expect(result.error).to eq(:invalid_status)
  end

  it "updates the linked submission when given a submission_id" do
    submission = create(:verification_submission, user: user)
    result = described_class.call(
      user: user, status: "verified", reviewer: reviewer, submission_id: submission.id
    )
    expect(result).to be_success
    expect(submission.reload.status).to eq("approved")
    expect(submission.reviewer_action).to eq(reviewer.email)
  end

  it "rolls back when the submission is missing" do
    expect {
      described_class.call(user: user, status: "verified", reviewer: reviewer, submission_id: 99_999)
    }.not_to change { user.reload.verification_status }
  end
end
