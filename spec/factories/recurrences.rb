FactoryBot.define do
  factory :recurrence do
    association :task

    recurrence_type { "daily" }

    config do
      {
        interval: 1
      }
    end
  end
end
