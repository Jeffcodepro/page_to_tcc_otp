class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  OTP_TTL = 10.minutes

  def generate_login_otp!
    code = SecureRandom.random_number(10**12).to_s.rjust(12, "0") # 12 dígitos
    update!(
      login_otp_digest: otp_digest(code),
      login_otp_sent_at: Time.current
    )
    code
  end

  def valid_login_otp?(code)
    return false if login_otp_digest.blank? || login_otp_sent_at.blank?
    return false if login_otp_sent_at < OTP_TTL.ago

    ActiveSupport::SecurityUtils.secure_compare(login_otp_digest, otp_digest(code.to_s.strip))
  end

  def clear_login_otp!
    update!(login_otp_digest: nil, login_otp_sent_at: nil)
  end

  private

  def otp_digest(code)
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, code)
  end

end
