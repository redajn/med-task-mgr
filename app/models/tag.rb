class Tag < ApplicationRecord
  SYSTEM_TAGS = [
    "отчетность",
    "операции",
    "звонок"
  ].freeze

  has_many :task_tags, dependent: :destroy
  has_many :tasks, through: :task_tags

  validates :name, presence: true, uniqueness: { scope: :user_id }
  validate :prevent_reserved_names

  private

  def prevent_reserved_names
    return if system?
    return unless SYSTEM_TAGS.include?(name)

    errors.add(:name, "is reserved")
  end
end
