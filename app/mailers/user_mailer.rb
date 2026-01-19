class UserMailer < ApplicationMailer

  # Subject can be set in your I18n file at config/locales/en.yml
  # with the following lookup:
  #
  #   en.user_mailer.login_code.subject
  #
  def login_code(user, code)
    @code = code
    mail(to: user.email, subject: "Código de autenticação")
  end
end
