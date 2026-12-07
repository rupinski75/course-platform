class Lesson < ApplicationRecord
  belongs_to :section
  has_one :course, through: :section
  has_many :lesson_completions, dependent: :destroy

  validates :title, presence: true

  before_create :set_default_position

   def rendered_content
     unless content.blank?
      sanitizer = Rails::Html::SafeListSanitizer.new
      html_tags = %w[h1 h2 h3 h4 h5 h6 p strong em a ul ol li code pre blockquote table thead tbody tr td th sup]
      html_content = Kramdown::Document.new(content, input: "GFM", header_offset: 1).to_html
      sanitizer.sanitize(html_content, tags: html_tags, attributes: %w[href]).html_safe
     end
  end

   def next_lesson
     all_course_lessons_asc.drop_while { |lesson| lesson != self }.second
   end

   def previous_lesson
     all_course_lessons_asc.reverse.drop_while { |lesson| lesson != self }.second
   end

   def self.visible_to(user)
     joins(:section).merge(Section.visible_to(user))
   end

  private

  def set_default_position
    if self.position.blank?
      parent = self.section
      self.position = parent.lessons.maximum(:position).to_i + 1
    end
  end

  def all_course_lessons_asc
     Lesson.joins(:course)
           .where(course: { id: course })
           .order(sections: { position: :asc })
           .order(lessons: { position: :asc })
  end
end
