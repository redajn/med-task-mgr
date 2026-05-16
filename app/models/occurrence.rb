class Occurrence < ApplicationRecord
  belongs_to :task

  enum :status, {
    pending: "pending",
    done: "done",
    cancelled: "cancelled"
  }

  validates :date, presence: true
  validates :task_id, uniqueness: { scope: :date }
end
