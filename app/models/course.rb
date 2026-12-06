class Course < ApplicationRecord
  validates :title, presence: true
  has_many :sections, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :lessons, through: :sections
  has_many :lesson_completions, through: :lessons

  def self.visible_to(user)
    return all if user&.admin?
    where(published: true)
  end
end
