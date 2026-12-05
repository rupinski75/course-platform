class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  enum :role, { student: 0, admin: 1 }

  has_many :enrollments, dependent: :destroy
  has_many :lesson_completions, dependent: :destroy
  has_many :enrolled_courses, through: :enrollments, source: :course

  def course_progress(course)
    lesson_count = course.lessons.count
    completed_count = lesson_completions.where(lesson_id: course.lessons).count
    { completed_count: completed_count, lesson_count: lesson_count }
  end

  def next_lesson(course)
    completed_lessons_ids = lesson_completions.pluck(:lesson_id)
    Lesson.joins(:course).where(course: { id: course }).where.not(id: completed_lessons_ids)
      .order(sections: { position: :asc })
      .order(lessons: { position: :asc }).first
  end

  def enrolled?(course)
    enrolled_courses.where(id: course).exists?
  end
end
