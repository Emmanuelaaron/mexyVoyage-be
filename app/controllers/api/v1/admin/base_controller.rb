# frozen_string_literal: true

module Api
  module V1
    module Admin
      class BaseController < ApplicationController
        before_action :authenticate_user!
        before_action :authenticate_admin!

        # All admin controllers should inherit from this base controller
      end
    end
  end
end
