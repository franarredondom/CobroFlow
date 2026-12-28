class SessionsController < ApplicationController
  skip_before_action :require_login, only: [:new, :create, :demo]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> {
    redirect_to login_path, alert: "Demasiados intentos. Espera unos minutos."
  }

  def new
    if public_demo_enabled?
      member = PublicDemo.membership
      if member && current_user&.id == member.user_id && current_membership&.id == member.id
        redirect_to root_path
      else
        reset_session
      end
    else
      redirect_to root_path if current_user && current_company
    end
  end
  def create
    return redirect_to(login_path, status: :see_other) if public_demo_enabled?
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password].to_s) && user.memberships.exists?
      reset_session
      session[:user_id] = user.id
      session[:company_id] = user.memberships.first.company_id
      redirect_to root_path
    else
      flash.now[:alert] = "Correo o contraseña incorrectos."
      render :new, status: :unprocessable_entity
    end
  end
  def demo
    if public_demo_enabled?
      member = PublicDemo.membership
      return redirect_to(login_path, alert: "La demostración no está lista.") unless member
      reset_session
      session[:user_id] = member.user_id
      session[:company_id] = member.company_id
      return redirect_to(root_path, status: :see_other)
    end
    unless Rails.env.development? && ENV["DEMO_SEED"] == "true"
      return head :not_found
    end
    user = User.find_by(email: "admin@demo.cobroflow.test")
    membership = user&.memberships&.where(role: "admin")&.order(:id)&.first
    return redirect_to(login_path, alert: "La demo todavía no está cargada.") unless membership
    reset_session
    session[:user_id] = user.id
    session[:company_id] = membership.company_id
    redirect_to root_path, status: :see_other
  end
  def workspace
    membership = current_user.memberships.find_by!(company_id: params[:company_id])
    session[:company_id] = membership.company_id
    redirect_to root_path, notice: "Empresa seleccionada.", status: :see_other
  end
  def destroy
    reset_session
    redirect_to login_path, status: :see_other
  end
end
