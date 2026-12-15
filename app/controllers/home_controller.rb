class HomeController < ApplicationController
  before_action :authenticate_user!

def index
  if params[:keyword].present?
    @posts = Post.where("content LIKE ?", "%#{params[:keyword]}%")
                 .order(pinned: :desc, created_at: :desc)
  else
    @posts = Post.all.order(pinned: :desc, created_at: :desc)
  end

  @notifications = []
  cleared_at = session[:notifications_cleared_at]

  # ========================================
  # 生徒側の通知
  # ========================================
  if current_user.student?

    @posts.each do |post|
      if post.user_name == current_user.user_name

        # いいね通知
        new_likes = post.likes.where.not(user: current_user)

        if cleared_at
          new_likes = new_likes.where("likes.created_at > ?", cleared_at)
        end

        if new_likes.any?
          @notifications << "👍 あなたの投稿に#{new_likes.count}件の反応があります"
        end

        # コメント通知
        new_comments = post.comments.where.not(user: current_user)

        if cleared_at
          new_comments = new_comments.where("comments.created_at > ?", cleared_at)
        end

        if new_comments.any?
          @notifications << "💬 あなたの投稿に#{new_comments.count}件のコメントがあります"
        end
      end
    end

    # 相談への返信通知
    consultations = Consultation.where(user: current_user)

    consultations.each do |consultation|
      replies = consultation.consultation_replies

      if cleared_at
        replies = replies.where("consultation_replies.created_at > ?", cleared_at)
      end

      if replies.any?
        @notifications << "🆘 相談・報告に#{replies.count}件の返信があります"
      end
    end

  # ========================================
  # 先生側の通知
  # ========================================
  elsif current_user.teacher?

    @posts.each do |post|
      # 自分が投稿した「お知らせ」だけ
      next unless post.user_name == current_user.user_name
      next unless post.post_type == "お知らせ"

      # 新しい反応
      new_likes = post.likes.where.not(user: current_user)

      if cleared_at
        new_likes = new_likes.where("likes.created_at > ?", cleared_at)
      end

      if new_likes.any?
        @notifications << "👍 「#{post.content.truncate(20)}」に#{new_likes.count}件の反応があります"
      end

      # 新しい返信
      new_comments = post.comments.where.not(user: current_user)

      if cleared_at
        new_comments = new_comments.where("comments.created_at > ?", cleared_at)
      end

      if new_comments.any?
        @notifications << "💬 「#{post.content.truncate(20)}」に#{new_comments.count}件の返信があります"
      end
    end

    # 自分宛ての相談・報告
    recipient_consultations = ConsultationRecipient
      .where(user: current_user)
      .includes(:consultation)

    recipient_consultations.each do |recipient|
      consultation = recipient.consultation

      if cleared_at.nil? || consultation.created_at > cleared_at
        @notifications << "🆘 #{consultation.user.user_name}さんから相談・報告が届いています"
      end
    end
  end
end
def posts
  if params[:keyword].present?
    @posts = Post.where(post_type: "交流")
                 .where("content LIKE ?", "%#{params[:keyword]}%")
                 .order(pinned: :desc, created_at: :desc)
  else
    @posts = Post.where(post_type: "交流")
                 .order(pinned: :desc, created_at: :desc)
  end
end

def announcements
  if params[:keyword].present?
    @posts = Post.where(post_type: "お知らせ")
                 .where("content LIKE ?", "%#{params[:keyword]}%")
                 .order(created_at: :desc)
  else
    @posts = Post.where(post_type: "お知らせ")
                 .order(created_at: :desc)
  end
end

