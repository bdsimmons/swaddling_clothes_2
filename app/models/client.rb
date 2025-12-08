class Client < ApplicationRecord
  has_many :children, dependent: :destroy
  has_many :visits, dependent: :destroy

  def full_name
    "#{first_name} #{last_name}"
  end
end
