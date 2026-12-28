class RecordPayment
  def self.call(invoice:, actor:, attributes:)
    invoice.with_lock do
      payment = invoice.payments.build(attributes.merge(recorded_by: actor))
      if invoice.cancelled_at?
        payment.errors.add(:base, "No se puede pagar una factura anulada.")
        raise ActiveRecord::RecordInvalid.new(payment)
      end
      unless payment.valid?
        raise ActiveRecord::RecordInvalid.new(payment)
      end
      if payment.amount_clp > invoice.balance_clp
        payment.errors.add(:amount_clp, "supera el saldo pendiente")
        raise ActiveRecord::RecordInvalid.new(payment)
      end
      payment.save!
      AuditEvent.record!(company: invoice.company, actor: actor, action: "payment.recorded", subject: payment,
                         metadata: { invoice: invoice.number, amount_clp: payment.amount_clp })
      payment
    end
  end
end
