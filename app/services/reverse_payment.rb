class ReversePayment
  class Rejected < StandardError; end
  def self.call(payment:, actor:, reason:)
    invoice = payment.invoice
    invoice.with_lock do
      membership = invoice.company.memberships.find_by(user: actor)
      raise Rejected, "Solo un administrador puede revertir pagos." unless membership&.admin?
      payment.reload
      raise Rejected, "El pago ya está revertido." if payment.reversal.present?
      if BankMovement.exists?(matched_payment_id: payment.id)
        raise Rejected, "Desvincula primero el movimiento conciliado desde Conciliación."
      end
      reversal = PaymentReversal.create!(payment: payment, recorded_by: actor, reason: reason.to_s.strip)
      AuditEvent.record!(company: invoice.company, actor: actor, action: "payment.reversed", subject: reversal,
        metadata: { invoice: invoice.number, amount_clp: payment.amount_clp, payment_id: payment.id, reason: reversal.reason })
      reversal
    end
  end
end
