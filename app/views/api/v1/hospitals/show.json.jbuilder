json.extract! @hospital, :id, :name, :city, :state, :created_at
json.units(@hospital.units) { |unit| json.extract! unit, :id, :name }
json.review_count @hospital.reviews.count
json.average_rating @hospital.reviews.average(:rating)&.to_f&.round(2)
