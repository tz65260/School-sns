class SessionsController < ApplicationController
  def new
    if user_signed_in?
      redirect_to "/home"
      return
    end
  end
end