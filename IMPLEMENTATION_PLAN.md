# Implementation Plan: Devise Authentication with Admin & Normal Users

## Overview
Implement user authentication system using Devise with JWT tokens, supporting both admin and normal user roles for the MexyVoyage API.

## Architecture Decisions

### Authentication Strategy
- **Devise** for user authentication
- **JWT tokens** for stateless API authentication (via `devise-jwt`)
- **Token revocation** using JWT denylist (database-backed)
- **Role-based access control** with admin boolean field

### API Design
- RESTful JSON API endpoints
- Consistent JSON response format
- JWT tokens in Authorization header
- CORS enabled for frontend integration

---

## Phase 1: Dependencies & Configuration

### 1.1 Add Required Gems
**File:** `Gemfile`

Add:
- `gem "devise", "~> 4.9"` - Authentication framework
- `gem "devise-jwt", "~> 0.12"` - JWT token support for Devise
- `gem "rack-cors"` - CORS middleware (uncomment existing)

**Action:** Update Gemfile, then run `bundle install`

### 1.2 Configure CORS
**File:** `config/initializers/cors.rb`

Enable CORS for:
- Development: `http://localhost:3000` (React frontend)
- Production: Configurable via `FRONTEND_URL` env variable
- Allow credentials: `true` (for JWT cookies if needed)

### 1.3 Configure Application for Sessions
**File:** `config/application.rb`

Add session middleware (required for Devise even in API mode):
- `ActionDispatch::Cookies`
- `ActionDispatch::Session::CookieStore`

Set mailer default URL options for Devise emails.

### 1.4 Configure Devise
**File:** `config/initializers/devise.rb`

Generate Devise initializer with:
- API-only configuration
- JWT configuration
- Password requirements (min 6 characters)
- Email validation

### 1.5 Configure Devise JWT
**File:** `config/initializers/devise_jwt.rb`

Configure:
- JWT secret key (use Rails secret_key_base)
- Token expiration (1 day default)
- Dispatch requests (sign_in, sign_up)
- Revocation requests (sign_out)
- Request formats (JSON)

---

## Phase 2: Database Schema

### 2.1 Create Users Migration
**File:** `db/migrate/YYYYMMDDHHMMSS_devise_create_users.rb`

Create users table with:
- Devise standard fields:
  - `email` (string, unique, indexed)
  - `encrypted_password` (string)
  - `reset_password_token` (string, unique, indexed)
  - `reset_password_sent_at` (datetime)
  - `remember_created_at` (datetime)
  - `sign_in_count` (integer)
  - `current_sign_in_at` (datetime)
  - `last_sign_in_at` (datetime)
  - `current_sign_in_ip` (string)
  - `last_sign_in_ip` (string)
  - `confirmation_token` (string, unique, indexed)
  - `confirmed_at` (datetime)
  - `confirmation_sent_at` (datetime)
  - `unconfirmed_email` (string)
  - `failed_attempts` (integer)
  - `unlock_token` (string, unique, indexed)
  - `locked_at` (datetime)
- Custom fields:
  - `admin` (boolean, default: false, indexed)
  - `first_name` (string)
  - `last_name` (string)
- Timestamps

### 2.2 Create JWT Denylist Migration
**File:** `db/migrate/YYYYMMDDHHMMSS_create_jwt_denylist.rb`

Create jwt_denylist table for token revocation:
- `jti` (string, indexed) - JWT ID
- `exp` (datetime) - Expiration time

---

## Phase 3: Models

### 3.1 User Model
**File:** `app/models/user.rb`

- Include Devise modules:
  - `:database_authenticatable`
  - `:registerable`
  - `:recoverable`
  - `:rememberable`
  - `:validatable`
  - `:jwt_authenticatable` (with JwtDenylist strategy)
- Validations:
  - Email: presence, uniqueness
  - First name: presence, length (2-50)
  - Last name: presence, length (2-50)
- Scopes:
  - `admins` - Users with admin: true
  - `normal_users` - Users with admin: false
- Methods:
  - `full_name` - Returns "first_name last_name"
  - `admin?` - Returns true if admin

### 3.2 JWT Denylist Model
**File:** `app/models/jwt_denylist.rb`

- Include `Devise::JWT::RevocationStrategies::Denylist`
- Set table name to `jwt_denylist`

