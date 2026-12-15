class CreateWritingRestrictionSettings < ActiveRecord::Migration[8.0]
  def change
    create_table :writing_restriction_settings do |t|
      t.integer :start_hour
      t.integer :start_minute
      t.integer :end_hour
      t.integer :end_minute
      t.boolean :weekdays_only

      t.timestamps
    end
  end
end
