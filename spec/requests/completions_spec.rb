require "rails_helper"

RSpec.describe "Completions", type: :request do
  let(:user) { User.create!(email: "email@email", password: "password") }
  let(:course) { Course.create!(title: "Course", published: true) }
  let(:section) { course.sections.create!(title: "Section", position: 0) }
  let(:lesson) { section.lessons.create!(title: "Lesson") }

  context "when a user is enrolled and completes a lesson" do
    context "for the html format" do
      it "creates a lesson completion for that lesson and redirects to the lesson" do
        sign_in user
        post course_enrollment_path(course)
        post lesson_completion_path(lesson)
        expect(LessonCompletion.all.count).to eq(1)
        expect(response).to redirect_to(lesson_path(lesson))
        expect(response).to have_http_status(:found)
      end
    end

    context "for the turbo_stream format" do
      it "creates a lesson completion and replaces the html for complete lesson button" do
        sign_in user
        post course_enrollment_path(course)
        toggle_dom_id = ActionView::RecordIdentifier.dom_id(lesson, :completion_toggle)
        post lesson_completion_path(lesson), as: :turbo_stream
        expect(LessonCompletion.all.count).to eq(1)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include(%(action="replace"))
        expect(response.body).to include(toggle_dom_id)
        expect(response).to have_http_status(:ok)
      end
    end

    context "for the turbo_stream format and small toggle on the course outline" do
      it "creates a lesson completion for that lesson and replaces the html for check mark" do
        sign_in user
        post course_enrollment_path(course)
        toggle_dom_id = ActionView::RecordIdentifier.dom_id(lesson, :completion_toggle_small)
        post lesson_completion_path(lesson), as: :turbo_stream
        expect(LessonCompletion.all.count).to eq(1)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include(%(action="replace"))
        expect(response.body).to include(toggle_dom_id)
        expect(response.body).to include("✓")
        expect(response).to have_http_status(:ok)
      end
    end
  end

  context "when a user toggle the completed lesson button" do
    context "for the html format" do
      it "destroys the lesson_completion object and redirects to the lesson" do
        sign_in user
        post course_enrollment_path(course)
        post lesson_completion_path(lesson)
        expect(LessonCompletion.all.count).to eq(1)
        delete lesson_completion_path(lesson)
        expect(LessonCompletion.all.count).to eq(0)
        expect(response).to redirect_to(lesson_path(lesson))
        expect(response).to have_http_status(:found)
      end
    end

    context "for the turbo_stream format" do
      it "destroys the lesson_completion object and replaces the html for mark as completed button" do
        sign_in user
        post course_enrollment_path(course)
        toggle_dom_id = ActionView::RecordIdentifier.dom_id(lesson, :completion_toggle)
        post lesson_completion_path(lesson)
        delete lesson_completion_path(lesson), as: :turbo_stream
        expect(LessonCompletion.all.count).to eq(0)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include(toggle_dom_id)
        expect(response.body).to include(%(action="replace"))
        expect(response).to have_http_status(:ok)
      end
    end

    context "for the turbo_stream format and small toggle on the course outline" do
      it "destroys the lesson_completion object and replaces the html for a hollow circle mark" do
        sign_in user
        post course_enrollment_path(course)
        toggle_dom_id = ActionView::RecordIdentifier.dom_id(lesson, :completion_toggle_small)
        post lesson_completion_path(lesson)
        delete lesson_completion_path(lesson), as: :turbo_stream
        expect(LessonCompletion.all.count).to eq(0)
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        expect(response.body).to include(toggle_dom_id)
        expect(response.body).to include(%(action="replace"))
        expect(response.body).to include("○")
        expect(response).to have_http_status(:ok)
      end
    end

    context "when a user tries to complete a lesson twice" do
      it "prevents a lesson completion and shows an alert" do
        sign_in user
        post course_enrollment_path(course)
        post lesson_completion_path(lesson)
        post lesson_completion_path(lesson)
        expect(user.lesson_completions.count).to eq(1)
        expect(flash[:alert]).to be_present
        expect(response).to redirect_to(lesson_path(lesson))
      end
    end
  end

  context "when a signed_in and enrolled user tries to remove completion from an uncompleted lesson" do
    it "prevents uncompletion, redirects back to the lesson and shows an alert" do
      sign_in user
      post course_enrollment_path(course)
      delete lesson_completion_path(lesson)
      expect(response).to redirect_to(lesson_path(lesson))
      expect(flash[:alert]).to be_present
      expect(user.lesson_completions.count).to eq(0)
    end
  end

  context "when a signed in user is not enrolled and tries to complete a lesson" do
    it "redirects back or to the lesson and shows an alert" do
      sign_in user
      post lesson_completion_path(lesson)
      expect(LessonCompletion.all.count).to eq(0)
      expect(flash[:alert]).to be_present
      expect(response).to redirect_to(lesson_path(lesson))
    end
  end

  context "when an anonymous user tries to complete a lesson" do
    it "creates no lesson completion and redirects to the login page" do
      post lesson_completion_path(lesson)
      expect(LessonCompletion.all.count).to eq(0)
      expect(flash[:alert]).to be_present
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  context "when an enrolled student's course is unpublished afterwards" do
    before { Enrollment.create!(user: user, course: course) }
    before { course.update!(published: false) }

    it "does not create a completion" do
      sign_in user
      expect { post lesson_completion_path(lesson) }
        .not_to change { LessonCompletion.count }
      expect(response).to have_http_status(:not_found)
    end
  end
end
