class MembershipsController < ApplicationController
  before_action :require_admin
  def index
    @memberships = current_company.memberships.includes(:user).order(:id)
  end
  def update
    membership = current_company.memberships.find(params[:id])
    ChangeMembershipRole.call(membership: membership, actor: current_user, role: params.require(:membership).permit(:role)[:role])
    redirect_to memberships_path, notice: "Permisos actualizados.", status: :see_other
  rescue ChangeMembershipRole::Rejected, ActiveRecord::RecordInvalid => error
    redirect_to memberships_path, alert: error.message, status: :see_other
  end
end
