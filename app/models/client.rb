class Client < ApplicationRecord
  belongs_to :company
  has_many :invoices, dependent: :restrict_with_exception
  normalizes :tax_id, with: ->(value) { value.strip.upcase.delete(".") }
  validates :name, :tax_id, presence: true
  validates :tax_id, uniqueness: { scope: :company_id }
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :payment_terms_days, numericality: { only_integer: true, in: 0..180 }
end
