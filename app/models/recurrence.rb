class Recurrence < ApplicationRecord
  belongs_to :task

  enum :recurrence_type, {
    daily: "daily",
    monthly: "monthly",
    specific_dates: "specific_dates",
    odd_even: "odd_even"
  }

  validates :recurrence_type, presence: true
end
