require "csv"
class InvoicesController < ApplicationController
  before_action :require_write, only: [:new, :create, :import_form, :import_csv]
  before_action :require_admin, only: :cancel
  before_action :set_invoice, only: [:show, :cancel]
  def index
    scope = current_company.invoices.includes(:client, payments: :reversal).order(due_on: :asc, id: :desc)
    if params[:q].present?
      search = "%#{Invoice.sanitize_sql_like(params[:q].to_s.strip)}%"
      scope = scope.joins(:client).where("invoices.number ILIKE :q OR clients.name ILIKE :q", q: search)
    end
    @invoices = scope.to_a
    @invoices.select! { |invoice| invoice.status == params[:status] } if %w[pending partial overdue paid cancelled].include?(params[:status])
    respond_to do |format|
      format.html
      format.csv do
        data = CSV.generate(headers: true) do |csv|
          csv << ["Folio", "Cliente", "Emisión", "Vencimiento", "Total CLP", "Pagado CLP", "Saldo CLP", "Estado"]
          @invoices.each do |invoice|
            csv << [csv_safe(invoice.number), csv_safe(invoice.client.name), invoice.issued_on, invoice.due_on,
                    invoice.total_clp, invoice.paid_clp, invoice.balance_clp, helpers.status_label(invoice.status)]
          end
        end
        send_data "\uFEFF#{data}", filename: "cartera-#{Date.current}.csv", type: "text/csv; charset=utf-8"
      end
    end
  end
  def import_form; end
  def import_csv
    file = params[:file]
    unless file.respond_to?(:read) && file.size <= 1.megabyte
      redirect_to import_invoices_path, alert: "Selecciona un CSV de hasta 1 MB.", status: :see_other
      return
    end
    count = ImportInvoices.call(company: current_company, actor: current_user, contents: file.read)
    redirect_to invoices_path, notice: "#{count} facturas importadas correctamente.", status: :see_other
  rescue ImportInvoices::InvalidFile => error
    flash.now[:alert] = error.message
    render :import_form, status: :unprocessable_entity
  end
  def show
    @payment = @invoice.payments.new(paid_on: Date.current)
  end
  def new
    @invoice = current_company.invoices.new(issued_on: Date.current, due_on: Date.current + 30)
  end
  def create
    attributes = invoice_params
    @invoice = current_company.invoices.new(attributes)
    Invoice.transaction do
      @invoice.save!
      AuditEvent.record!(company: current_company, actor: current_user, action: "invoice.created", subject: @invoice,
                         metadata: { number: @invoice.number, total_clp: @invoice.total_clp })
    end
    redirect_to @invoice, notice: "Factura registrada."
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end
  def cancel
    CancelInvoice.call(invoice: @invoice, actor: current_user)
    redirect_to @invoice, notice: "Factura anulada en CobroFlow.", status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    redirect_to @invoice, alert: error.record.errors.full_messages.to_sentence, status: :see_other
  end
  private
  def set_invoice = @invoice = current_company.invoices.find(params[:id])
  def invoice_params
    params.require(:invoice).permit(:client_id, :number, :issued_on, :due_on, :total_clp, :description)
  end
  def csv_safe(value)
    value.to_s.match?(/\A[\s]*[=+\-@]/) ? "'#{value}" : value
  end
end
