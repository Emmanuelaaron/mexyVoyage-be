# frozen_string_literal: true

module Api
  module V1
    class SessionsController < Devise::SessionsController
      respond_to :json

      def create
        self.resource = warden.authenticate!(auth_options)
        if resource.present?
          sign_in(resource_name, resource)
          render json: {
            status: { code: 200, message: 'Logged in successfully.' },
            data: UserSerializer.new(resource).serializable_hash[:data][:attributes]
          }, status: :ok
        else
          render json: {
            status: { code: 401, message: 'Invalid email or password.' }
          }, status: :unauthorized
        end
      rescue => e
        render json: {
          status: { code: 401, message: 'Invalid email or password.' }
        }, status: :unauthorized
      end

      def destroy
        signed_out = (Devise.sign_out_all_scopes ? sign_out : sign_out(resource_name))
        if signed_out
          render json: {
            status: { code: 200, message: 'Logged out successfully.' }
          }, status: :ok
        else
          render json: {
            status: { code: 401, message: 'User has no active session.' }
          }, status: :unauthorized
        end
      end

      private

      def respond_with(resource, _opts = {})
        render json: {
          status: { code: 200, message: 'Logged in successfully.' },
          data: UserSerializer.new(resource).serializable_hash[:data][:attributes]
        }, status: :ok
      end

      def respond_to_on_destroy
        log_out_success && return if current_user

        log_out_failure
      end

      def log_out_success
        render json: {
          status: { code: 200, message: 'Logged out successfully.' }
        }, status: :ok
      end

      def log_out_failure
        render json: {
          status: { code: 401, message: 'User has no active session.' }
        }, status: :unauthorized
      end
    end
  end
end
