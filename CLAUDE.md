# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
Dispo is a personal finance application for disposable income calculations, asset allocation optimization, and wealth development tracking. Built with Rails 8 and modern Hotwire architecture.

## Technology Stack
- **Backend**: Ruby on Rails 8.0.2 with Hotwire (Turbo + Stimulus)
- **Ruby**: 3.3.4
- **Database**: PostgreSQL 15 (containerized via Docker on port 5433)
- **Frontend**: Tailwind CSS + importmap (no npm/yarn needed)
- **Authentication**: Devise
- **Background Jobs**: Solid Queue, Solid Cache, Solid Cable (Rails 8 defaults)
- **Charts**: Chart.js via importmap
- **Asset Pipeline**: Propshaft
- **Testing**: Rails minitest (not RSpec)

## Common Commands

### Initial Setup
```bash
# Complete project setup (installs dependencies, prepares DB)
bin/setup

# Start PostgreSQL container
docker-compose up -d
```

### Development
```bash
# Start development server (Rails + Tailwind watch via Foreman)
bin/dev

# Rails server only
rails server

# Rails console
rails console

# Database operations
rails db:prepare    # Preferred for setup/migrations
rails db:migrate
rails db:seed

# Testing
rails test          # Run all tests (uses minitest)
rails test test/models/user_test.rb  # Single test file

# Code quality
rubocop             # RuboCop Rails Omakase linting
brakeman            # Security analysis

# Generators
rails generate controller ControllerName
rails generate model ModelName
rails generate migration MigrationName
```

### JavaScript & Assets
```bash
# Add JavaScript packages (via importmap)
bin/importmap pin package-name

# Tailwind builds automatically with bin/dev
# For manual Tailwind build:
rails tailwindcss:build
```

## Architecture & Key Components

### Domain Models
Core financial entities with business logic:
- **User**: Devise authentication with financial profiles
- **Asset/AssetCategory**: Investment holdings and categorization  
- **IncomeSource**: Revenue streams and earning tracking
- **Liability**: Debt and obligation management
- **CategoryExpense**: Expense categorization and tracking

### Service Layer
Business logic encapsulation:
- **WealthCalculator**: Centralized wealth computation service
- **AllocationOptimizationService**: Portfolio optimization algorithms

### Controllers
Domain-focused rather than CRUD-focused:
- **DashboardController**: Main financial overview
- **WealthDevelopmentController**: Growth tracking and projections
- **AssetsController**: Portfolio management
- **AllocationController**: Asset allocation optimization

### Frontend Architecture
- **Hotwire**: Turbo Drive + Turbo Frames for SPA-like behavior
- **Stimulus**: JavaScript controllers for interactive components
- **Chart.js**: Financial data visualization (allocation pie charts, trend lines)
- **Tailwind**: Utility-first styling with financial UI components

### Database Configuration
PostgreSQL 15 via Docker on **port 5433** (not default 5432):
- Development: `dispo_development` 
- Test: `dispo_test`
- Multiple databases in production (primary, cache, queue, cable)

## Financial Domain Concepts
- **Disposable Income**: Income after taxes and necessary expenses
- **Asset Allocation**: Distribution of investments across asset classes  
- **Wealth Development**: Growth tracking and portfolio optimization
- **Human Capital**: Present value of future earnings (legacy concept)

## Development Patterns

### Rails 8 Conventions
- **Service Objects**: Keep complex business logic in `app/services/`
- **Hotwire First**: Use Turbo Frames/Streams before custom JavaScript
- **Stimulus Controllers**: JavaScript organized as reusable controllers
- **Solid** background jobs/cache (no Redis/Sidekiq needed)

### Financial Data Security
- Use Rails credentials for sensitive data
- Never log financial calculations or user data
- Secure financial APIs with proper authentication

### Testing Strategy
- **Minitest**: Not RSpec - use Rails testing conventions
- **Fixtures**: YAML-based test data in `test/fixtures/`
- **System Tests**: For end-to-end financial workflows
- Run tests with `rails test` (parallel execution enabled)

### Code Quality
- **RuboCop Rails Omakase**: Run `rubocop` before commits
- **Brakeman**: Security scanning with `brakeman`
- **Conventional Commits**: Follow conventional commit format