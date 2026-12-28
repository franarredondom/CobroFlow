FROM ruby:3.3.8-slim
RUN apt-get update -qq && apt-get install -y --no-install-recommends build-essential libpq-dev libpq5 curl git && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY Gemfile ./
RUN bundle install
COPY . .
RUN chmod +x bin/rails bin/rake
EXPOSE 3000
CMD ["bin/rails", "server", "-b", "0.0.0.0"]
