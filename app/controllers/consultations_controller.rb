class ConsultationsController < ApplicationController
  before_action :authenticate_user!

  def index
  @teachers = User.where(role: "teacher").order(:user_name)

  if current_user.teacher?
    @consultations = Consultation.includes(:user, :consultation_replies)
                                 .order(created_at: :desc)
  else
    @consultations = Consultation.where(user: current_user)
                                 .includes(:consultation_replies)
                                 .order(created_at: :desc)
  end
end

  def create
  if current_user.student?
    consultation = Consultation.create(
      user: current_user,
      content: params[:content]
    )

    # 選択された先生を保存
    teacher_ids = params[:teacher_ids] || []

    teacher_ids.each do |teacher_id|
      teacher = User.find_by(id: teacher_id, role: "teacher")

      if teacher
        consultation.consultation_recipients.create(
          user: teacher
        )
      end
    end

    flash[:notice] = "相談・報告を送信しました"
  end

  redirect_to home_path
end

  def create_reply
    if current_user.teacher?
      consultation = Consultation.find(params[:id])

      consultation.consultation_replies.create(
        user: current_user,
        content: params[:content]
      )
    end

    redirect_to consultations_path
  end
end