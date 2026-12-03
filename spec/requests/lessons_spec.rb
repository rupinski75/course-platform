require "rails_helper"

RSpec.describe "Lessons", type: :request do
  let(:course)  { Course.create!(title: "Course title") }
  let(:section) { course.sections.create!(title: "Section title") }
  let(:lesson)  { section.lessons.create!(title: "Lesson") }
  let(:admin) { User.create!(email: "admin@email", password: "password", role: :admin) }


  context "when an anonymous user opens the lesson" do
    it "renders the page" do
      get lesson_path(lesson)
      expect(response).to have_http_status(:ok)
    end
  end

  context "#new" do
    context "signed_in admin gets a new lesson page" do
      it "returns a new lesson form" do
        sign_in admin
        get new_section_lesson_path(section)
        expect(response).to have_http_status(:ok)
      end
    end
  end

  context "#create" do
    context "signed_in admin creates a lesson on lessons/new" do
      it "creates a lesson and redirects to the fallback" do
        sign_in admin
        post section_lessons_path(section), params: { lesson: { title: "standalone" } }
        expect(Lesson.count).to eq(1)
        expect(response).to redirect_to(Lesson.first)
      end
    end

    context "signed_in admin creates a lesson via inline section form" do
      before do
        sign_in admin
        post section_lessons_path(section), params: { via: "inline", lesson: { title: "inline" } },
                                           headers: { "Accept" => "text/vnd.turbo-stream.html" }
      end

      it "creates a lesson" do
        expect(Lesson.count).to eq(1)
      end

      it "has media type turbo stream" do
        expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      end

      it "appends the lesson to the section's lesson list" do
        expect(response.body).to include("#{Lesson.last.id}")
      end

      it "replaces a new lesson form for a blank one" do
        expect(response.body).to include("replace_new_lesson_form")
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

      it "prevents a lesson creation" do
        expect(Lesson.count).to eq(0)
      end

      it "shows an title can't be blank error" do
        expect(response.body).to include(%(Title can&#39;t be blank))
      end
    end
  end
end
