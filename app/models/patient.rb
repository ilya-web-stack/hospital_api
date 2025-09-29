class Patient < ApplicationRecord
  has_many :doctor_patients, dependent: :destroy
  has_many :doctors, through: :doctor_patients
  has_many :patient_bmrs

  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :middle_name, presence: false
  validates :birthday, presence: true
  validates :gender, presence: true, inclusion: {
    in: ['Мужской', 'Женский'],
    message: "должен быть либо 'Мужской', либо 'Женский'"
  }
  validates :height, presence: true, numericality: { only_integer: true }
  validates :weight, presence: true, numericality: { only_integer: true }

  validate :unique_name_and_birthday

  def age
    return nil unless birthday
    now = Time.now.utc.to_date
    now.year - birthday.year - (now.month > birthday.month || (now.month == birthday.month && now.day >= birthday.day) ? 0 : 1)
  end

  private
  def unique_name_and_birthday
    existing_patient = Patient.where(
      first_name: first_name,
      last_name: last_name,
      middle_name: middle_name,
      birthday: birthday
    ).where.not(id: id).first

    if existing_patient
      errors.add(:base, 'Пациент с такими именем, фамилией, отчеством и датой рождения уже существует')
    end
  end
end

