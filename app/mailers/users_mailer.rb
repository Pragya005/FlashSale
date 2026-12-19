class UsersMailer < ApplicationMailer
  def verification_mail(user)
    @user = user
    @token = @user.generate_token_for(:email_verification)
    @url = verify_email_url
    mail to: @user.email_address, subject: "Verification Pending"
  end
end
