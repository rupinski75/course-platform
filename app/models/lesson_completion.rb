class LessonCompletion < ApplicationRecord
  belongs_to :user
  belongs_to :lesson

  validates :user_id, uniqueness: { scope: :lesson_id }

  after_commit :broadcast_toggle, on: [ :create, :destroy ]
  after_commit :broadcast_toggle_small, on: [ :create, :destroy ]

  private

  def broadcast_toggle
    completed = persisted?
    broadcast_replace_to [ user, :lesson_completions ],
      target: ActionView::RecordIdentifier.dom_id(lesson, :completion_toggle),
      partial: "lessons/completion_toggle",
      locals: { lesson: lesson, completed: completed }
  end

  def broadcast_toggle_small
    completed = persisted?
    broadcast_replace_to [ user, :lesson_completions ],
      target: ActionView::RecordIdentifier.dom_id(lesson, :completion_toggle_small),
      partial: "lessons/completion_toggle_small",
      locals: { lesson: lesson, completed: completed }
  end
end
