source "https://rubygems.org"

gemspec

gem "rake"
gem "minitest"
gem "activerecord", "~> 8.1.0"
gem "pg"
gem "sqlite3"
gem "mysql2"
gem "trilogy"
gem "railties", require: false
gem "benchmark-ips", require: false

# https://github.com/asg017/sqlite-vec/issues/248
if RUBY_PLATFORM != "aarch64-linux"
  gem "sqlite-vec", platform: :mri
end
