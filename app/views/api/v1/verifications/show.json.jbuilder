json.extract! @submission, :id, :status, :user_id, :created_at
json.badge_url url_for(@submission.badge)
json.selfie_url url_for(@submission.selfie)
