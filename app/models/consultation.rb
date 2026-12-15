class Consultation < ApplicationRecord
  belongs_to :user
  has_many :consultation_replies, dependent: :destroy
  has_many :consultation_recipients, dependent: :destroy
end