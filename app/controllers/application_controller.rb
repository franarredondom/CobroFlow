class ApplicationController < ActionController::Base
  before_action :require_login
  helper_method :current_user, :current_company, :current_membership, :public_demo_enabled?

  private
  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end
  def current_membership
    return unless current_user
    @current_membership ||= current_user.memberships.includes(:company).find_by(company_id: session[:company_id]) ||
      current_user.memberships.includes(:company).first
  end
  def current_company = current_membership&.company
  def public_demo_enabled? = PublicDemo.enabled?
  def require_login
    if public_demo_enabled?
      member = PublicDemo.membership
      return if member && current_user&.id == member.user_id && current_membership&.id == member.id
    else
      return if current_user && current_company
    end
    reset_session
    redirect_to login_path
  end
  def require_write
    return if current_membership.can_write?
    redirect_to root_path, alert: "Tu perfil solo permite consultar información.", status: :see_other
  end
  def require_admin
    return if current_membership.admin?
    redirect_to root_path, alert: "Esta acción requiere permisos de administración.", status: :see_other
  end
end
