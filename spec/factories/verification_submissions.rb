FactoryBot.define do
  factory :verification_submission do
    user
    notes { FFaker::Lorem.sentence }

    after(:build) do |submission|
      submission.badge.attach(
        io: StringIO.new("badge"), filename: "badge.png", content_type: "image/png"
      )
      submission.selfie.attach(
        io: StringIO.new("selfie"), filename: "selfie.png", content_type: "image/png"
      )
    end
  end
end
