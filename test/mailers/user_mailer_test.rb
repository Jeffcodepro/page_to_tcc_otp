require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  test "login_code" do
    mail = UserMailer.login_code
    assert_equal "Login code", mail.subject
    assert_equal ["to@example.org"], mail.to
    assert_equal ["from@example.com"], mail.from
    assert_match "Hi", mail.body.encoded
  end

end
