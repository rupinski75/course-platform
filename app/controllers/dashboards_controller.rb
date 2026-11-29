class DashboardsController < ApplicationController
  before_action :authenticate_user!

  def show
    @enrolled_courses = current_user.enrolled_courses
  end
end
