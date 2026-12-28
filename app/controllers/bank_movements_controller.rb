class BankMovementsController < ApplicationController
  before_action :require_write, only: [:import_form, :import_csv, :reconcile]
  before_action :require_admin, only: :unlink
  before_action :set_movement, only: [:show, :reconcile, :unlink]

  def index
    scope = current_company.bank_movements
    @unmatched_count = scope.unmatched.count
    @unmatched_total = scope.unmatched.sum(:amount_clp)
    @matched_total = scope.where.not(matched_payment_id: nil).sum(:amount_clp)
    scope = scope.unmatched if params[:status] == "pending"
    scope = scope.where.not(matched_payment_id: nil) if params[:status] == "matched"
    if params[:q].present?
      query = "%#{BankMovement.sanitize_sql_like(params[:q].to_s.strip)}%"
      scope = scope.where("reference ILIKE :q OR description ILIKE :q", q: query)
    end
    @page = [params[:page].to_i, 1].max
    @total = scope.count
    @page = [@page, [(@total / 25.0).ceil, 1].max].min
    @movements = scope.includes(matched_payment: :invoice).order(posted_on: :desc, id: :desc).offset((@page - 1) * 25).limit(25)
  end

  def show
    return if @movement.matched?
    @candidate_payments = Payment.joins(:invoice).left_joins(:reversal).where(invoices: { company_id: current_company.id },
      payment_reversals: { id: nil }, payments: { reference: @movement.reference, amount_clp: @movement.amount_clp })
      .where.not(id: BankMovement.where.not(matched_payment_id: nil).select(:matched_payment_id)).includes(:invoice)
    @candidate_invoices = current_company.invoices.active.where("issued_on <= ?", @movement.posted_on)
      .includes(:client, payments: :reversal).order(:due_on).to_a.select { |invoice| invoice.balance_clp >= @movement.amount_clp }
    @candidate_invoices.sort_by! { |invoice| [invoice.balance_clp == @movement.amount_clp ? 0 : 1, invoice.due_on] }
  end

  def import_form; end

  def import_csv
    file = params[:file]
    unless file.respond_to?(:read) && file.size <= 1.megabyte
      return redirect_to(import_form_bank_movements_path, alert: "Selecciona un CSV de hasta 1 MB.", status: :see_other)
    end
    result = ImportBankMovements.call(company: current_company, actor: current_user, contents: file.read)
    redirect_to bank_movements_path, notice: "#{result[:imported]} abonos nuevos y #{result[:skipped]} ya existentes.", status: :see_other
  rescue ImportBankMovements::InvalidFile => error
    flash.now[:alert] = error.message
    render :import_form, status: :unprocessable_entity
  end

  def reconcile
    case params[:mode]
    when "existing"
      payment = Payment.joins(:invoice).where(invoices: { company_id: current_company.id }).find(params[:payment_id])
      ReconcileBankMovement.call(movement: @movement, actor: current_user, payment: payment)
    when "new"
      invoice = current_company.invoices.find(params[:invoice_id])
      ReconcileBankMovement.call(movement: @movement, actor: current_user, invoice: invoice)
    else
      raise ReconcileBankMovement::Rejected, "Selecciona un modo de conciliación."
    end
    redirect_to @movement, notice: "Abono conciliado.", status: :see_other
  rescue ReconcileBankMovement::Rejected, ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique => error
    redirect_to @movement, alert: error.message, status: :see_other
  end

  def unlink
    ReconcileBankMovement.unlink(movement: @movement, actor: current_user, reason: params[:reason])
    redirect_to @movement, notice: "Conciliación desvinculada. El pago sigue registrado.", status: :see_other
  rescue ReconcileBankMovement::Rejected => error
    redirect_to @movement, alert: error.message, status: :see_other
  end

  private
  def set_movement = @movement = current_company.bank_movements.find(params[:id])
end
