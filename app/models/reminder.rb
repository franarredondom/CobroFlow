class Reminder < ApplicationRecord
  belongs_to :invoice
  validates :scheduled_on, presence: true
  validates :kind, inclusion: { in: ["overdue"] }
end
