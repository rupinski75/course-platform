require "rails_helper"

RSpec.describe "Sections", type: :request do
  let(:course) { Course.create!(title: "Title", published: false) }
  let(:section) { course.sections.create!(title: "Title", position: 0) }
  let(:student) { User.create!(email: "student@email", password: "password", role: :student) }
  let(:admin) { User.create!(email: "admin@email", password: "password", role: :admin) }

  describe "#show" do
    context "when the course is not published" do
      context "for an anonymous user" do
        it "is not showing the section" do
          get section_path(section)
          expect(response).to have_http_status(:not_found)
        end
      end

      context "for a signed in student" do
        it "is not showing the section" do
          sign_in student
          get section_path(section)
          expect(response).to have_http_status(:not_found)
        end
      end

      context "for a signed in admin" do
        it "is showing the section" do
          sign_in admin
          get section_path(section)
          expect(response).to have_http_status(:ok)
        end
      end
    end
  end
end
