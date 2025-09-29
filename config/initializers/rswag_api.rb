if defined?(Rswag::Api)
  Rswag::Api.configure do |c|
    # Путь к Swagger файлам
    c.swagger_root = Rails.root.join('swagger').to_s

    # Автогенерация Swagger JSON (опционально)
    # c.swagger_ dry_run: false
  end
end