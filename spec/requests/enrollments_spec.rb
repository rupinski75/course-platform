require "rails_helper"

RSpec.describe "Enrollments", type: :request do
  let(:user) { User.create!(email: "email@email", password: "password") }
  let(:course) { Course.create!(title: "Title") }

  context "signed in user enroll for a course" do
    it "enrolls the user and redirects to the course outline" do
      sign_in user
      post course_enrollment_path(course)
      expect(user.enrollments.count).to eq(1)
      expect(response).to redirect_to(course_path(course))
      expect(response).to have_http_status(:redirect)
    end
  end

  context "when a student tries to enroll two times for a course" do
    it "does not create duplicate enrollment and redirects" do
      sign_in user
      post course_enrollment_path(course)
      post course_enrollment_path(course)
      expect(user.enrollments.count).to eq(1)
      expect(response).to have_http_status(:redirect)
    end
  end
end
