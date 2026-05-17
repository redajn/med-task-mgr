FactoryBot.define do
  factory :task do
    title { "Test task" }
    description { "Test description" }
    date { Date.current }
    start_time { "09:00" }
    end_time { "10:00" }
    user_id { 1 }
  end
end