def create_announcement
  # 書き込み制限を確認
  if WritingRestrictionSetting.current.restricted_now?
    flash[:alert] = "現在は書き込み制限時間のため、投稿できません"
    redirect_to "/announcements"
    return
  end

  # 先生かどうかを確認
  unless current_user.teacher?
    flash[:alert] = "お知らせを投稿できるのは先生だけです"
    redirect_to "/announcements"
    return
  end

  # 入力内容を取得
  message = params[:message].to_s

  # 空欄・スペースだけの投稿を防ぐ
  if message.strip.empty?
    flash[:alert] = "お知らせを入力してください"
    redirect_to "/announcements"
    return
  end

  # NGワードを確認
  if NG_WORDS.any? { |word| message.include?(word) }
    flash[:alert] = "不適切な言葉が含まれています"
    redirect_to "/announcements"
    return
  end

  # お知らせを作成
  post = Post.new(
    user_name: current_user.user_name,
    content: message,
    post_type: "お知らせ"
  )

  # 画像が選択されていたら添付
  if params[:image].present?
    post.images.attach(params[:image])
  end

  # 保存できたか確認
  if post.save
    redirect_to "/announcements", notice: "お知らせを投稿しました"
  else
    redirect_to "/announcements",
                alert: "お知らせを投稿できませんでした"
  end
end



def create_post
  if WritingRestrictionSetting.current.restricted_now?
    flash[:alert] = "現在は書き込み制限時間のため、投稿できません"
    redirect_to "/posts"
    return
  end

  message = params[:message].to_s

  # 空欄・スペースだけの投稿を防ぐ
  if message.strip.empty?
    flash[:alert] = "メッセージを入力してください"
    redirect_to "/posts"
    return
  end

  # NGワードチェック
  if NG_WORDS.any? { |word| message.include?(word) }
    flash[:alert] = "不適切な言葉が含まれています"
    redirect_to "/posts"
    return
  end

  post = Post.new(
    user_name: current_user.user_name,
    content: message,
    post_type: "交流"
  )

  if params[:image].present?
    post.images.attach(params[:image])
  end

  post.save

  redirect_to "/posts"
end


  def create
  if WritingRestrictionSetting.current.restricted_now?
    flash[:alert] = "現在は書き込み制限時間のため、投稿できません"
    redirect_back fallback_location: home_path
    return
  end

  message = params[:message]

  if NG_WORDS.any? { |word| message.include?(word) }
    flash[:alert] = "不適切な言葉が含まれています"
    redirect_to "/home"
    return
  end

  post = Post.new(
  user_name: current_user.user_name,
  content: message,
  post_type: current_user.teacher? ? "お知らせ" : "交流"
)

  if params[:image].present?
    post.image.attach(params[:image])
  end

  post.save

  redirect_back fallback_location: home_path
end
  def destroy
    post = Post.find(params[:id])

    if post.user_name == current_user.user_name
     post.destroy
    end

    redirect_back fallback_location: home_path
  end
 def edit
  @post = Post.find(params[:id])

  unless @post.user_name == current_user.user_name
    redirect_to home_path, alert: "編集できません"
    return
  end
end

def update
  @post = Post.find(params[:id])

  unless @post.user_name == current_user.user_name
    redirect_to home_path, alert: "編集できません"
    return
  end

  content = params[:content].to_s

  # 空欄チェック
  if content.strip.empty?
    flash[:alert] = "投稿内容を入力してください"
    redirect_to edit_post_path(@post)
    return
  end

  # NGワードチェック
  if NG_WORDS.any? { |word| content.include?(word) }
    flash[:alert] = "不適切な言葉が含まれています"
    redirect_to edit_post_path(@post)
    return
  end

  # 投稿内容を更新
  if @post.update(content: content)

    # 画像が選択されていたら変更
    if params[:image].present?
      @post.image.attach(params[:image])
    end

    # 投稿の種類によって戻り先を変更
    if @post.post_type == "交流"
      redirect_to posts_path, notice: "投稿を更新しました"
    else
      redirect_to announcements_path, notice: "お知らせを更新しました"
    end

  else
    flash[:alert] = "更新できませんでした"
    redirect_to edit_post_path(@post)
  end
end
def pin
  @post = Post.find(params[:id])

  if current_user.teacher?
    @post.update(pinned: !@post.pinned)
  end

  redirect_to home_path
end
  def like
  @post = Post.find(params[:id])

  like = @post.likes.find_by(user: current_user)

  if like
    like.destroy
  else
    @post.likes.create(user: current_user)
  end

  respond_to do |format|
    format.turbo_stream
    format.html { redirect_back fallback_location: home_path }
  end
end
def clear_notifications
  session[:notifications_cleared_at] = Time.current
  redirect_to home_path
end
end