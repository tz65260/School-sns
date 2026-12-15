
class ReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_teacher, only: [:index, :resolve]

  def index
  @reports = Report.where(status: "未確認")
                   .order(created_at: :asc)
  end

  def resolved
  @reports = Report.where(status: "対応済み")
                   .order(created_at: :asc)
  end

  def new
    @post = Post.find(params[:post_id])
  end

  def create
    post = Post.find(params[:post_id])

    Report.create!(
      post: post,
      user: current_user,
      reason: params[:reason],
      status: "未確認",
      reported_user_name: post.user_name,
      reported_content: post.content,
      reported_created_at: post.created_at
    )

    redirect_back fallback_location: home_path
  end
  def resolve
  report = Report.find(params[:id])

  report.update!(status: "対応済み")

  redirect_to reports_path, notice: "通報を対応済みにしました"
end
  private

  def require_teacher
    unless current_user.teacher?
      redirect_to home_path, alert: "先生のみ通報履歴を確認できます"
    end
  end
end
