class DashboardController < ApplicationController
  def index
    @report = ReceivablesReport.new(current_company)
    @priority = @report.overdue.sort_by { |invoice| [invoice.due_on, -invoice.balance_clp] }.first(6)
    @unmatched_count = current_company.bank_movements.unmatched.count
    @unmatched_total = current_company.bank_movements.unmatched.sum(:amount_clp)
    @promises = CollectionContact.joins(:invoice).where(invoices: { company_id: current_company.id })
      .includes(invoice: [:client, { payments: :reversal }]).order(created_at: :desc, id: :desc)
      .to_a.uniq(&:invoice_id).select { |contact| contact.outcome == "promise" && contact.invoice.balance_clp.positive? }
      .sort_by(&:promise_on).first(5)
    @upcoming = @report.due_soon.sort_by(&:due_on).first(5)
  end
end
