class ClientsController < ApplicationController
  before_action :require_write, except: :index
  before_action :set_client, only: [:edit, :update]
  def index
    @clients = current_company.clients.order(:name)
    if params[:q].present?
      search = "%#{Client.sanitize_sql_like(params[:q].to_s.strip)}%"
      @clients = @clients.where("name ILIKE :q OR tax_id ILIKE :q", q: search)
    end
  end
  def new
    @client = current_company.clients.new
  end
  def create
    @client = current_company.clients.new(client_params)
    Client.transaction do
      @client.save!
      AuditEvent.record!(company: current_company, actor: current_user, action: "client.created", subject: @client)
    end
    redirect_to clients_path, notice: "Cliente registrado."
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_entity
  end
  def edit; end
  def update
    Client.transaction do
      @client.update!(client_params)
      AuditEvent.record!(company: current_company, actor: current_user, action: "client.updated", subject: @client)
    end
    redirect_to clients_path, notice: "Cliente actualizado."
  rescue ActiveRecord::RecordInvalid
    render :edit, status: :unprocessable_entity
  end
  private
  def set_client = @client = current_company.clients.find(params[:id])
  def client_params
    params.require(:client).permit(:name, :tax_id, :email, :contact_name, :payment_terms_days)
  end
end
