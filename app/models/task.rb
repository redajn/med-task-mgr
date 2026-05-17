class Task < ApplicationRecord
  has_one :recurrence, dependent: :destroy
  has_many :occurrences, dependent: :destroy

  has_many :task_tags, dependent: :destroy
  has_many :tags, through: :task_tags

  validates :title, presence: true
  validates :date, presence: true
  validates :user_id, presence: true
end
