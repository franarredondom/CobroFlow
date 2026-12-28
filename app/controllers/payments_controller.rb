class PaymentsController < ApplicationController
  before_action :require_write
  before_action :require_admin, only: :reverse
  def create
    @invoice = current_company.invoices.find(params[:invoice_id])
    RecordPayment.call(invoice: @invoice, actor: current_user, attributes: payment_params.to_h.symbolize_keys)
    redirect_to @invoice, notice: "Pago registrado correctamente.", status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    @payment = error.record
    @invoice.reload
    render "invoices/show", status: :unprocessable_entity
  rescue ActiveRecord::RecordNotUnique
    redirect_to @invoice, alert: "Ya existe un pago con esa referencia.", status: :see_other
  end
  def reverse
    @invoice = current_company.invoices.find(params[:invoice_id])
    payment = @invoice.payments.find(params[:id])
    ReversePayment.call(payment: payment, actor: current_user, reason: params[:reason])
    redirect_to @invoice, notice: "Pago revertido. Se conservó el movimiento original.", status: :see_other
  rescue ReversePayment::Rejected, ActiveRecord::RecordInvalid => error
    redirect_to @invoice, alert: error.message, status: :see_other
  end
  private
  def payment_params
    params.require(:payment).permit(:amount_clp, :paid_on, :method, :reference)
  end
end
