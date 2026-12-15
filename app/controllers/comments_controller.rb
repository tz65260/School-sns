
class CommentsController < ApplicationController
  before_action :authenticate_user!

  def create
  if WritingRestrictionSetting.current.restricted_now?
    flash[:alert] = "現在は書き込み制限時間のため、コメントを送信できません"
    redirect_back fallback_location: posts_path
    return
  end

    content = params[:content]

    # NGワードを確認する
    if NG_WORDS.any? { |word| content.to_s.include?(word) }
      flash[:alert] = "不適切な言葉が含まれています"
      redirect_back fallback_location: home_path
      return
    end

    @post = Post.find(params[:id])

    # コメントを保存する
    @post.comments.create(
      content: content,
      user: current_user
    )

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_back fallback_location: posts_path }
    end
  end

  def edit
    @comment = Comment.find(params[:id])

    unless @comment.user == current_user
      redirect_back fallback_location: home_path
      return
    end
  end

def update
  @comment = Comment.find(params[:id])

  unless @comment.user == current_user
    redirect_to posts_path, alert: "編集できません"
    return
  end

  content = params[:content].to_s

  # 空欄チェック
  if content.strip.empty?
    flash[:alert] = "コメントを入力してください"
    redirect_to edit_comment_path(@comment)
    return
  end

  # NGワードチェック
  if NG_WORDS.any? { |word| content.include?(word) }
    flash[:alert] = "不適切な言葉が含まれています"
    redirect_to edit_comment_path(@comment)
    return
  end

  if @comment.update(content: content)

    if @comment.post.post_type == "交流"
      redirect_to posts_path, notice: "コメントを更新しました"
    else
      redirect_to announcements_path, notice: "コメントを更新しました"
    end

  else
    flash[:alert] = "コメントを更新できませんでした"
    redirect_to edit_comment_path(@comment)
  end
end

  def destroy
    comment = Comment.find(params[:id])

    if comment.user == current_user
      comment.destroy
    end

    redirect_back fallback_location: home_path
  end
end
