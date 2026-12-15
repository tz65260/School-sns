class CreateConsultationReplies < ActiveRecord::Migration[8.0]
  def change
    create_table :consultation_replies do |t|
      t.references :consultation, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :content

      t.timestamps
    end
  end
end
