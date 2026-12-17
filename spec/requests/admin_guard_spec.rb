require "rails_helper"

RSpec.describe "Admin requests guard", type: :request do
  let(:student) { User.create!(email: "student@student.com", password: "password") }
  let(:course) { Course.create!(title: "title") }
  let(:section) { course.sections.create!(title: "title", position: 0) }
  let(:lesson) { section.lessons.create!(title: "title") }

  context "when a student makes a request to an authoring route" do
    before { sign_in student }

    describe "#create" do
      context "for a course" do
        before { post courses_path, params: { course: { title: "Course title" } } }

        it "does not create an object and redirects" do
          expect(Course.count).to eq(0)
        end

        it "redirects to root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a section" do
        before { post course_sections_path(course), params: { section: { title: "title", position: 0 } } }

        it "does not create a section" do
          expect(Section.count).to eq(0)
        end

        it "redirects to the root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a lesson" do
        before { post section_lessons_path(section), params: { lesson: { title: "lesson" } } }

        it "does not create a lesson" do
          expect(Lesson.count).to eq(0)
        end

        it "redirects to the root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end
    end

    describe "#update" do
      context "for a course" do
        before { patch course_path(course), params: { course: { title: "Course title updated" } } }

        it "does not update the course" do
          expect(course.reload.title).to eq("title")
        end

        it "redirects to root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a section" do
        before { patch section_path(section), params: { section: { title: "title updated", position: 0 } } }

        it "does not update the section" do
          expect(section.reload.title).to eq("title")
        end

        it "redirects to the root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a lesson" do
        before { patch lesson_path(lesson), params: { lesson: { title: "lesson updated" } } }

        it "does not update the lesson" do
          expect(lesson.reload.title).to eq("title")
        end

        it "redirects to the root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end
    end

    describe "#destroy" do
      context "for a course" do
        before { delete course_path(course) }

        it "does not delete the course" do
          expect(course.reload).to be_present
        end

        it "redirects to root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a section" do
        before { delete section_path(section) }

        it "does not delete the section" do
          expect(section.reload).to be_present
        end

        it "redirects to the root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a lesson" do
        before { delete lesson_path(lesson) }

        it "does not delete the lesson" do
          expect(lesson.reload).to be_present
        end

        it "redirects to the root path" do
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end
    end
  end

  context "not logged in user making POST request to an authoring route" do
    it "does not create an object and redirects" do
      post courses_path, params: { course: { title: "Course title" } }
      expect(Course.count).to eq(0)
      expect(response).to have_http_status(:redirect)
    end
  end
end
