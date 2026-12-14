require "rails_helper"

RSpec.describe "Lessons", type: :request do
  let(:course)  { Course.create!(title: "Course title", published: true) }
  let(:section) { course.sections.create!(title: "Section title") }
  let(:lesson)  { section.lessons.create!(title: "Lesson") }
  let(:admin) { User.create!(email: "admin@email", password: "password", role: :admin) }
  let(:student) { User.create!(email: "student@email", password: "password", role: :student) }
  let(:lesson_completion) { LessonCompletion.create!(lesson: lesson, user: admin) }



  describe "#new" do
    context "signed_in admin gets a new lesson page" do
      before { sign_in admin }
      it "returns a new lesson form" do
        get new_section_lesson_path(section)
        expect(response).to have_http_status(:ok)
      end
    end
  end

  describe "#create" do
    context "signed_in admin creates a lesson on lessons/new" do
      before { sign_in admin }
      it "creates a lesson and redirects to the fallback" do
        post section_lessons_path(section), params: { lesson: { title: "standalone" } }
        expect(Lesson.count).to eq(1)
        expect(response).to redirect_to(Lesson.first)
      end
    end

    context "signed_in admin creates a lesson via inline section form" do
      before do
        sign_in admin
        post section_lessons_path(section), params: { via: "inline", lesson: { title: "inline lesson" } },
                                           headers: { "Accept" => "text/vnd.turbo-stream.html" }
      end

      it "creates a lesson" do
        expect(Lesson.count).to eq(1)
      end

      it "has media type turbo stream" do
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end

      it "appends the lesson to the section's lesson list" do
        expect(response.body).to include(lesson_path(Lesson.last))
      end

      it "updates a new lesson form for a blank one" do
        expect(response.body).to include(ActionView::RecordIdentifier.dom_id(section, :replace_new_lesson_form))
        expect(response.body).not_to include(%(value="inline lesson"))
      end

      it "uses update turbo stream action" do
        expect(response.body).to include(%(action="update"))
      end
    end

    context "signed_in student tries to create a lesson " do
      before do
        student = User.create!(email: "student@email", password: "password", role: :student)
        sign_in student
        post section_lessons_path(section), params: { lesson: { title: "student's lesson" } }
      end

      it "prevents a lesson creation" do
        expect(Lesson.count).to eq(0)
      end

      it "redirects to the root path" do
        expect(response).to redirect_to(root_path)
      end
    end

    context "signed_in admin tries to create a lesson without a title" do
      before do
        sign_in admin
        post section_lessons_path(section), params: { lesson: { title: "" } }
      end

      context "for the standalone form" do
        it "prevents a lesson creation" do
          expect(Lesson.count).to eq(0)
        end

        it "shows a title can't be blank error" do
          expect(response.body).to include(%(Title can&#39;t be blank))
        end

        it "has 422 unprocessable content status" do
          expect(response).to have_http_status(:unprocessable_content)
        end
      end

      context "for the inline form" do
        before do
          post section_lessons_path(section), params: { via: "inline", lesson: { title: "" } },
            headers: { "Accept" => "text/vnd.turbo-stream.html" }
        end

        it "prevents a lesson creation" do
          expect(Lesson.count).to eq(0)
        end

        it "shows a title can't be blank error" do
          expect(response.body).to include(%(Title can&#39;t be blank))
        end

        it "uses turbo stream update action" do
          expect(response.body).to include(%(action="update"))
        end

        it "has media type turbo stream" do
          expect(response.media_type).to eq("text/vnd.turbo-stream.html")
        end

        it "updates the new lesson form" do
          expect(response.body).to include(ActionView::RecordIdentifier.dom_id(section, :replace_new_lesson_form))
        end
      end
    end
  end

  describe "#destroy" do
    context "signed in admin destroys a lesson" do
      before do
        sign_in admin
      end

      it "destroys the lesson" do
        expect(lesson).to be_present
        expect(Lesson.count).to eq(1)
        delete lesson_path(lesson)
        expect(Lesson.count).to eq(0)
      end

      it "destroys a lesson with completion present" do
        expect(lesson).to be_present
        expect(lesson_completion).to be_present
        expect(LessonCompletion.count).to eq(1)
        expect(Lesson.count).to eq(1)
        delete lesson_path(lesson)
        expect(LessonCompletion.count).to eq(0)
        expect(Lesson.count).to eq(0)
      end

      it "destroys a completed lesson during a section deletion" do
        expect(lesson).to be_present
        expect(section).to be_present
        expect(lesson_completion).to be_present
        expect(LessonCompletion.count).to eq(1)
        expect(Section.count).to eq(1)
        expect(Lesson.count).to eq(1)
        delete section_path(section)
        expect(Lesson.count).to eq(0)
        expect(Section.count).to eq(0)
        expect(LessonCompletion.count).to eq(0)
      end
    end
  end

  describe "#show" do
    let(:private_course) { Course.create!(title: "Title", published: false) }
    let(:private_section) { private_course.sections.create!(title: "Title", position: 0) }
    let(:private_lesson) { private_section.lessons.create!(title: "Title") }

    context "when the course is published" do
      context "for an anonymous user" do
        it "renders the page" do
          get lesson_path(lesson)
          expect(response).to have_http_status(:ok)
        end
      end
    end

    context "when the course is not published" do
      context "for an anonymous user" do
        it "is not visible" do
          get lesson_path(private_lesson)
          expect(response).to have_http_status(:not_found)
        end
      end

      context "for a signed in student" do
        before { sign_in student }
        it "is not visible" do
          get lesson_path(private_lesson)
          expect(response).to have_http_status(:not_found)
        end
      end

      context "for a signed in admin" do
        before { sign_in admin }
        it "is visible" do
          get lesson_path(private_lesson)
          expect(response).to have_http_status(:ok)
        end
      end
    end
  end
end
