class PatientsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid

  def index
    patients = Patient.all

    if params[:search].present?
      search_term = "%#{params[:search]}%"
      patients = patients.where("first_name ILIKE ? OR last_name ILIKE ? OR first_name ILIKE ?",
                              search_term, search_term, search_term)
    end

    if params[:gender].present?
      patients = patients.where(gender: params[:gender])
    end

    patients = filter_by_age(patients, params[:start_age], params[:end_age])

    limit = params[:limit].to_i || 10
    offset = params[:offset].to_i || 0

    patients = patients.limit(limit).offset(offset)

    render json: {
      patients: patients.as_json(include: :doctors),
    }
  end

  def filter_by_age(patients, start_age, end_age)
    today = Date.current

    if start_age.present?
      max_birth_date = today - start_age.to_i.years
      patients = patients.where("birthday <= ?", max_birth_date)
    end

    if end_age.present?
      min_birth_date = today - (end_age.to_i + 1).years + 1.day
      patients = patients.where("birthday >= ?", min_birth_date)
    end

    patients
  end

  def bmr
    patient = Patient.find(params[:id])
    calculator = BmrCalculator.new
    bmr = calculator.calculate(patient, params[:formula_name])

    PatientBmr.create!(bmr: bmr, patient_id: patient.id)

    render json: { bmr: bmr }.as_json()

  rescue ArgumentError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def bmr_history
    bmr_history = PatientBmr.where(patient_id: params[:id])

    limit = params[:limit].to_i || 10
    offset = params[:offset].to_i || 0

    bmr_history = bmr_history.limit(limit).offset(offset)

    render json: bmr_history
  end

  def bmi
    patient = Patient.find(params[:id])
    bmi_service = BmiApi.new
    bmi = bmi_service.get_bmi(patient)

    render json: { bmi: bmi }

  rescue StandardError => e
    render json: { error: e.message }, status: :unprocessable_entity
  end

  def show
    patient = Patient.find(params[:id])

    render json: patient.as_json(
      include: :doctors
    )
  end

  def create
    patient = Patient.new(patient_params)

    if patient.save
      if params[:doctor_id].present?
        DoctorPatient.create(doctor_id: params[:doctor_id], patient_id: patient.id)
      end

      render json: patient, status: :created
    else
      render json: { errors: patient.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    patient = Patient.find(params[:id])
    
    if patient.update(patient_params)

      if params[:doctor_id].present?
        DoctorPatient.create(doctor_id: params[:doctor_id], patient_id: patient.id)
      end

      render json: patient
    else
      render json: { errors: patient.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def assign_doctor
    patient = Patient.find(params[:id])
    doctor = Doctor.find(params[:doctor_id])

    doctor_patient = DoctorPatient.new(doctor: doctor, patient: patient)

    if doctor_patient.save
      render json: { message: "Врач успешно назначен пациенту" }
    else
      render json: { errors: doctor_patient.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def remove_doctor
    patient = Patient.find(params[:id])

    doctor_patient = DoctorPatient.find_by(
      patient_id: params[:id],
      doctor_id: params[:doctor_id]
    )

    if doctor_patient&.destroy
      render json: { message: "Врач успешно удален у пациента" }
    else
      render json: { error: "Связь не найдена или не удалена" }, status: :not_found
    end
  end

  def destroy
    patient = Patient.find(params[:id])
    patient.destroy
    head :no_content
  end

  def patient_params
    params.require(:patient).permit(
      :first_name, :last_name, :middle_name,
      :birthday, :gender, :weight, :height
    )
  end

  def record_not_found(exception)
    model_name = exception.model == 'Patient' ? 'Пациент' : 'Запись'
    render json: { error: "#{model_name} не найден" }, status: :not_found
  end

  def record_invalid(exception)
    render json: { error: exception.record.errors.full_messages }, status: :unprocessable_entity
  end
end