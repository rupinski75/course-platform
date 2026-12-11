require "rails_helper"

RSpec.describe "Enrollments", type: :request, aggregate_failures: true do
  let(:user) { User.create!(email: "email@email", password: "password", role: :student) }
  let(:admin) { User.create!(email: "admin@email", password: "password", role: :admin) }
  let(:course) { Course.create!(title: "Title", published: true) }

  context "#create" do
    context "when a signed-in user enrolls" do
      before { sign_in user }
      it "enrolls the user and redirects to the course outline" do
        post course_enrollment_path(course)
        expect(user.enrollments.count).to eq(1)
        expect(response).to redirect_to(course_path(course))
        expect(response).to have_http_status(:redirect)
      end
    end

    context "when a student enrolls twice" do
      before { sign_in user }
      it "does not create duplicate enrollment and redirects" do
        post course_enrollment_path(course)
        post course_enrollment_path(course)
        expect(user.enrollments.count).to eq(1)
        expect(response).to have_http_status(:redirect)
      end
    end

    context "when a student enrolls on an unpublished course" do
      before do
        course.update!(published: false)
        sign_in user
      end

      it "does not enroll the student for the course" do
        expect { post course_enrollment_path(course) }
          .not_to change { user.enrollments.count }
        expect(response).to have_http_status(:not_found)
      end
    end

    context "when an admin enrolls on an unpublished course" do
      before do
        course.update!(published: false)
        sign_in admin
      end

      it "enrolls the admin for the course" do
        expect { post course_enrollment_path(course) }
          .to change { admin.enrollments.count }
        expect(response).to have_http_status(:redirect)
      end
    end
  end

  context "#destroy" do
    context "when an enrolled student unenrolls" do
      before { sign_in user }
      it "unenrolls and destroys all completed lessons" do
        section = course.sections.create!(title: "Title", position: 0)
        lesson = section.lessons.create!(title: "Title")
        post course_enrollment_path(course)
        post lesson_completion_path(lesson)
        expect(user.lesson_completions.all.count).to eq(1)
        delete course_enrollment_path(course)
        expect(user.lesson_completions.count).to eq(0)
        expect(response).to redirect_to(course_path(course))
        expect(user.enrollments).to be_blank
        expect(flash[:notice]).to eq("Unenrolled!")
      end
    end

    context "when a student who is not enrolled unenrolls" do
      before { sign_in user }
      it "prevents unenrollment and shows a flash" do
        delete course_enrollment_path(course)
        expect(response).to redirect_to(course_path(course))
        expect(flash[:alert]).to eq("You are not enrolled in this course!")
        expect(user.enrollments).to be_blank
      end
    end
  end
end
