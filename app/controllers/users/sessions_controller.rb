# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  prepend_before_action :sign_out_existing_user, only: [:new, :create]
  prepend_before_action :reset_2fa_session!, only: [:new, :create], if: -> { params[:reset_2fa].present? }
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  # def create
  #   super
  # end

  # DELETE /resource/sign_out
  # def destroy
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end

  def new
    # Se clicou "Recomeçar login", limpa qualquer resíduo de 2FA e logout
    reset_2fa_session! if params[:reset_2fa].present?

    self.resource = resource_class.new(sign_in_params)
    clean_up_passwords(resource)

    # Mantem o passo de OTP caso exista pendencia na sessao
    @otp_step = session[:pre_2fa_user_id].present?
    respond_with(resource, serialize_options(resource))
  end


  # POST /users/sign_in
  def create
    # Se vier do passo OTP, valida código
    return verify_otp if params[:step] == "otp"

    # evita “restos” de sessão mostrando o campo indevidamente
    reset_2fa_session!

    email = params.dig(:user, :email).to_s.downcase.strip
    password = params.dig(:user, :password).to_s
    user = User.find_by(email: email)

    unless user&.valid_password?(password)
      @otp_step = false
      flash.now[:alert] = "E-mail ou senha inválidos."
      self.resource = resource_class.new(email: email)
      return render :new, status: :unprocessable_entity
    end

    code = user.generate_login_otp!
    UserMailer.login_code(user, code).deliver_now

    session[:pre_2fa_user_id] = user.id
    @otp_step = true

    flash.now[:notice] = "Enviamos um código para o seu e-mail."
    self.resource = resource_class.new(email: email)
    render :new, status: :ok
  end

  private

  def verify_otp
    user = pending_user
    unless user
      session.delete(:pre_2fa_user_id)
      flash.now[:alert] = "Sessão expirada. Faça login novamente."
      @otp_step = false
      self.resource = resource_class.new
      return render :new, status: :unprocessable_entity
    end

    code = params[:otp_code].to_s

    if user.valid_login_otp?(code)
      user.clear_login_otp!
      session.delete(:pre_2fa_user_id)

      sign_in(resource_name, user)
      redirect_to authenticated_root_path
    else
      @otp_step = true
      flash.now[:alert] = "Código inválido ou expirado."
      self.resource = resource_class.new(email: user.email)
      render :new, status: :unprocessable_entity
    end
  end

  def pending_user
    User.find_by(id: session[:pre_2fa_user_id])
  end

  def reset_2fa_session!
    session.delete(:pre_2fa_user_id)
    warden.logout(:user) if warden.authenticated?(:user)
  end

  def sign_out_existing_user
    warden.logout(:user) if warden.authenticated?(:user)
  end
end
