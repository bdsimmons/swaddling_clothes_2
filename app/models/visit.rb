class Visit < ApplicationRecord
  belongs_to :client
  belongs_to :user
  has_many :visit_items, dependent: :destroy
  has_many :items, through: :visit_items

  default_scope { order(id: :desc) }
end
