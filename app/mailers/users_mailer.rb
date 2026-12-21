class UsersMailer < ApplicationMailer
  def verify_mail(user)
    @user = user
    token = @user.generate_token_for(:email_verification)
    @url = email_verification_url(token: token)
    mail to: @user.email_address, subject: 'Verification Pending'
  end
end
