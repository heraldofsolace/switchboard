# Switchboard - Feature Flag Management System

A production-ready, self-hosted feature flag service built with Ruby on Rails. Switchboard enables teams to control feature releases without redeploying, with environment-aware configuration, deterministic rollouts, and comprehensive audit trails.

## 🎯 Project Overview

Switchboard is a full-stack web application that provides feature flag management capabilities similar to LaunchDarkly or Split.io, but designed for self-hosting. The system allows development teams to:

- **Define feature flags** once per project and control them independently across multiple environments (production, staging, development)
- **Implement gradual rollouts** with deterministic percentage-based distribution
- **Create targeting rules** based on user attributes (user_id, email, domain)
- **Track all changes** with a complete audit trail
- **Secure API access** with environment-scoped API keys

## 🛠️ Technical Stack & Skills Demonstrated

### Backend Technologies
- **Ruby on Rails 8.1.1** - Modern Rails with latest features
- **PostgreSQL** - Relational database with complex queries and constraints
- **ActiveRecord** - Advanced ORM usage including:
  - Complex associations and scopes
  - Database-level constraints and validations
  - Transaction management
  - `dependent: :restrict_with_error` for referential integrity
- **Service Objects** - Clean architecture with dedicated evaluation service
- **RESTful API Design** - Versioned API endpoints (`/api/v1/flags/evaluate`)

### Authentication & Authorization
- **Devise** - User authentication with confirmable, recoverable, and rememberable modules
- **Pundit** - Policy-based authorization
- **Custom Registration Flow** - Account creation during user signup
- **API Key Authentication** - Token-based authentication for API access

### Frontend Technologies
- **Tailwind CSS** - Utility-first CSS framework with custom dark theme
- **Stimulus.js** - Lightweight JavaScript framework for interactive components
- **Turbo** - Hotwire for SPA-like navigation
- **Modern UI/UX** - Responsive design with consistent styling and user feedback

### Database Design
- **Multi-tenant Architecture** - Account → Project → Environment hierarchy
- **Complex Relationships** - Many-to-many through join tables
- **Database Constraints** - Unique indexes, check constraints, foreign keys
- **JSONB Columns** - Flexible audit event storage
- **Enum Types** - Type-safe enumerations for rule types and operators

### Testing & Quality Assurance
- **RSpec** - Comprehensive test suite with:
  - Model tests (validations, associations, scopes, methods)
  - Request specs (API endpoints, authentication flows)
  - System/e2e tests (complete user journeys)
  - Service object tests
- **FactoryBot** - Test data generation with sequences and associations
- **Test Coverage** - Tests for all models, controllers, and critical business logic
- **E2E Testing** - Full user journey tests from registration to API usage

### DevOps & Security
- **Rack::Attack** - Rate limiting and security
- **Brakeman** - Static security analysis
- **Bundler Audit** - Dependency vulnerability scanning
- **Kamal** - Docker-based deployment configuration
- **Solid Queue** - Background job processing

## 🏗️ Architecture Highlights

### Service-Oriented Design
The flag evaluation logic is encapsulated in a dedicated service object (`Switchboard::FeatureFlags::Evaluator`) that:
- Implements a multi-stage evaluation pipeline (rules → rollout → fallback)
- Uses deterministic hashing for consistent user bucketing
- Returns structured results with reason codes
- Handles edge cases (archived flags, missing context, etc.)

### Multi-Environment Support
- Flags are defined at the project level
- Each environment (production, staging, etc.) has independent flag states
- Automatic initialization of flags when environments are created
- Automatic initialization of environments when flags are created

### Audit Trail System
- Every flag change is recorded with before/after states
- JSONB storage for flexible audit data
- Actor tracking (who made the change)
- Action types (created, updated, rule_added, rule_removed)

### API Design
- RESTful endpoints with proper HTTP status codes
- Bearer token authentication
- JSON request/response format
- Context-based evaluation (user_id, email, domain)

## 📊 Key Features Implemented

1. **User Management**
   - Multi-tenant account system
   - User registration with account creation
   - Email confirmation flow
   - Password reset functionality

