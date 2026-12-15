class User < ApplicationRecord
  devise :database_authenticatable,
         :registerable,
         :recoverable,
         :rememberable,
         :validatable

  has_many :comments
  has_many :likes, dependent: :destroy
  has_one_attached :icon

  validates :user_name, uniqueness: true
  
after_initialize :set_default_icon_type, if: :new_record?

def set_default_icon_type
  self.icon_type ||= "none"
end

  def teacher?
  role == "teacher"
end

def student?
  role == "student"
end
end