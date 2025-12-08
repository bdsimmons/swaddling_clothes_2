class Client < ApplicationRecord
  has_many :children, dependent: :destroy
  has_many :visits, dependent: :destroy

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :phone, uniqueness: { scope: [:first_name, :last_name], case_sensitive: false, message: "already exists for a client with this name" }, allow_blank: true

  def full_name
    "#{first_name} #{last_name}"
  end
end
