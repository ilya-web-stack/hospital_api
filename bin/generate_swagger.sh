#!/bin/bash
set -e

echo "Generating Swagger documentation..."
bundle exec rails rswag:specs:swaggerize

echo "Swagger documentation generated at swagger/v1/swagger.yaml"