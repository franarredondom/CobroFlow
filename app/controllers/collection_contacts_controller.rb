class CollectionContactsController < ApplicationController
  before_action :require_write
  def create
    invoice = current_company.invoices.find(params[:invoice_id])
    RecordCollectionContact.call(invoice: invoice, actor: current_user,
      attributes: params.require(:collection_contact).permit(:channel, :outcome, :notes, :promise_on, :promise_clp).to_h.symbolize_keys)
    redirect_to invoice, notice: "Gestión registrada.", status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    redirect_to invoice, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end
end
