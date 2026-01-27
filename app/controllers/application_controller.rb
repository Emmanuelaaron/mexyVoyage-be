# frozen_string_literal: true

class ApplicationController < ActionController::API
  include ActionController::Cookies
  include Devise::Controllers::Helpers

  before_action :verify_authenticated_request, unless: :devise_controller?

  protected

  def verify_authenticated_request
    unless user_signed_in?
      render json: {
        status: { code: 401, message: 'You need to sign in or sign up before continuing.' }
      }, status: :unauthorized
    end
  end

  def authenticate_admin!
    unless current_user&.admin?
      render json: {
        status: { code: 403, message: 'You are not authorized to perform this action.' }
      }, status: :forbidden
    end
  end
end

