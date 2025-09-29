require 'swagger_helper'

RSpec.describe 'Doctors API', type: :request do
  path '/doctors' do
    get 'Получить список врачей' do
      tags 'Врачи'
      produces 'application/json'
      parameter name: :limit, in: :query, type: :integer, required: false
      parameter name: :offset, in: :query, type: :integer, required: false

      response '200', 'список врачей получен' do
        schema type: :object,
               properties: {
                 doctors: {
                   type: :array,
                   items: {
                     type: :object,
                     properties: {
                       id: { type: :integer },
                       first_name: { type: :string },
                       last_name: { type: :string },
                       middle_name: { type: [:string, nil] }
                     }
                   }
                 }
               }

        run_test!
      end
    end

    post 'Создать врача' do
      tags 'Врачи'
      consumes 'application/json'
      produces 'application/json'

      parameter name: :doctor, in: :body, schema: {
        type: :object,
        properties: {
          first_name: { type: :string },
          last_name: { type: :string },
          middle_name: { type: [:string, nil] }
        },
        required: ['first_name', 'last_name']
      }

      response '201', 'врач создан' do
        let(:doctor) { { first_name: 'Доктор', last_name: 'Смит' } }
        run_test!
      end

      response '422', 'неверные данные' do
        let(:doctor) { { first_name: '' } }
        run_test!
      end
    end
  end

  path '/doctors/{id}' do
    get 'Получить врача по ID' do
      tags 'Врачи'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer, required: true

      response '200', 'врач найден' do
        schema type: :object,
               properties: {
                 id: { type: :integer },
                 first_name: { type: :string },
                 last_name: { type: :string },
                 middle_name: { type: [:string, nil] },
                 patients: {
                   type: :array,
                   items: { type: :object }
                 }
               }

        let(:id) { Doctor.create(first_name: 'Доктор', last_name: 'Смит').id }
        run_test!
      end

      response '404', 'врач не найден' do
        let(:id) { 'invalid' }
        run_test!
      end
    end

    put 'Обновить врача' do
      tags 'Врачи'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :id, in: :path, type: :integer, required: true
      parameter name: :doctor, in: :body, schema: {
        type: :object,
        properties: {
          first_name: { type: :string },
          last_name: { type: :string },
          middle_name: { type: [:string, nil] }
        }
      }

      response '200', 'врач обновлен' do
        let(:id) { Doctor.create(first_name: 'Доктор', last_name: 'Смит').id }
        let(:doctor) { { first_name: 'Доктор Петр' } }
        run_test!
      end

      response '422', 'неверные данные' do
        let(:id) { Doctor.create(first_name: 'Доктор', last_name: 'Смит').id }
        let(:doctor) { { first_name: '' } }
        run_test!
      end
    end

    delete 'Удалить врача' do
      tags 'Врачи'
      parameter name: :id, in: :path, type: :integer, required: true

      response '204', 'врач удален' do
        let(:id) { Doctor.create(first_name: 'Доктор', last_name: 'Смит').id }
        run_test!
      end
    end
  end
end