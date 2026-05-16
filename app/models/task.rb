class Task < ApplicationRecord
  has_one :recurrence, dependent: :destroy
  has_many :occurrences, dependent: :destroy

  validates :title, presence: true
  validates :date, presence: true
  validates :user_id, presence: true
end
