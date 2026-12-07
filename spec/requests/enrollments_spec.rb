require "rails_helper"

RSpec.describe "Enrollments", type: :request do
  let(:user) { User.create!(email: "email@email", password: "password", role: :student) }
  let(:admin) { User.create!(email: "email@email", password: "password", role: :admin) }
  let(:course) { Course.create!(title: "Title", published: true) }

  context "create" do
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

    context "when a student tries to enroll to not published course" do
      before { course.update!(published: false) }

      it "does not enroll the student for the course" do
        sign_in user
        expect { post course_enrollment_path(course) }
          .not_to change { user.enrollments.count }
        expect(response).to have_http_status(:not_found)
      end
    end

    context "when an admin tries to enroll to not published course" do
      before { course.update!(published: false) }

      it "enrolls the admin for the course" do
        sign_in admin
        expect { post course_enrollment_path(course) }
          .to change { admin.enrollments.count }
        expect(response).to have_http_status(:redirect)
      end
    end
  end

  context "destroy" do
    context "signed in and enrolled user unenrolls" do
      it "unenrolls and destroys all completed lessons" do
        section = course.sections.create!(title: "Title", position: 0)
        lesson = section.lessons.create!(title: "Title")
        sign_in user
        post course_enrollment_path(course)
        post lesson_completion_path(lesson)
        expect(user.lesson_completions.all.count).to eq(1)
        delete course_enrollment_path(course)
        expect(user.lesson_completions.count).to eq(0)
        expect(response).to redirect_to(course_path(course))
        expect(flash[:notice]).to be_present
        expect(user.enrollments).to be_blank
      end
    end

    context "signed in and not enrolled user tries to unenroll" do
      it "prevents unenrollment and shows a flash" do
        sign_in user
        delete course_enrollment_path(course)
        expect(response).to redirect_to(course_path(course))
        expect(flash[:alert]).to be_present
        expect(user.enrollments).to be_blank
      end
    end
  end
end
