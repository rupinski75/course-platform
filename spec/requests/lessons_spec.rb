require "rails_helper"

RSpec.describe "Lessons", type: :request do
  let(:course)  { Course.create!(title: "Course title") }
  let(:section) { course.sections.create!(title: "Section title") }
  let(:lesson)  { section.lessons.create!(title: "Lesson") }

  context "when an anonymous user opens the lesson" do
    it "renders the page" do
      get lesson_path(lesson)
      expect(response).to have_http_status(:ok)
    end
  end
end
