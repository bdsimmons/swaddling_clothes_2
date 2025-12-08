class Item < ApplicationRecord
  belongs_to :category
  has_many :visit_items, dependent: :destroy
  has_many :visits, through: :visit_items

  scope :available, -> { where(available: true) }
end
