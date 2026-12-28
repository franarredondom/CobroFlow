class ReconcileBankMovement
  class Rejected < StandardError; end
  def self.call(movement:, actor:, invoice: nil, payment: nil)
    company = movement.company
    raise Rejected, "No tienes permiso para conciliar." unless company.memberships.find_by(user: actor)&.can_write?
    raise Rejected, "Debes elegir una factura o un pago existente." unless [invoice, payment].compact.length == 1
    movement.with_lock do
      raise Rejected, "Este abono ya fue conciliado." if movement.matched?
      selected_invoice = invoice || payment.invoice
      raise Rejected, "La factura no pertenece a esta empresa." unless selected_invoice.company_id == company.id
      # All matching / new payment / reversal paths take the invoice lock before changing payment state.
      selected_invoice.with_lock do
        if payment
          payment.reload
          raise Rejected, "No se puede conciliar un pago revertido." if payment.reversal.present?
          raise Rejected, "El monto o la referencia no coinciden." unless payment.amount_clp == movement.amount_clp && payment.reference == movement.reference
          raise Rejected, "Ese pago ya fue conciliado." if BankMovement.exists?(matched_payment_id: payment.id)
        else
          existing = Payment.joins(:invoice).left_joins(:reversal).where(invoices: { company_id: company.id },
            payment_reversals: { id: nil }).where(reference: movement.reference).exists?
          raise Rejected, "Ya existe un pago con esta referencia. Revisa y vincula el pago existente." if existing
          payment = RecordPayment.call(invoice: selected_invoice, actor: actor, attributes: {
            amount_clp: movement.amount_clp, paid_on: movement.posted_on, method: "transfer", reference: movement.reference
          })
        end
        movement.update!(matched_payment: payment)
        AuditEvent.record!(company: company, actor: actor, action: "bank.reconciled", subject: movement,
          metadata: { invoice: selected_invoice.number, payment_id: payment.id, reference: movement.reference, amount_clp: movement.amount_clp })
        payment
      end
    end
  end

  def self.unlink(movement:, actor:, reason:)
    company = movement.company
    raise Rejected, "Solo administración puede desvincular." unless company.memberships.find_by(user: actor)&.admin?
    reason = reason.to_s.strip
    raise Rejected, "Indica un motivo de entre 5 y 1000 caracteres." unless reason.length.between?(5, 1000)
    movement.with_lock do
      payment = movement.matched_payment
      raise Rejected, "El abono no está conciliado." unless payment
      payment.invoice.with_lock do
        movement.update!(matched_payment: nil)
        AuditEvent.record!(company: company, actor: actor, action: "bank.unlinked", subject: movement,
          metadata: { invoice: payment.invoice.number, payment_id: payment.id, reference: movement.reference, reason: reason })
      end
    end
  end
end
