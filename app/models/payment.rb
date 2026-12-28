class Payment < ApplicationRecord
  has_one :reversal, class_name: "PaymentReversal", dependent: :restrict_with_exception
  has_one :bank_movement, foreign_key: :matched_payment_id, dependent: :restrict_with_exception
  belongs_to :invoice
  belongs_to :recorded_by, class_name: "User"
  normalizes :reference, with: ->(value) { value.strip.upcase }
  validates :amount_clp, numericality: { only_integer: true, greater_than: 0 }
  validates :paid_on, :reference, presence: true
  validates :reference, uniqueness: { scope: :invoice_id }
  validates :method, inclusion: { in: %w[transfer cash other] }
  validate :valid_payment_date
  private
  def valid_payment_date
    return unless paid_on
    errors.add(:paid_on, "no puede ser futura") if paid_on > Date.current
    errors.add(:paid_on, "no puede ser anterior a la factura") if invoice&.issued_on && paid_on < invoice.issued_on
  end
end
