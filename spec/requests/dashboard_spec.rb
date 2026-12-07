require "rails_helper"

RSpec.describe "Dashboards", type: :request do
  let(:course) { Course.create!(title: "Unpublished Course", published: true) }
  let(:student) { User.create!(email: "student@email", password: "password", role: :student) }
  let(:admin) { User.create!(email: "admin@email", password: "password", role: :admin) }
  
  describe "#show" do
    context "when a user is enrolled to a published course which is then unpublished" do
      context "for a signed in student" do
        before { Enrollment.create!(user: student, course: course) }
        before { course.update!(published: false) }

        it "is not visible" do
          sign_in student
          get dashboard_path
          expect(response.body).not_to include("Unpublished Course")
        end
      end

      context "for a signed in admin" do
        before { Enrollment.create!(user: admin, course: course) }
        before { course.update!(published: false) }
        it "is visible" do
          sign_in admin
          get dashboard_path
          expect(response.body).to include("Unpublished Course")
        end
      end
    end
  end
end
