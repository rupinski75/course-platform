require "rails_helper"

RSpec.describe "Courses", type: :request do
  let(:course) { Course.create!(title: "Title", published: true) }
  let(:section) { course.sections.create!(title: "Title", position: 0) }
  let(:lesson1) { section.lessons.create!(title: "Lesson1") }
  let(:lesson2) { section.lessons.create!(title: "Lesson2") }
  let(:user) { User.create!(email: "email@email", password: "password") }
  let(:admin) { User.create!(email: "email@admin", password: "password", role: :admin) }

  describe "progress circle" do
    
    context "when a user is enrolled and has partial progress" do
      before do
        sign_in user
        lesson1
        lesson2
      end
      it "shows a progress circle on a course outline" do
        post course_enrollment_path(course)
        post lesson_completion_path(lesson1)
        get course_path(course)
        expect(response.body).to include(%(stroke-dashoffset="141.4"))
        expect(response).to have_http_status(:ok)
      end
    end

    context "signed in but not enrolled" do
      before { sign_in user }
      it "shows the enroll button instead of the ring" do
        get course_path(course)
        expect(response.body).to include(%(>Enroll</button>))
        expect(response.body).not_to include(%(stroke-dashoffset))
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "#destroy" do
    context "signed in admin destroys a course" do
      before { sign_in admin }

      it "destroys a course" do
        expect { delete course_path(course) }
          .to change { Course.exists?(course.id) }.from(true).to(false)
      end

      it "destroys a course with an enrollment present" do
        enrollment = course.enrollments.create!(course: course, user: admin)
        expect { delete course_path(course) }
          .to change { Course.exists?(course.id) }.from(true).to(false)
          .and change { Enrollment.exists?(enrollment.id) }.from(true).to(false)
      end

      it "destroys a course with a section present" do
        expect { delete course_path(course) }
          .to change { Course.exists?(course.id) }.from(true).to(false)
          .and change { Section.exists?(section.id) }.from(true).to(false)
      end

      it "destroys a course with a lesson present" do
        expect { delete course_path(course) }
          .to change { Course.exists?(course.id) }.from(true).to(false)
          .and change { Lesson.where(id: [ lesson1, lesson2 ]).exists? }.from(true).to(false)
      end

      it "destroys a course with a lesson completion present" do
        enrollment = course.enrollments.create!(user: admin)
        lesson_completion = LessonCompletion.create!(lesson: lesson1, user: admin)
        expect { delete course_path(course) }
          .to change { Course.exists?(course.id) }.from(true).to(false)
          .and change { LessonCompletion.exists?(lesson_completion.id) }.from(true).to(false)
      end
    end
  end

  describe "#show" do
    context "when the course is not published" do
      let(:unpublished_course) { Course.create!(title: "Unpublished", published: false) }

      context "for an anonymous user" do
        it "is not visible" do
          get course_path(unpublished_course)
          expect(response).to have_http_status(:not_found)
        end
      end

      context "for a signed in student" do
        before { sign_in user }
        it "is not visible" do
          get course_path(unpublished_course)
          expect(response).to have_http_status(:not_found)
        end
      end

      context "for a signed in admin" do
        before { sign_in admin }
        it "is visible" do
          get course_path(unpublished_course)
          expect(response).to have_http_status(:ok)
        end
      end
    end
  end

  describe "#index" do
    context "when the course is published" do
      let!(:course) do
        Course.create!(title: "Visible course",
                       description: "A short course description for the index card",
                       published: true)
      end
      it "shows the title and description to an anonymous user" do
        get courses_path
        expect(response.body).to include("Visible course")
        expect(response.body).to include("A short course description for the index card")
      end
    end
    context "when one of the courses is not published" do
      let!(:unpublished_course) { Course.create!(title: "Unpublished", published: false) }

      context "for an anonymous user" do
        it "is not visible" do
          get courses_path
          expect(response.body).not_to include("Unpublished")
        end
      end

      context "for a signed in student" do
        before { sign_in user }
        it "is not visible" do
          get courses_path
          expect(response.body).not_to include("Unpublished")
        end
      end

      context "for an admin" do
        before { sign_in admin }
        it "is visible" do
          get courses_path
          expect(response.body).to include("Unpublished")
        end
      end
    end

    describe "new course link" do
      context "for a signed in admin" do
        before { sign_in admin }
        it "shows a 'New course' link" do
          get courses_path
          expect(response.body).to include("New course")
        end
      end

      context "for an anonymous user" do
        it "does not show the 'New course' link" do
          get courses_path
          expect(response.body).not_to include("New course")
        end
      end
    end
  end
end
