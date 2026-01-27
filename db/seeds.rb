# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Create admin user
admin_email = 'admin@mexyvoyage.com'
admin_password = ENV.fetch('ADMIN_PASSWORD', 'admin123456')

admin_user = User.find_or_initialize_by(email: admin_email)
if admin_user.new_record?
  admin_user.assign_attributes(
    email: admin_email,
    password: admin_password,
    password_confirmation: admin_password,
    first_name: 'Admin',
    last_name: 'User',
    admin: true,
    confirmed_at: Time.current
  )
  admin_user.save!
  puts "✅ Admin user created: #{admin_email}"
else
  puts "ℹ️  Admin user already exists: #{admin_email}"
end

# Create a sample normal user (optional, for testing)
normal_user_email = 'user@mexyvoyage.com'
normal_user_password = ENV.fetch('USER_PASSWORD', 'user123456')

normal_user = User.find_or_initialize_by(email: normal_user_email)
if normal_user.new_record?
  normal_user.assign_attributes(
    email: normal_user_email,
    password: normal_user_password,
    password_confirmation: normal_user_password,
    first_name: 'John',
    last_name: 'Doe',
    admin: false,
    confirmed_at: Time.current
  )
  normal_user.save!
  puts "✅ Normal user created: #{normal_user_email}"
else
  puts "ℹ️  Normal user already exists: #{normal_user_email}"
end