---

## Phase 4: Controllers

### 4.1 Application Controller
**File:** `app/controllers/application_controller.rb`

Add:
- Include `ActionController::Cookies`
- Include `Devise::Controllers::Helpers`
- `before_action :verify_authenticated_request` (skip for Devise controllers)
- `verify_authenticated_request` method - checks `user_signed_in?`
- `authenticate_admin!` method - checks `current_user&.admin?`

### 4.2 Registrations Controller
**File:** `app/controllers/api/v1/registrations_controller.rb`

- Inherit from `Devise::RegistrationsController`
- Override `create` action for JSON responses
- Permit parameters: `email`, `password`, `password_confirmation`, `first_name`, `last_name`
- Return consistent JSON format with status and data

### 4.3 Sessions Controller
**File:** `app/controllers/api/v1/sessions_controller.rb`

- Inherit from `Devise::SessionsController`
- Override `create` action for JSON responses
- Override `destroy` action for JSON responses
- Handle authentication errors gracefully

### 4.4 Users Controller
**File:** `app/controllers/api/v1/users_controller.rb`

- Inherit from `ApplicationController`
- `before_action :authenticate_user!`
- Actions:
  - `show` - Get current user profile
  - `update` - Update current user profile
- Permit parameters: `first_name`, `last_name`, `email`

### 4.5 Admin Base Controller
**File:** `app/controllers/api/v1/admin/base_controller.rb`

- Inherit from `ApplicationController`
- `before_action :authenticate_user!`
- `before_action :authenticate_admin!`
- Base class for all admin controllers

### 4.6 User Serializer
**File:** `app/serializers/user_serializer.rb`

Simple serializer class to format user data:
- Attributes: `id`, `email`, `first_name`, `last_name`, `full_name`, `admin`, `created_at`, `updated_at`
- Consistent JSON structure

---

## Phase 5: Routes

### 5.1 API Routes
**File:** `config/routes.rb`

Add:
```ruby
namespace :api do
  namespace :v1 do
    devise_for :users, controllers: {
      registrations: 'api/v1/registrations',
      sessions: 'api/v1/sessions'
    }, path: 'users', path_names: {
      sign_in: 'sign_in',
      sign_out: 'sign_out',
      sign_up: 'sign_up'
    }
    
    resource :user, only: [:show, :update]
  end
end
```

**Routes Created:**
- `POST /api/v1/users/sign_up` - User registration
- `POST /api/v1/users/sign_in` - User login
- `DELETE /api/v1/users/sign_out` - User logout
- `GET /api/v1/user` - Get current user
- `PATCH /api/v1/user` - Update current user

---

## Phase 6: Seeds & Initial Data

### 6.1 Seed File
**File:** `db/seeds.rb`

Create:
- **Admin user:**
  - Email: `admin@mexyvoyage.com`
  - Password: `admin123456` (or from `ADMIN_PASSWORD` env var)
  - First name: "Admin"
  - Last name: "User"
  - Admin: `true`
  - Confirmed: `true`

- **Normal user (optional, for testing):**
  - Email: `user@mexyvoyage.com`
  - Password: `user123456` (or from `USER_PASSWORD` env var)
  - First name: "John"
  - Last name: "Doe"
  - Admin: `false`
  - Confirmed: `true`

Use `find_or_initialize_by` to prevent duplicates.

---

## Phase 7: Response Format

### 7.1 Success Response Format
```json
{
  "status": {
    "code": 200,
    "message": "Success message"
  },
  "data": {
    "id": 1,
    "email": "user@example.com",
    "first_name": "John",
    "last_name": "Doe",
    "full_name": "John Doe",
    "admin": false,
    "created_at": "2024-01-01T00:00:00.000Z",
    "updated_at": "2024-01-01T00:00:00.000Z"
  }
}
```

### 7.2 Error Response Format
```json
{
  "status": {
    "code": 422,
    "message": "Error message"
  },
  "errors": [
    "Email has already been taken",
    "Password is too short"
  ]
}
```

### 7.3 Unauthorized Response
```json
{
  "status": {
    "code": 401,
    "message": "You need to sign in or sign up before continuing."
  }
}
```

### 7.4 Forbidden Response (Admin Only)
```json
{
  "status": {
    "code": 403,
    "message": "You are not authorized to perform this action."
  }
}
```

