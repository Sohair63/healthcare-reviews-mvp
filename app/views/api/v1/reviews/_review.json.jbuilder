json.extract! review, :id, :rating, :body, :hospital_id, :role_id, :unit_id, :created_at
json.verified review.user.verified?
json.submitter do
  json.id review.user_id
  json.verification_status review.user.verification_status
end
