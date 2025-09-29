class DoctorsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid

  def index
    doctors = Doctor.all

    limit = params[:limit].to_i || 10
    offset = params[:offset].to_i || 0

    doctors = doctors.limit(limit).offset(offset)

    render json: {
      doctors: doctors.as_json(),
    }
  end

  def show
    doctor = Doctor.find(params[:id])

    render json: doctor.as_json(
      include: :patients
    )
  end

  def create
    doctor = Doctor.new(doctor_params)

    if doctor.save
      render json: doctor, status: :created

    else
      render json: { errors: doctor.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    doctor = Doctor.find(params[:id])

    if doctor.update(doctor_params)
      render json: doctor
    else
      render json: { errors: doctor.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    doctor = Doctor.find(params[:id])
    doctor.destroy
    head :no_content
  end

  def doctor_params
    params.require(:doctor).permit(:first_name, :last_name, :middle_name)
  end

  def record_not_found
    render json: { error: "Врач не найден" }, status: :not_found
  end

  def record_invalid(exception)
    render json: { error: exception.record.errors.full_messages }, status: :unprocessable_entity
  end
end