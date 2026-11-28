require "rails_helper"

RSpec.describe "Lesson model" do
  describe "Markdown to HTML rendering" do
    let(:course)  { Course.create!(title: "Course") }
    let(:section) { course.sections.create!(title: "Section") }
    let(:lesson)  { section.lessons.create!(title: "Lesson", content: content) }
    let(:content) { "# Title" }

    it "returns html safe output" do
      expect(lesson.rendered_content).to be_html_safe
    end

    context "when the lesson markdown content is a  heading" do
      it "offsets the heading one level down" do
        html_lesson_content = lesson.rendered_content
        expect(html_lesson_content).to match(/<h2[ >]/)
      end
    end

    context "when the lesson markdown content is nil" do
      let(:content) { nil }

      it "returns nil" do
        html_lesson_content = lesson.rendered_content
        expect(html_lesson_content).to eq(nil)
      end
    end

    context "when the lesson markdown content includes a <script> tag" do
      let(:content) { "<script>alert('x!')</script>" }

      it "strips the <script> tag" do
        html_lesson_content = lesson.rendered_content
        expect(html_lesson_content).not_to include("<script>")
      end
    end
  end

  describe "Lesson#next_lesson" do
    let(:course)  { Course.create!(title: "Course") }
    let(:section) { course.sections.create!(title: "Section", position: 0) }

    context "when the next lesson is present in the same section" do
      it "returns the next lesson" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        lesson_second = section.lessons.create!(title: "Second", position: 1)
        expect(lesson_first.next_lesson).to eq(lesson_second)
      end
    end

    context "when the next lesson is present in the next section" do
      it "returns the next lesson" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        section_second = course.sections.create!(title: "second", position: 1)
        lesson_second = section_second.lessons.create!(title: "Second", position: 1)
        expect(lesson_first.next_lesson).to eq(lesson_second)
      end
    end

    context "when it is the last lesson of the course" do
      it "returns nil" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        expect(lesson_first.next_lesson).to be_nil
      end
    end

    context "when the next lesson is not last and was removed" do
      it "returns the next lesson after the deleted one" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        lesson_second = section.lessons.create!(title: "Second", position: 1)
        lesson_third = section.lessons.create!(title: "Third", position: 2)
        lesson_second.destroy!
        expect(lesson_first.next_lesson).to eq(lesson_third)
      end
    end
  end

  describe "Lesson#previous_lesson" do
    let(:course)  { Course.create!(title: "Course") }
    let(:section) { course.sections.create!(title: "Section", position: 0) }

    context "when the previous lesson is present in the same section" do
      it "returns the previous lesson" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        lesson_second = section.lessons.create!(title: "Second", position: 1)
        expect(lesson_second.previous_lesson).to eq(lesson_first)
      end
    end

    context "when the previous lesson is present in the previous section" do
      it "returns the previous lesson" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        section_second = course.sections.create!(title: "second", position: 1)
        lesson_second = section_second.lessons.create!(title: "Second", position: 1)
        expect(lesson_second.previous_lesson).to eq(lesson_first)
      end
    end

    context "when it is the first lesson of the course" do
      it "returns nil" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        expect(lesson_first.previous_lesson).to be_nil
      end
    end

    context "when the previous lesson is not first and was removed" do
      it "returns the previous lesson before the deleted one" do
        lesson_first = section.lessons.create!(title: "First", position: 0)
        lesson_second = section.lessons.create!(title: "Second", position: 1)
        lesson_third = section.lessons.create!(title: "Third", position: 2)
        lesson_second.destroy!
        expect(lesson_third.previous_lesson).to eq(lesson_first)
      end
    end
  end
end
