class Child < ApplicationRecord
  belongs_to :client

  def age
    return nil unless date_of_birth
    ((Time.zone.now - date_of_birth.to_time) / 1.year.seconds).floor
  end

  def formatted_age
    return nil unless date_of_birth
    years = age
    if years < 2
      months = ((Time.zone.now - date_of_birth.to_time) / 1.month.seconds).floor
      "#{months} months"
    else
      "#{years} years"
    end
  end
end