2. **Project & Environment Management**
   - CRUD operations for projects
   - Environment creation with protection flags
   - Environment archiving (soft delete)

3. **Feature Flag Management**
   - Flag creation with descriptions
   - Environment-specific enable/disable
   - Percentage-based rollouts (0-100%)
   - Flag archiving

4. **Rule-Based Targeting**
   - Multiple rule types (user_id, email, domain)
   - Multiple operators (equals, contains)
   - Priority-based rule evaluation
   - Context-aware matching

5. **API Key Management**
   - Environment-scoped API keys
   - One-time token display
   - Key revocation
   - Active/revoked status tracking

6. **Audit & Compliance**
   - Complete change history
   - Before/after state tracking
   - Actor identification
   - Timestamped events

## 🧪 Testing Philosophy

The project includes comprehensive test coverage demonstrating:
- **Unit Tests** - Model validations, associations, and business logic
- **Integration Tests** - Controller actions and API endpoints
- **E2E Tests** - Complete user workflows from registration to API usage
- **Factory Pattern** - Reusable test data with proper associations
- **Test Organization** - Clear separation of concerns and descriptive test names

## 🤖 AI-Assisted Development

This project was developed with the assistance of AI coding tools (Cursor AI) to accelerate development while maintaining code quality. AI was used for:

- **Code Generation** - Initial scaffolding and boilerplate code
- **Test Writing** - Comprehensive test suite generation
- **Refactoring** - Code improvements and consistency fixes
- **Documentation** - Code comments and README generation
- **Debugging** - Error identification and resolution

All code was reviewed, tested, and refined to ensure production-quality standards. The AI served as a pair programming partner, helping to maintain consistency, catch edge cases, and implement best practices throughout the development process.

## 🚀 Getting Started

### Prerequisites
- Ruby 3.3.9
- PostgreSQL
- Node.js (for Tailwind CSS)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd switchboard

# Install dependencies
bundle install
npm install

# Set up the database
rails db:create
rails db:migrate
rails db:seed

# Start the server
rails server
```

### Running Tests

```bash
# Run all tests
bundle exec rspec

# Run specific test suites
bundle exec rspec spec/models
bundle exec rspec spec/requests
bundle exec rspec spec/system
```

## 📈 Performance Considerations

- **Efficient Queries** - Uses `joins` and `includes` to minimize N+1 queries
- **Database Indexes** - Strategic indexing on frequently queried columns
- **Deterministic Hashing** - Consistent user bucketing for rollout calculations
- **Transaction Safety** - Proper use of database transactions for data integrity

## 🔒 Security Features

- **API Key Authentication** - Secure token-based API access
- **Rate Limiting** - Rack::Attack integration for abuse prevention
- **Input Validation** - Strong parameters and model validations
- **SQL Injection Prevention** - Parameterized queries via ActiveRecord
- **XSS Protection** - Rails default protections
- **CSRF Protection** - Built-in Rails CSRF tokens

## 📝 Code Quality

- **Rubocop** - Ruby style guide enforcement
- **Brakeman** - Security vulnerability scanning
- **Bundler Audit** - Dependency security checks
- **Consistent Naming** - Clear, descriptive variable and method names
- **DRY Principle** - Reusable components and shared partials
- **Separation of Concerns** - Clear MVC architecture with service objects

## 🎨 UI/UX Highlights

- **Dark Theme** - Modern, eye-friendly dark color scheme
- **Responsive Design** - Works on desktop and mobile devices
- **Consistent Styling** - Unified design system with Tailwind CSS
- **User Feedback** - Flash messages and confirmation modals
- **Accessibility** - Semantic HTML and proper form labels

## 📚 Learning Outcomes

This project demonstrates proficiency in:
- Full-stack Rails development
- Database design and optimization
- RESTful API development
- Authentication and authorization
- Test-driven development
- Modern frontend development
- Production-ready code practices
- AI-assisted development workflows

---

**Note**: This project showcases production-ready code quality with comprehensive testing, proper error handling, and attention to security and performance considerations.
