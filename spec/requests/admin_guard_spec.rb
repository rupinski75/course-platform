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
        it "does not create a course" do
          expect { post courses_path, params: { course: { title: "Course title" } } }
            .not_to change { Course.count }.from(0)
        end

        it "redirects to root path" do
          post courses_path, params: { course: { title: "Course title" } }
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a section" do
        it "does not create a section" do
          expect { post course_sections_path(course), params: { section: { title: "title", position: 0 } } }
            .not_to change { Section.count }.from(0)
        end

        it "redirects to the root path" do
          post course_sections_path(course), params: { section: { title: "title", position: 0 } }
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a lesson" do
        it "does not create a lesson" do
          expect { post section_lessons_path(section), params: { lesson: { title: "lesson" } } }
            .not_to change { Lesson.count }.from(0)
        end

        it "redirects to the root path" do
          post section_lessons_path(section), params: { lesson: { title: "lesson" } }
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end
    end

    describe "#update" do
      context "for a course" do
        it "does not update the course" do
          expect { patch course_path(course), params: { course: { title: "Course title updated" } } }
            .not_to change { course.reload.title }.from("title")
        end

        it "redirects to root path" do
          patch course_path(course), params: { course: { title: "Course title updated" } }
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a section" do
        it "does not update the section" do
          expect { patch section_path(section), params: { section: { title: "title updated", position: 0 } } }
            .not_to change { section.reload.title }.from("title")
        end

        it "redirects to the root path" do
          patch section_path(section), params: { section: { title: "title updated", position: 0 } }
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a lesson" do
        it "does not update the lesson" do
          expect { patch lesson_path(lesson), params: { lesson: { title: "lesson updated" } } }
            .not_to change { lesson.reload.title }.from("title")
        end

        it "redirects to the root path" do
          patch lesson_path(lesson), params: { lesson: { title: "lesson updated" } }
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end
    end

    describe "#destroy" do
      context "for a course" do
        it "does not delete the course" do
          expect { delete course_path(course) }
            .not_to change { Course.exists?(course.id) }.from(true)
        end

        it "redirects to root path" do
          delete course_path(course)
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a section" do
        it "does not delete the section" do
          expect { delete section_path(section) }
            .not_to change { Section.exists?(section.id) }.from(true)
        end

        it "redirects to the root path" do
          delete section_path(section)
          expect(response).to have_http_status(:redirect)
          expect(response).to redirect_to(root_path)
        end
      end

      context "for a lesson" do
        it "does not delete the lesson" do
          expect { delete lesson_path(lesson) }
            .not_to change { Lesson.exists?(lesson.id) }.from(true)
        end

        it "redirects to the root path" do
          delete lesson_path(lesson)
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
