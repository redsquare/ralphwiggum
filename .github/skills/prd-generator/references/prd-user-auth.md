# PRD: User Authentication System

## Introduction

Add user authentication to allow users to sign up, log in, and access protected features. The system will use email/password authentication with session management.

## Goals

- Allow users to create accounts with email and password
- Provide secure login/logout functionality  
- Protect routes that require authentication
- Store user sessions securely

## User Stories

### US-001: Add users table to database
**Description:** As a developer, I need to store user credentials in the database.

**Acceptance Criteria:**
- [ ] Create users table with id, email, password_hash, created_at columns
- [ ] Email field is unique and indexed
- [ ] Password stored as bcrypt hash (never plain text)
- [ ] Migration runs successfully
- [ ] Typecheck passes

### US-002: Implement user registration endpoint
**Description:** As a user, I want to create an account so I can access the application.

**Acceptance Criteria:**
- [ ] POST /api/auth/register endpoint accepts email and password
- [ ] Validates email format and password strength
- [ ] Returns error if email already exists
- [ ] Hashes password with bcrypt before storing
- [ ] Returns user data (without password) on success
- [ ] Typecheck passes
- [ ] Tests pass

### US-003: Implement login endpoint
**Description:** As a user, I want to log in with my credentials to access my account.

**Acceptance Criteria:**
- [ ] POST /api/auth/login endpoint accepts email and password
- [ ] Verifies password against stored hash
- [ ] Creates session token on successful login
- [ ] Returns error for invalid credentials
- [ ] Typecheck passes
- [ ] Tests pass

### US-004: Add login form UI
**Description:** As a user, I want a login page where I can enter my credentials.

**Acceptance Criteria:**
- [ ] Create /login page with email and password fields
- [ ] Shows validation errors for empty fields
- [ ] Displays error message for failed login
- [ ] Redirects to dashboard on successful login
- [ ] Typecheck passes
- [ ] Verify in browser

### US-005: Add registration form UI
**Description:** As a user, I want a signup page where I can create my account.

**Acceptance Criteria:**
- [ ] Create /signup page with email, password, and confirm password fields
- [ ] Validates password match before submission
- [ ] Shows error if email already taken
- [ ] Redirects to login page on successful registration
- [ ] Typecheck passes
- [ ] Verify in browser

## Functional Requirements

- FR-1: Users must provide valid email address during registration
- FR-2: Password must be at least 8 characters with uppercase, lowercase, and number
- FR-3: System must hash passwords using bcrypt with salt rounds of 10
- FR-4: Failed login attempts must return generic error (don't reveal if email exists)
- FR-5: Sessions must expire after 7 days of inactivity

## Non-Goals

- No social login (Google, GitHub, etc.) in this phase
- No password reset functionality yet
- No email verification required
- No multi-factor authentication

## Technical Considerations

- Use bcrypt library for password hashing
- Store sessions in database (not just JWT)
- Use HTTP-only cookies for session tokens
- Add rate limiting to prevent brute force attacks

## Success Metrics

- Users can complete registration in under 2 minutes
- Login success rate > 95% (excluding forgotten passwords)
- Zero plain text passwords stored

## Open Questions

- Should we add "Remember me" checkbox?
- What rate limit threshold for login attempts?
