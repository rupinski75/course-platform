require "rails_helper"

RSpec.describe User do
  let(:course) { Course.create!(title: "Course") }
  let(:section) { course.sections.create!(title: "Section", position: 0) }
  let(:user) { User.create!(email: "email@email", password: "password") }
  let(:lesson) { section.lessons.create!(title: "Lesson title") }

  describe "#course_progress" do
    it "returns completed and total lesson counts of that course" do
      user = User.create!(email: "email@email.com", password: "password")
      course1 = Course.create!(title: "Course 1 title")
      course1_section = course1.sections.create!(title: "section")
      5.times do |i|
        course1_section.lessons.create!(title: "title #{i}")
      end
      course2 = Course.create!(title: "Course 2 title")
      course2_section = course2.sections.create!(title: "section")
      5.times do |i|
        course2_section.lessons.create!(title: "title #{i}")
      end
      user.lesson_completions.create!(lesson: course1_section.lessons.first)
      user.lesson_completions.create!(lesson: course1_section.lessons.last)
      expect(user.course_progress(course1)).to eq(completed_count: 2, lesson_count: 5)
    end

    it "does not count another course's completions" do
      user = User.create!(email: "email@email.com", password: "password")
      course1 = Course.create!(title: "Course 1 title")
      course1_section = course1.sections.create!(title: "section")
      5.times do |i|
        course1_section.lessons.create!(title: "title #{i}")
      end
      course2 = Course.create!(title: "Course 2 title")
      course2_section = course2.sections.create!(title: "section")
      5.times do |i|
        course2_section.lessons.create!(title: "title #{i}")
      end
      user.lesson_completions.create!(lesson: course1_section.lessons.first)
      user.lesson_completions.create!(lesson: course1_section.lessons.last)
      user.lesson_completions.create!(lesson: course2_section.lessons.first)
      expect(user.course_progress(course1)).to eq(completed_count: 2, lesson_count: 5)
      expect(user.course_progress(course2)).to eq(completed_count: 1, lesson_count: 5)
    end
  end

  describe "#next_lesson" do
    let(:course) { Course.create!(title: "Course") }
    let(:section) { course.sections.create!(title: "Section", position: 0) }
    let(:user) { User.create!(email: "email@email", password: "password") }

    context "when a user has no completed lessons in a course" do
      it "returns the first lesson" do
        lesson = section.lessons.create!(title: "Lesson")
        expect(user.next_lesson(course)).to eq(lesson)
      end
    end

    context "when a user has completed the first lesson of a course" do
      it "returns a second lesson" do
        lesson_first = section.lessons.create!(title: "Lesson first")
        lesson_second = section.lessons.create!(title: "Lesson second")
        user.lesson_completions.create!(user: user, lesson: lesson_first)
        expect(user.next_lesson(course)).to eq(lesson_second)
      end
    end

    context "when a user has multiple uncompleted lessons and at least one between two completed" do
      it "returns the first uncompleted lesson" do
        lesson_first = section.lessons.create!(title: "Lesson first")
        lesson_second = section.lessons.create!(title: "Lesson second")
        lesson_third = section.lessons.create!(title: "Lesson third")
        lesson_fourth = section.lessons.create!(title: "Lesson fourth")
        user.lesson_completions.create!(user: user, lesson: lesson_first)
        user.lesson_completions.create!(user: user, lesson: lesson_third)
        expect(user.next_lesson(course)).to eq(lesson_second)
      end
    end

    context "when a user has completed all lessons in a course" do
      it "returns nil" do
        lesson_first = section.lessons.create!(title: "Lesson first")
        user.lesson_completions.create!(user: user, lesson: lesson_first)
        expect(user.next_lesson(course)).to be_nil
      end
    end

    context "when the following unfinished lesson has a higher position than the first lesson of the next section" do
      it "returns the lesson in the current section before stepping to the next" do
        section_second = course.sections.create!(title: "Section second", position: 1)
        lesson_first = section.lessons.create!(title: "Lesson first")
        lesson_second = section.lessons.create!(title: "Lesson second")
        lesson_third = section_second.lessons.create!(title: "Lesson third")
        user.lesson_completions.create!(user: user, lesson: lesson_first)
        expect(user.next_lesson(course)).to eq(lesson_second)
      end
    end
  end

  describe "#destroy" do
    context "when a user has no dependents" do
      it "deletes a user" do
        expect { user.destroy! }.to change { User.exists?(user.id) }.from(true).to(false)
      end
    end

    context "when a user has an enrollment" do
      let(:enrollment) { course.enrollments.create!(user: user) }

      it "deletes a user with dependent enrollment" do
        expect { user.destroy! }
          .to change { User.exists?(user.id) }.from(true).to(false)
          .and change { Enrollment.exists?(enrollment.id) }.from(true).to(false)
      end
    end

    context "when a user has a completed lesson" do
      let(:completed_lesson) { lesson.lesson_completions.create!(user: user) }

      it "deletes a user with dependent lesson_completion" do
        expect { user.destroy! }
          .to change { User.exists?(user.id) }.from(true).to(false)
          .and change { LessonCompletion.exists?(completed_lesson.id) }.from(true).to(false)
      end
    end
  end
end
