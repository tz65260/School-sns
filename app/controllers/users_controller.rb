class UsersController < ApplicationController
  def new
    @user = User.new
  end

  def create
    email = params[:user][:email]

    # 学校のメールアドレスかチェック
    unless email.end_with?("@ict.shimanet.ed.jp")
      @user = User.new(
        user_name: params[:user][:user_name],
        email: email,
        password: params[:user][:password],
        password_confirmation: params[:user][:password_confirmation],
        role: params[:user][:role]
      )

     flash.now[:alert] = ["学校のメールアドレスを使用してください"]
      render :new, status: :unprocessable_entity
      return
    end

    @user = User.new(
      user_name: params[:user][:user_name],
      email: email,
      password: params[:user][:password],
      password_confirmation: params[:user][:password_confirmation],
      role: params[:user][:role]
    )

    if @user.save
      redirect_to "/"
    else
      flash.now[:alert] = []

      if @user.errors.of_kind?(:user_name, :taken)
        flash.now[:alert] << "このユーザー名は既に使用されています"
      end

      if @user.errors.of_kind?(:email, :taken)
        flash.now[:alert] << "このメールアドレスは既に登録されています"
      end

      if @user.errors.of_kind?(:password, :too_short)
        flash.now[:alert] << "パスワードは6文字以上で入力してください"
      end

      if @user.errors.of_kind?(:password_confirmation, :confirmation)
        flash.now[:alert] << "パスワード確認が一致しません"
      end

      render :new, status: :unprocessable_entity
    end
  end

  def profile
    @user = current_user
  end

  def up
    @user = current_user

    if params[:icon_type].present?
      @user.update(icon_type: params[:icon_type])
    end

    redirect_to profile_path
  end
end