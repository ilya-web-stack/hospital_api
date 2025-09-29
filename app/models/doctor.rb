class Doctor < ApplicationRecord
  has_many :doctor_patients, dependent: :destroy
  has_many :patients, through: :doctor_patients

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :middle_name, presence: false
end
