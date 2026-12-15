class WritingRestrictionSetting < ApplicationRecord
  # 現在の時間制限設定を取得する
  # 設定がまだなければ初期設定を作成する
  def self.current
    first_or_create!(
      start_hour: 8,
      start_minute: 40,
      end_hour: 15,
      end_minute: 30,
      weekdays_only: true
    )
  end
  def restricted_now?
  # 現在の日時を取得する
  now = Time.zone.now

  # 平日（月曜日〜金曜日）か確認する
  weekday = now.wday >= 1 && now.wday <= 5

  # 現在の時刻を「分」に変換する
  current_minutes = now.hour * 60 + now.min

  # 制限開始時刻を「分」に変換する
  start_minutes = start_hour * 60 + start_minute

  # 制限終了時刻を「分」に変換する
  end_minutes = end_hour * 60 + end_minute

  # 平日だけの設定で、土日なら制限しない
  return false if weekdays_only? && !weekday

  # 設定された時間内なら制限する
  current_minutes >= start_minutes &&
    current_minutes < end_minutes
  end
end