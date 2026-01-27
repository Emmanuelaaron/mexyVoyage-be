# frozen_string_literal: true

class UserSerializer
  def initialize(user)
    @user = user
  end

  def serializable_hash
    {
      data: {
        attributes: {
          id: @user.id,
          email: @user.email,
          first_name: @user.first_name,
          last_name: @user.last_name,
          full_name: @user.full_name,
          admin: @user.admin?,
          created_at: @user.created_at,
          updated_at: @user.updated_at
        }
      }
    }
  end
end
