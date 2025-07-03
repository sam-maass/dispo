# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
Dispo is a private finance application that calculates disposable income, human capital, and optimal asset allocation. Built with Rails and Tailwind CSS.

## Technology Stack
- **Backend**: Ruby on Rails
- **Frontend**: Tailwind CSS
- **Database**: PostgreSQL (typical for Rails apps)
- **Charts/Visualization**: Chart.js (recommended for Rails integration)

## Common Commands

### Development
```bash
# Start the Rails server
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
# Setup database
rails db:setup

# Reset database
rails db:reset

# Seed database
rails db:seed
```

## Project Structure (Standard Rails)
- `app/models/` - Financial calculation models, user models
- `app/controllers/` - Controllers for income, assets, allocation logic
- `app/views/` - ERB templates with Tailwind styling
- `app/helpers/` - View helpers for financial calculations
- `app/javascript/` - Chart.js configurations and interactive components
- `db/migrate/` - Database migrations
- `config/routes.rb` - Application routes
- `Gemfile` - Ruby dependencies
- `package.json` - JavaScript dependencies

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
# Add to package.json
yarn add chart.js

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