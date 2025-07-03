# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
Dispo is a private finance application that calculates disposable income, human capital, and optimal asset allocation. Built with Rails and Tailwind CSS.

## Technology Stack
- **Backend**: Ruby on Rails 8.0.2
- **Frontend**: Tailwind CSS
- **Database**: PostgreSQL (containerized via Docker Compose)
- **Charts/Visualization**: Chart.js (via importmap)
- **Version Management**: mise

## Common Commands

### Development
```bash
# Start PostgreSQL container
docker-compose up -d

# Start the Rails server with Tailwind CSS
bin/dev

# Start Rails server only
rails server
# or
rails s

# Run database migrations
rails db:migrate

# Create new migration
rails generate migration MigrationName

# Run tests
rails test
# or for RSpec (if configured)
rspec

# Rails console
rails console
# or
rails c

# Generate controllers, models, etc.
rails generate controller ControllerName
rails generate model ModelName
```

### Asset Management
```bash
# Compile assets (if using asset pipeline)
rails assets:precompile

# If using Tailwind with Rails
rails tailwindcss:watch
rails tailwindcss:build

# Install JavaScript dependencies
yarn install
# or
npm install
```

### Database
```bash
# Create database (after starting PostgreSQL container)
rails db:create

# Setup database
rails db:setup

# Reset database
rails db:reset

# Seed database
rails db:seed

# Stop PostgreSQL container
docker-compose down
```

## Project Structure (Standard Rails)
- `app/models/` - Financial calculation models, user models
- `app/controllers/` - Controllers for income, assets, allocation logic
- `app/views/` - ERB templates with Tailwind styling
- `app/helpers/` - View helpers for financial calculations
- `app/javascript/` - Chart.js configurations and Stimulus controllers
- `db/migrate/` - Database migrations
- `config/routes.rb` - Application routes
- `config/database.yml` - Database configuration (PostgreSQL on port 5433)
- `docker-compose.yml` - PostgreSQL container configuration
- `Gemfile` - Ruby dependencies
- `config/importmap.rb` - JavaScript dependencies via importmap

## Charting and Visualization
**Recommended: Chart.js**
- Lightweight and Rails-friendly
- Great for financial charts (pie charts for asset allocation, line charts for income trends)
- Works well with Stimulus (Rails' JavaScript framework)
- Easy to style with Tailwind

**Alternative Options:**
- **ApexCharts**: More features, good for complex financial dashboards
- **Highcharts**: Commercial but very powerful for financial data
- **D3.js**: Maximum flexibility but steeper learning curve

**Setup Chart.js with Rails:**
```bash
# Add Chart.js via importmap (already configured)
bin/importmap pin chart.js

# In your Stimulus controller
import Chart from 'chart.js/auto'
```

## Financial Domain Concepts
- **Disposable Income**: Income after taxes and necessary expenses
- **Human Capital**: Present value of future earnings
- **Asset Allocation**: Distribution of investments across asset classes

## Development Notes
- Follow Rails conventions for MVC architecture
- Use Tailwind utility classes for styling
- Keep financial calculations in models or service objects
- Use Chart.js for financial visualizations (asset allocation pie charts, income trend lines)
- Ensure sensitive financial data is properly secured
- Consider using Rails credentials for API keys (financial data providers)
- PostgreSQL runs in Docker container on port 5433
- Use `bin/dev` for development (includes Tailwind CSS compilation)

## Environment Setup
- Ruby version managed with mise
- PostgreSQL containerized with Docker Compose
- Chart.js added via Rails importmap (no npm/yarn needed)
- Tailwind CSS configured and ready

## Commit Guidelines
- Use conventional commit message rules