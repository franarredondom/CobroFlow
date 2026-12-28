class SessionsController < ApplicationController
  skip_before_action :require_login, only: [:new, :create]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> {
    redirect_to login_path, alert: "Demasiados intentos. Espera unos minutos."
  }

  def new
    redirect_to root_path if current_user && current_company
  end
  def create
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
