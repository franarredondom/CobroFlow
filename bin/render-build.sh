#!/usr/bin/env bash
set -euo pipefail
bundle lock --add-platform x86_64-linux
bundle install
bundle exec rails assets:precompile
bundle exec rails db:migrate
bundle exec rails db:seed