---

## Phase 8: Testing & Verification

### 8.1 Installation Steps
1. Run `bundle install`
2. Run `rails db:create`
3. Run `rails db:migrate`
4. Run `rails db:seed`
5. Start server: `rails server`

### 8.2 Test Endpoints
- Test sign up with cURL or Postman
- Test sign in with admin credentials
- Test sign in with normal user credentials
- Test protected endpoint (GET /api/v1/user) with token
- Test logout
- Test admin-only endpoint (if created)

### 8.3 Verify
- JWT token is returned in Authorization header
- Token works for authenticated requests
- Token is revoked on logout
- Admin check works correctly
- CORS allows frontend requests

---

## File Structure Summary

```
mexyVoyage-be/
├── Gemfile                                    # Add gems
├── config/
│   ├── application.rb                        # Add session middleware
│   ├── routes.rb                             # Add API routes
│   └── initializers/
│       ├── cors.rb                           # Enable CORS
│       ├── devise.rb                         # Devise config
│       └── devise_jwt.rb                     # JWT config
├── db/
│   ├── migrate/
│   │   ├── YYYYMMDDHHMMSS_devise_create_users.rb
│   │   └── YYYYMMDDHHMMSS_create_jwt_denylist.rb
│   └── seeds.rb                              # Add seed data
└── app/
    ├── controllers/
    │   ├── application_controller.rb         # Add auth helpers
    │   └── api/
    │       └── v1/
    │           ├── registrations_controller.rb
    │           ├── sessions_controller.rb
    │           ├── users_controller.rb
    │           └── admin/
    │               └── base_controller.rb
    ├── models/
    │   ├── user.rb                           # User model
    │   └── jwt_denylist.rb                   # JWT denylist
    └── serializers/
        └── user_serializer.rb                # User serializer
```

---

## Security Considerations

1. **JWT Secret**: Use Rails credentials or environment variables
2. **Password Requirements**: Minimum 6 characters (configurable)
3. **Token Expiration**: 1 day default (configurable)
4. **HTTPS**: Required in production
5. **CORS**: Restrict origins in production
6. **Rate Limiting**: Consider adding for auth endpoints (future enhancement)

---

## Future Enhancements (Out of Scope)

- Password reset functionality
- Email confirmation
- Refresh tokens
- Rate limiting
- Two-factor authentication
- OAuth integration (Google, Facebook, etc.)
- API documentation (Swagger/OpenAPI)

---

## Implementation Order

1. ✅ Phase 1: Dependencies & Configuration
2. ✅ Phase 2: Database Schema
3. ✅ Phase 3: Models
4. ✅ Phase 4: Controllers
5. ✅ Phase 5: Routes
6. ✅ Phase 6: Seeds
7. ✅ Phase 7: Response Format (built into controllers)
8. ✅ Phase 8: Testing & Verification

---

## Questions to Consider

1. **Token Storage**: Should tokens be stored in localStorage or httpOnly cookies?
   - Current plan: localStorage (JWT in Authorization header)
   - Alternative: httpOnly cookies (more secure, requires CSRF protection)

2. **Password Reset**: Do you need password reset functionality?
   - Can be added later if needed

3. **Email Confirmation**: Should users confirm their email?
   - Currently set to require confirmation, but can be disabled

4. **Admin Creation**: How should admins be created?
   - Via seeds (current plan)
   - Via admin panel (future)
   - Via Rails console

5. **API Versioning**: Should we use `/api/v1/` prefix?
   - Current plan: Yes, for future versioning

---

## Estimated Implementation Time

- Phase 1: 15 minutes
- Phase 2: 10 minutes
- Phase 3: 15 minutes
- Phase 4: 30 minutes
- Phase 5: 5 minutes
- Phase 6: 10 minutes
- Phase 7: Built into Phase 4
- Phase 8: 15 minutes

**Total: ~2 hours**

---

## Approval Checklist

- [ ] Review architecture decisions
- [ ] Confirm API response format
- [ ] Confirm authentication strategy (JWT)
- [ ] Confirm admin role implementation
- [ ] Review file structure
- [ ] Approve dependencies
- [ ] Confirm seed data approach

---

**Ready to proceed?** Once approved, implementation will follow this plan step by step.
