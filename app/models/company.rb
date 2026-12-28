class Company < ApplicationRecord
  has_many :memberships, dependent: :restrict_with_exception
  has_many :users, through: :memberships
  has_many :bank_movements, dependent: :restrict_with_exception
  has_many :clients, dependent: :restrict_with_exception
  has_many :invoices, dependent: :restrict_with_exception
  has_many :reminders, through: :invoices
  has_many :audit_events, dependent: :restrict_with_exception
  validates :name, :tax_id, presence: true
  validates :tax_id, uniqueness: true
end
