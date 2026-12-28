class Invoice < ApplicationRecord
  belongs_to :company
  belongs_to :client
  has_many :payments, dependent: :restrict_with_exception
  has_many :collection_contacts, dependent: :restrict_with_exception
  has_many :reminders, dependent: :restrict_with_exception
  normalizes :number, with: ->(value) { value.strip.upcase }
  validates :number, :issued_on, :due_on, presence: true
  validates :number, uniqueness: { scope: :company_id }
  validates :total_clp, numericality: { only_integer: true, greater_than: 0, less_than_or_equal_to: 1_000_000_000_000 }
  validate :valid_dates
  validate :client_belongs_to_company
  scope :active, -> { where(cancelled_at: nil) }

  # Monetary units are whole CLP pesos (CLP has no minor currency unit).
  def paid_clp
    if payments.loaded?
      payments.select { |payment| payment.persisted? && payment.reversal.nil? }.sum(&:amount_clp)
    else
      payments.left_joins(:reversal).where(payment_reversals: { id: nil }).sum(:amount_clp)
    end
  end
  def balance_clp = cancelled_at? ? 0 : total_clp - paid_clp
  def status(today: Date.current)
    return "cancelled" if cancelled_at?
    return "paid" if balance_clp.zero?
    return "overdue" if due_on < today
    paid_clp.positive? ? "partial" : "pending"
  end
  private
  def valid_dates
    errors.add(:due_on, "no puede ser anterior a la emisión") if issued_on && due_on && due_on < issued_on
    errors.add(:issued_on, "no puede ser futura") if issued_on && issued_on > Date.current
  end
  def client_belongs_to_company
    errors.add(:client, "no pertenece a esta empresa") if client && client.company_id != company_id
  end
end
