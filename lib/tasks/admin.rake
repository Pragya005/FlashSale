require 'io/console'

namespace :admin do
  desc 'Create a verified admin user'
  task new: :environment do
    print 'Admin name:'
    name = $stdin.gets.to_s.strip
    print 'Email: '
    email = $stdin.gets.to_s.strip

    password = $stdin.getpass('Password: ')
    confirmation = $stdin.getpass('Confirm password: ')

    user = User.new(name: name, email_address: email, password: password, password_confirmation: confirmation, role: 'admin', verified_at: Time.current)
    if user.save
      puts "Admin #{user.email_address} created."
    else
      abort "Could not create admin:\n#{user.errors.full_messages.join("\n")}"
    end
  end
end
