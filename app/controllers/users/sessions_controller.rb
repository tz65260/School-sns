class Users::SessionsController < Devise::SessionsController
  def new
    if user_signed_in?
      redirect_to "/home"
      return
    end

    super
  end

  def create
    login = params[:user][:login]
    password = params[:user][:password]

    # ユーザー名またはメールアドレスでユーザーを探す
    user = User.find_by(user_name: login)

    if user.nil?
      user = User.find_by(email: login)
    end

    # ユーザーが存在して、パスワードが正しいか確認
    if user && user.valid_password?(password)
      sign_in(:user, user)
      redirect_to "/home"
    else
      flash[:alert] = "ユーザー名またはメールアドレス、パスワードが違います"
      redirect_to root_path
    end
  end
end