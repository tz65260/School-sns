class Report < ApplicationRecord
  belongs_to :post, optional: true
  belongs_to :user

  validates :reason, presence: true
end