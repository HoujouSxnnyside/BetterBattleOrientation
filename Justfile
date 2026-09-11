# Task Runner Abstraction Layer
# Usage: just <command>

# Default recipe
default:
    @just --list

# Install development toolchain & dependencies
install:
    bundle install

# Run local development check cycle
dev:
    bundle exec rake test

# Produce build artifacts
build:
    ruby bin/build.rb

# Package release distribution zip
package: build
    ruby bin/package.rb

# Run automated test suite
test:
    bundle exec rake test

# Run syntax correctness and warning check
typecheck:
    ruby -cw src/BBO_Core.rb src/BBO_UI_Base.rb src/layouts/*.rb src/motion/*.rb src/effects/*.rb bin/build.rb bin/package.rb

# Run static analysis
lint:
    bundle exec rubocop

# Apply deterministic formatting & autocorrects
format:
    bundle exec rubocop -A

# Full automated quality gate
check: format lint typecheck test build
    @echo "All quality gates passed successfully."

# Remove temporary artifacts and test caches
clean:
    rm -rf .rubocop-cache build/*.zip
