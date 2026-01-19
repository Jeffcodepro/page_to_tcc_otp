class AddLoginOtpToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :login_otp_digest, :string
    add_column :users, :login_otp_sent_at, :datetime
  end
end
