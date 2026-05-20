[
  ["RN",  "Registered Nurse"],
  ["NP",  "Nurse Practitioner"],
  ["MD",  "Physician"],
  ["PA",  "Physician Assistant"],
  ["CNA", "Certified Nursing Assistant"]
].each { |code, name| Role.find_or_create_by!(code: code) { |r| r.name = name } }

hospital = Hospital.find_or_create_by!(name: "Mercy General") do |h|
  h.city = "San Francisco"
  h.state = "CA"
end
["ICU", "ER", "Pediatrics"].each { |n| Unit.find_or_create_by!(hospital: hospital, name: n) }
