class BankMovement < ApplicationRecord
  belongs_to :company
  belongs_to :matched_payment, class_name: "Payment", optional: true
  normalizes :reference, with: ->(value) { value.strip.upcase }
  validates :reference, :posted_on, presence: true
  validates :reference, length: { maximum: 120 }, uniqueness: { scope: :company_id }
  validates :description, length: { maximum: 500 }
  validates :amount_clp, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 1_000_000_000_000 }
  validate :date_valid
  validate :match_valid
  scope :unmatched, -> { where(matched_payment_id: nil) }
  def matched? = matched_payment_id.present?

  private
  def date_valid
    errors.add(:posted_on, "no puede ser futura") if posted_on && posted_on > Date.current
  end
  def match_valid
    return unless matched_payment
    errors.add(:matched_payment, "no pertenece a la empresa") if matched_payment.invoice.company_id != company_id
    errors.add(:matched_payment, "no coincide con el importe del abono") if matched_payment.amount_clp != amount_clp
    errors.add(:matched_payment, "está revertido") if matched_payment.reversal.present?
  end
end
