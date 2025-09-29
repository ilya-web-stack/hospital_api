if defined?(Rswag::Ui)
  Rswag::Ui.configure do |c|
    # Список Swagger endpoints, которые должны быть доступны в UI
    c.swagger_endpoint '/api-docs/v1/swagger.yaml', 'API V1 Docs'

    # Базовая аутентификация для доступа к документации (опционально)
    # c.basic_auth_enabled = true
    # c.basic_auth_credentials 'username', 'password'
  end
end