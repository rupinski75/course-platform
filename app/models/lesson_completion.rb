class LessonCompletion < ApplicationRecord
  belongs_to :user
  belongs_to :lesson

  validates :user_id, uniqueness: { scope: :lesson_id }

  after_commit :broadcast_toggle, on: [ :create, :destroy ]

  private

  def broadcast_toggle
    broadcast_replace_to [ user, :lesson_completions ],
      target: ActionView::RecordIdentifier.dom_id(lesson, :completion_toggle),
      partial: "lessons/completion_toggle",
      locals: { lesson: lesson, current_user: user }
  end
end
