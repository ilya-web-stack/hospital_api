class PatientBmr < ApplicationRecord
  belongs_to :patient

  validates :bmr, presence: true, numericality: true
end
