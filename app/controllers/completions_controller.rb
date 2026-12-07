class CompletionsController < ApplicationController
  before_action :authenticate_user!
  before_action :setup_lesson
  before_action :require_enrollment

  def create
    @lesson_completion = current_user.lesson_completions.new(lesson: @lesson)
    if @lesson_completion.save
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to lesson_path(@lesson), notice: "Lesson marked as completed!" }
      end
    else
      redirect_to lesson_path(@lesson), alert: "Lesson already completed!"
    end
  rescue ActiveRecord::RecordNotUnique
    redirect_to lesson_path(@lesson), alert: "Lesson already completed!"
  end

  def destroy
    @lesson_completion = current_user.lesson_completions.find_by(lesson: @lesson)
    if @lesson_completion&.destroy
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to lesson_path(@lesson), notice: "Completion removed!" }
      end
    else
      redirect_to lesson_path(@lesson), alert: "This lesson was not completed"
    end
  end

  private

  def setup_lesson
    @lesson = Lesson.visible_to(current_user).find(params.expect(:lesson_id))
  end

  def require_enrollment
    unless current_user.enrolled?(@lesson.course)
      redirect_back_or_to lesson_path(@lesson), alert: "Enroll in this course to track progress"
    end
  end
end
