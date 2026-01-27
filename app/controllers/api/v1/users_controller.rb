# frozen_string_literal: true

module Api
  module V1
    class UsersController < ApplicationController
      before_action :authenticate_user!
      before_action :set_user, only: [:show, :update]

      def show
        render json: {
          status: { code: 200, message: 'User retrieved successfully.' },
          data: UserSerializer.new(@user).serializable_hash[:data][:attributes]
        }, status: :ok
      end

      def update
        if @user.update(user_params)
          render json: {
            status: { code: 200, message: 'User updated successfully.' },
            data: UserSerializer.new(@user).serializable_hash[:data][:attributes]
          }, status: :ok
        else
          render json: {
            status: { code: 422, message: 'User could not be updated.' },
            errors: @user.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def set_user
        @user = current_user
      end

      def user_params
        params.require(:user).permit(:first_name, :last_name, :email)
      end
    end
  end
end
