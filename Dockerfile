FROM ruby:3.3.4-slim

RUN apt-get update -qq && \
    apt-get install -y \
    build-essential \
    libpq-dev \
    pkg-config \
    git \
    curl \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://deb.nodesource.com/setup_18.x | bash - && \
    apt-get install -y nodejs

WORKDIR /app

COPY Gemfile Gemfile.lock ./

RUN bundle install

COPY . .

RUN mkdir -p log tmp/pids swagger

EXPOSE 3000

CMD ["sh", "-c", "bundle exec rails db:prepare && bundle exec rails rswag:specs:swaggerize && bundle exec rails server -b 0.0.0.0"]