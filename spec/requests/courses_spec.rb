require "rails_helper"

RSpec.describe "Courses", type: :request do
  let(:course) { Course.create!(title: "Title") }
  let(:section) { course.sections.create!(title: "Title", position: 0) }
  let!(:lesson1) { section.lessons.create!(title: "Lesson1") }
  let!(:lesson2) { section.lessons.create!(title: "Lesson2") }
  let(:user) { User.create!(email: "email@email", password: "password") }

  context "progress circle" do
    context "when a user is enrolled and has partial progress" do
      it "shows a progress circle on a course outline" do
        sign_in user
        post course_enrollment_path(course)
        post lesson_completion_path(lesson1)
        get course_path(course)
        expect(response.body).to include(%(stroke-dashoffset="141.4"))
        expect(response).to have_http_status(:ok)
      end
    end

    context "signed in but not enrolled" do
      it "shows the enroll button instead of the ring" do
        sign_in user
        get course_path(course)
        expect(response.body).to include(%(Enroll))
        expect(response.body).not_to include(%(stroke-dashoffset))
        expect(response).to have_http_status(:ok)
      end
    end
  end
end
