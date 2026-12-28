class CollectionContact < ApplicationRecord
  belongs_to :invoice
  belongs_to :recorded_by, class_name: "User"
  validates :channel, inclusion: { in: %w[phone email other] }
  validates :outcome, inclusion: { in: %w[contacted no_response promise dispute] }
  validates :notes, presence: true, length: { maximum: 2000 }
  validates :promise_clp, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validate :promise_details

  private
  def promise_details
    if outcome == "promise"
      errors.add(:promise_on, "debe indicarse") unless promise_on
      errors.add(:promise_on, "no puede ser anterior a hoy") if promise_on && promise_on < Date.current
      errors.add(:promise_clp, "debe indicarse") unless promise_clp
      if promise_clp && invoice && promise_clp > invoice.balance_clp
        errors.add(:promise_clp, "supera el saldo pendiente")
      end
    elsif promise_clp || promise_on
      errors.add(:base, "Indica un compromiso solo si seleccionas ese resultado.")
    end
  end
end
