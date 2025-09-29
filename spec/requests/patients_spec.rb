require 'swagger_helper'

RSpec.describe 'Patients API', type: :request do
  path '/patients' do
    get 'Получить список пациентов' do
      tags 'Пациенты'
      produces 'application/json'

      parameter name: :search, in: :query, type: :string, required: false, description: 'Поиск по имени'
      parameter name: :gender, in: :query, type: :string, required: false, description: 'Фильтр по полу'
      parameter name: :start_age, in: :query, type: :integer, required: false, description: 'Минимальный возраст'
      parameter name: :end_age, in: :query, type: :integer, required: false, description: 'Максимальный возраст'
      parameter name: :limit, in: :query, type: :integer, required: false, description: 'Лимит записей (по умолчанию 10)'
      parameter name: :offset, in: :query, type: :integer, required: false, description: 'Смещение (по умолчанию 0)'

      response '200', 'список пациентов получен' do
        schema type: :object,
               properties: {
                 patients: {
                   type: :array,
                   items: {
                     type: :object,
                     properties: {
                       id: { type: :integer },
                       first_name: { type: :string },
                       last_name: { type: :string },
                       middle_name: { type: [:string, :null] },
                       birthday: { type: :string, format: 'date' },
                       gender: { type: :string, enum: ['Мужской', 'Женский'] },
                       weight: { type: :integer },
                       height: { type: :integer },
                       doctors: {
                         type: :array,
                         items: {
                           type: :object,
                           properties: {
                             id: { type: :integer },
                             first_name: { type: :string },
                             last_name: { type: :string }
                           }
                         }
                       }
                     },
                     required: ['id', 'first_name', 'last_name', 'birthday', 'gender', 'weight', 'height']
                   }
                 }
               }

        run_test!
      end
    end

    post 'Создать пациента' do
      tags 'Пациенты'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :patient, in: :body, schema: {
        type: :object,
        properties: {
          first_name: { type: :string },
          last_name: { type: :string },
          middle_name: { type: [:string, :null] },
          birthday: { type: :string, format: 'date' },
          gender: { type: :string, enum: ['Мужской', 'Женский'] },
          weight: { type: :integer },
          height: { type: :integer },
          doctor_id: { type: :integer }
        },
        required: ['first_name', 'last_name', 'birthday', 'gender', 'weight', 'height']
      }

      response '201', 'пациент создан' do
        let(:patient) {
          {
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          }
        }
        run_test!
      end

      response '422', 'неверные данные' do
        let(:patient) { { first_name: 'Иван' } } # Не хватает обязательных полей
        run_test!
      end
    end
  end

  path '/patients/{id}' do
    get 'Получить пациента по ID' do
      tags 'Пациенты'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer, required: true

      response '200', 'пациент найден' do
        schema type: :object,
               properties: {
                 id: { type: :integer },
                 first_name: { type: :string },
                 last_name: { type: :string },
                 middle_name: { type: [:string, :null] },
                 birthday: { type: :string, format: 'date' },
                 gender: { type: :string, enum: ['Мужской', 'Женский'] },
                 weight: { type: :integer },
                 height: { type: :integer },
                 doctors: {
                   type: :array,
                   items: {
                     type: :object,
                     properties: {
                       id: { type: :integer },
                       first_name: { type: :string },
                       last_name: { type: :string }
                     }
                   }
                 }
               },
               required: ['id', 'first_name', 'last_name', 'birthday', 'gender', 'weight', 'height']

        let(:id) {
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        }
        run_test!
      end

      response '404', 'пациент не найден' do
        let(:id) { 999999 }
        run_test!
      end
    end

    put 'Обновить пациента' do
      tags 'Пациенты'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :patient, in: :body, schema: {
        type: :object,
        properties: {
          first_name: { type: :string },
          last_name: { type: :string },
          middle_name: { type: [:string, :null] },
          birthday: { type: :string, format: 'date' },
          gender: { type: :string, enum: ['Мужской', 'Женский'] },
          weight: { type: :integer },
          height: { type: :integer },
          doctor_id: { type: :integer }
        }
      }

      response '200', 'пациент обновлен' do
        let(:id) {
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        }
        let(:patient) { { first_name: 'Петр' } }
        run_test!
      end

      response '422', 'неверные данные' do
        let(:id) {
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        }
        let(:patient) { { gender: 'Неверный' } }
        run_test!
      end
    end

    delete 'Удалить пациента' do
      tags 'Пациенты'
      parameter name: :id, in: :path, type: :integer, required: true

      response '204', 'пациент удален' do
        let(:id) {
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        }
        run_test!
      end

      response '404', 'пациент не найден' do
        let(:id) { 999999 }
        run_test!
      end
    end
  end

  path '/patients/{id}/bmr' do
    get 'Рассчитать BMR пациента' do
      tags 'BMR'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :formula_name, in: :query, type: :string, required: false, description: 'Название формулы'

      response '200', 'BMR рассчитан' do
        schema type: :object,
               properties: {
                 bmr: { type: :number }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            weight: 70,
            height: 180,
            birthday: '1990-01-01',
            gender: 'Мужской'
          ).id
        end
        let(:formula_name) { 'harris_benedict' }

        before do |example|
          calculator_double = instance_double('BmrCalculator', calculate: 1700.0)
          allow(BmrCalculator).to receive(:new).and_return(calculator_double)
          submit_request(example.metadata)
        end

        run_test!
      end

      response '200', 'BMR рассчитан без указания формулы' do
        schema type: :object,
               properties: {
                 bmr: { type: :number }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            weight: 70,
            height: 180,
            birthday: '1990-01-01',
            gender: 'Мужской'
          ).id
        end

        before do |example|
          calculator_double = instance_double('BmrCalculator', calculate: 1700.0)
          allow(BmrCalculator).to receive(:new).and_return(calculator_double)
          submit_request(example.metadata)
        end

        run_test!
      end

      response '422', 'ошибка расчета BMR - недостаточно данных' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               }

        let(:id) do
          # Создаем валидного пациента
          patient = Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            weight: 70,
            height: 180,
            birthday: '1990-01-01',
            gender: 'Мужской'
          )
          patient.id
        end
        let(:formula_name) { 'harris_benedict' }

        before do |example|
          # Мокаем BmrCalculator чтобы он выбрасывал ошибку при вызове calculate
          calculator_double = instance_double('BmrCalculator')
          allow(BmrCalculator).to receive(:new).and_return(calculator_double)
          allow(calculator_double).to receive(:calculate).and_raise(ArgumentError, 'Недостаточно данных для расчета BMR')
          submit_request(example.metadata)
        end

        run_test!
      end

      response '422', 'ошибка расчета BMR - неверная формула' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            weight: 70,
            height: 180,
            birthday: '1990-01-01',
            gender: 'Мужской'
          ).id
        end
        let(:formula_name) { 'invalid_formula' }

        before do |example|
          calculator_double = instance_double('BmrCalculator')
          allow(calculator_double).to receive(:calculate).and_raise(ArgumentError, 'Неверная формула')
          allow(BmrCalculator).to receive(:new).and_return(calculator_double)
          submit_request(example.metadata)
        end

        run_test!
      end

      response '404', 'пациент не найден' do
        let(:id) { 999999 }
        let(:formula_name) { 'harris_benedict' }

        run_test!
      end
    end
  end

  path '/patients/{id}/bmr/history' do
    get 'Получить историю BMR пациента' do
      tags 'BMR'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :limit, in: :query, type: :integer, required: false
      parameter name: :offset, in: :query, type: :integer, required: false

      response '200', 'история BMR получена' do
        schema type: :array,
               items: {
                 type: :object,
                 properties: {
                   id: { type: :integer },
                   bmr: { type: :number },
                   patient_id: { type: :integer },
                   created_at: { type: :string, format: 'date-time' },
                   updated_at: { type: :string, format: 'date-time' }
                 }
               }

        let(:id) do
          patient = Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          )
          PatientBmr.create(patient_id: patient.id, bmr: 1700.0)
          patient.id
        end

        run_test!
      end

      response '200', 'история BMR пуста' do
        schema type: :array,
               items: {
                 type: :object,
                 properties: {
                   id: { type: :integer },
                   bmr: { type: :number },
                   patient_id: { type: :integer },
                   created_at: { type: :string, format: 'date-time' },
                   updated_at: { type: :string, format: 'date-time' }
                 }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        end

        run_test!
      end
    end
  end

  path '/patients/{id}/assign_doctor' do
    post 'Назначить врача пациенту' do
      tags 'Пациенты'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :doctor_id, in: :query, type: :integer, required: true

      response '200', 'врач назначен' do
        schema type: :object,
               properties: {
                 message: { type: :string }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        end
        let(:doctor_id) { Doctor.create(first_name: 'Доктор', last_name: 'Смит').id }

        run_test!
      end

      response '404', 'пациент или врач не найден' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        end
        let(:doctor_id) { 999999 }

        run_test!
      end

      response '422', 'ошибка назначения врача' do
        schema type: :object,
               properties: {
                 errors: { type: :array, items: { type: :string } }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        end
        let(:doctor_id) { Doctor.create(first_name: 'Доктор', last_name: 'Смит').id }

        before do |example|
          allow_any_instance_of(DoctorPatient).to receive(:save).and_return(false)
          allow_any_instance_of(DoctorPatient).to receive(:errors).and_return(double(full_messages: ['Ошибка сохранения']))
          submit_request(example.metadata)
        end

        run_test!
      end
    end
  end

  path '/patients/{id}/remove_doctor/{doctor_id}' do
    delete 'Удалить врача у пациента' do
      tags 'Пациенты'
      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :doctor_id, in: :path, type: :integer, required: true

      response '200', 'врач удален' do
        schema type: :object,
               properties: {
                 message: { type: :string }
               }

        let(:id) do
          patient = Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          )
          doctor = Doctor.create(first_name: 'Доктор', last_name: 'Смит')
          DoctorPatient.create(patient_id: patient.id, doctor_id: doctor.id)
          patient.id
        end
        let(:doctor_id) { Doctor.first.id }

        run_test!
      end

      response '404', 'связь не найдена' do
        schema type: :object,
               properties: {
                 error: { type: :string }
               }

        let(:id) do
          Patient.create(
            first_name: 'Иван',
            last_name: 'Иванов',
            birthday: '1990-01-01',
            gender: 'Мужской',
            weight: 70,
            height: 180
          ).id
        end
        let(:doctor_id) { 999999 }

        run_test!
      end
    end
  end
end