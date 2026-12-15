class WritingRestrictionSettingsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_teacher

  def edit
    @setting = WritingRestrictionSetting.current
  end

  def update
    @setting = WritingRestrictionSetting.current

    if @setting.update(setting_params)
      redirect_to edit_writing_restriction_settings_path,
                  notice: "時間制限の設定を保存しました"
    else
      flash.now[:alert] = "設定を保存できませんでした"
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def require_teacher
    unless current_user.teacher?
      redirect_to home_path, alert: "先生のみ設定を変更できます"
    end
  end

  def setting_params
    params.require(:writing_restriction_setting).permit(
      :start_hour,
      :start_minute,
      :end_hour,
      :end_minute,
      :weekdays_only
    )
  end
end