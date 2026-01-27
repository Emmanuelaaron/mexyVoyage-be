# Authentication Setup Instructions

## ✅ Implementation Complete

All authentication components have been successfully implemented. Follow these steps to get started.

## 📋 Next Steps

### 1. Install Dependencies

```bash
cd mexyVoyage-be
bundle install
```

### 2. Set Up Database

```bash
# Create database
rails db:create

# Run migrations
rails db:migrate

# Seed initial data (creates admin and test user)
rails db:seed
```

### 3. Start the Server

```bash
rails server
# or
rails s
```

The API will be available at `http://localhost:3001` (or your configured port).

## 🔑 Default Users

After running `rails db:seed`, you'll have:

- **Admin User:**
  - Email: `admin@mexyvoyage.com`
  - Password: `admin123456`
  - Role: Admin

- **Normal User:**
  - Email: `user@mexyvoyage.com`
  - Password: `user123456`
  - Role: Normal User

You can override passwords using environment variables:
```bash
ADMIN_PASSWORD=your_password USER_PASSWORD=your_password rails db:seed
```

## 🛣️ API Endpoints

### Authentication

- `POST /api/v1/users/sign_up` - Register new user
- `POST /api/v1/users/sign_in` - Login user
- `DELETE /api/v1/users/sign_out` - Logout user

### User Profile

- `GET /api/v1/user` - Get current user (requires authentication)
- `PATCH /api/v1/user` - Update current user (requires authentication)

## 📝 Example API Requests

### Sign Up
```bash
curl -X POST http://localhost:3001/api/v1/users/sign_up \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "newuser@example.com",
      "password": "password123",
      "password_confirmation": "password123",
      "first_name": "John",
      "last_name": "Doe"
    }
  }'
```

### Sign In
```bash
curl -X POST http://localhost:3001/api/v1/users/sign_in \
  -H "Content-Type: application/json" \
  -d '{
    "user": {
      "email": "admin@mexyvoyage.com",
      "password": "admin123456"
    }
  }'
```

**Note:** The JWT token will be returned in the `Authorization` header of the response.

### Get Current User (with token)
```bash
curl -X GET http://localhost:3001/api/v1/user \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## 🔒 Admin Access

To create admin-only controllers, inherit from `Api::V1::Admin::BaseController`:

```ruby
module Api
  module V1
    module Admin
      class YourAdminController < BaseController
        # This automatically requires admin authentication
        def index
          # Only admins can access this
        end
      end
    end
  end
end
```

## 📁 Files Created/Modified

### Configuration Files
- `Gemfile` - Added devise, devise-jwt, rack-cors
- `config/application.rb` - Added session middleware
- `config/initializers/cors.rb` - Configured CORS
- `config/initializers/devise.rb` - Devise configuration
- `config/initializers/devise_jwt.rb` - JWT configuration
- `config/routes.rb` - Added API routes

### Database
- `db/migrate/20260119121130_devise_create_users.rb` - Users table
- `db/migrate/20260119121131_create_jwt_denylist.rb` - JWT denylist table
- `db/seeds.rb` - Seed data for admin and test user

### Models
- `app/models/user.rb` - User model with Devise
- `app/models/jwt_denylist.rb` - JWT token revocation

### Controllers
- `app/controllers/application_controller.rb` - Base controller with auth helpers
- `app/controllers/api/v1/registrations_controller.rb` - Sign up
- `app/controllers/api/v1/sessions_controller.rb` - Sign in/out
- `app/controllers/api/v1/users_controller.rb` - User profile
- `app/controllers/api/v1/admin/base_controller.rb` - Admin base controller

### Serializers
- `app/serializers/user_serializer.rb` - User JSON serializer

## 🧪 Testing

After starting the server, you can test the endpoints using:
- cURL (examples above)
- Postman
- Your React frontend

## 📚 Documentation

See `IMPLEMENTATION_PLAN.md` for detailed architecture and implementation details.

## ⚠️ Important Notes

1. **JWT Tokens**: Tokens are valid for 1 day (configurable in `config/initializers/devise_jwt.rb`)
2. **CORS**: Currently configured for `localhost:3000` in development
3. **Password Requirements**: Minimum 6 characters
4. **Token Storage**: Tokens are sent in the `Authorization` header as `Bearer <token>`

## 🐛 Troubleshooting

### Database errors
```bash
rails db:reset
rails db:seed
```

### Gem installation errors
```bash
bundle install
```

### Port already in use
```bash
# Use a different port
PORT=3001 rails server
```

## 🎉 Ready to Use!

Your authentication system is now fully implemented and ready for integration with your React frontend!
