# Ethelo Groups Platform: 16-Week Sprint Plan to Beta

## Executive Overview

**Team**: 2 Full-Time Developers  
**Timeline**: 16 weeks (4 months)  
**Sprint Duration**: 2 weeks per sprint  
**Goal**: Single production-ready group instance with automated provisioning scaffold, full moderation, AT Protocol integration, and web client

**Beta Release Criteria**:
- ✅ One fully functional group (Matrix Synapse + PostgreSQL)
- ✅ Admin dashboard with member management & moderation
- ✅ Encrypted chat, threading, DMs with blocking
- ✅ AT Protocol identity integration (DIDs, handles)
- ✅ Manual/semi-automated group provisioning (Terraform + scripts)
- ✅ Web client (React) with core chat features
- ✅ API server with group/member/moderation endpoints
- ✅ Monitoring & logging stack operational
- ✅ Documentation & runbooks
- ✅ Security audit completed

---

## Development Team Structure

### Developer A (Backend Lead) - $40/hr
**Focus**: Infrastructure, provisioning, APIs, database  
- Sprint lead & architecture decisions
- Kubernetes / Terraform setup
- Synapse configuration & deployment
- API server development (group/member/moderation endpoints)
- AT Protocol bridge service

### Developer B (Frontend/Full-Stack) - $30/hr
**Focus**: Web UI, client libraries, integrations  
- Admin dashboard (React)
- Web chat client
- User authentication flows
- Documentation & API client generation
- Monitoring dashboard integration

### Developer C (DevOps Specialist) - $50/hr (pass-through billing, MRL sourced)
**Focus**: Infrastructure, deployment, monitoring (Balanced & Fast-Track scenarios only)
- Kubernetes cluster setup
- Helm chart development
- Terraform modules
- CI/CD pipeline
- Monitoring & logging stack
- Database backups & disaster recovery

**Sync Points**: Daily standup (15 min), end-of-sprint reviews (2 hrs)

---

## Pre-Sprint Kickoff (Week 0)

### Setup & Preparation (2-3 days)

**Developer A**:
- [ ] Provision development Kubernetes cluster (AWS/Azure Canada)
- [ ] Set up Git repos, CI/CD pipelines (GitHub Actions)
- [ ] Create Terraform module structure (skeleton)
- [ ] Configure PostgreSQL local dev instance
- [ ] Document development environment setup

**Developer B**:
- [ ] Clone repos, get dev environment running
- [ ] Set up Next.js/React project structure
- [ ] Configure development build tooling (Webpack, TypeScript)
- [ ] Create component library stub
- [ ] Set up Storybook for component documentation

**Shared**:
- [ ] Architecture review meeting (2 hrs)
- [ ] Define API contract (OpenAPI/Swagger)
- [ ] Set up shared Figma/design file for UI mockups
- [ ] Create project tracking board (GitHub Projects / Linear)

---

## Sprint 1-2: Foundation & Pilot Group Setup (Weeks 1-4)

### Sprint 1: Infrastructure & Synapse Deployment

#### Developer A Tasks

**Task 1.1: Kubernetes Cluster & Base Infrastructure (3 days)**
- [ ] Create EKS/AKS cluster in Canada region (dev + staging)
- [ ] Configure networking (VPC, security groups)
- [ ] Set up ingress controller (nginx or Caddy)
- [ ] Install monitoring stack (Prometheus, Grafana basics)
- [ ] Create S3 bucket for media storage (backup location)
- [ ] Write runbook: "Cluster Setup & Maintenance"
- **Acceptance**: Cluster is running, nodes healthy, ingress responding

**Task 1.2: PostgreSQL Setup & Database Design (2 days)**
- [ ] Provision managed PostgreSQL instance (RDS/Azure Database)
- [ ] Design schema for Synapse (use Synapse defaults)
- [ ] Design schema for admin metadata (groups, members, mappings)
- [ ] Create database initialization scripts
- [ ] Set up automated backups (daily, encrypted)
- **Acceptance**: DB accepts connections, backup working, schema documented

**Task 1.3: Synapse Helm Chart & Configuration (3 days)**
- [ ] Create Helm chart for Synapse deployment
- [ ] Configure Synapse homeserver settings (ethelo1.demo.ca hardcoded for now)
- [ ] Set up email/SMTP integration (for account verification)
- [ ] Configure TLS (Let's Encrypt via cert-manager)
- [ ] Create admin user provisioning script
- **Acceptance**: Synapse running at ethelo1.demo.ca, admin login works

**Task 1.4: Setup Continuous Deployment (1 day)**
- [ ] Configure GitHub Actions for Terraform apply on merge
- [ ] Set up automated image building (Docker, ECR)
- [ ] Create safe deployment workflow (staging → production approval)
- **Acceptance**: Pushing to main triggers staging deployment automatically

**Subtotal: 9 days**

#### Developer B Tasks

**Task 1.5: Matrix Client SDK & Authentication (2 days)**
- [ ] Install & configure `matrix-js-sdk` in React project
- [ ] Build Matrix login flow (username/password)
- [ ] Implement session management (localStorage → secure storage later)
- [ ] Create auth context & hooks (`useAuth`, `useClient`)
- [ ] Add error handling & retry logic
- **Acceptance**: Can log in to Synapse, session persists across page reload

**Task 1.6: Basic Chat UI Components (3 days)**
- [ ] Create room list component
- [ ] Build message list component with pagination
- [ ] Create message input component
- [ ] Implement real-time message sync (WebSocket)
- [ ] Add basic styling (Tailwind CSS)
- [ ] Create Storybook stories for components
- **Acceptance**: Can see messages in real-time, send messages, room list updates

**Task 1.7: Admin Dashboard Skeleton (2 days)**
- [ ] Create navigation layout (sidebar, header)
- [ ] Build dashboard home page (stats overview)
- [ ] Create member list page (table layout, no functionality yet)
- [ ] Add settings/configuration page (UI only)
- [ ] Set up routing structure
- **Acceptance**: Dashboard loads, navigation works, pages render

**Task 1.8: Documentation & Setup Guide (1 day)**
- [ ] Write "Getting Started" guide for dev environment
- [ ] Create API documentation stub (OpenAPI spec template)
- [ ] Document UI component conventions
- [ ] Write Matrix/Synapse concepts guide for the team
- **Acceptance**: New developer can follow guide and get running in <1 hour

**Subtotal: 8 days**

**Sprint 1 Review**: Demo Synapse running, basic chat UI, admin dashboard skeleton

---

### Sprint 2: API Server & Member Management

#### Developer A Tasks

**Task 2.1: REST API Server Setup (2 days)**
- [ ] Create API server project (Node.js/Express or Go)
- [ ] Set up project structure, middleware (auth, logging, error handling)
- [ ] Configure OpenAPI/Swagger documentation
- [ ] Create base route handlers
- [ ] Set up PostgreSQL client with connection pooling
- **Acceptance**: Server runs, health check endpoint returns 200, Swagger UI works

**Task 2.2: Group Metadata & Management Endpoints (2.5 days)**
- [ ] Create database tables: `groups`, `members`, `roles`, `warnings`
- [ ] Add encryption policy fields to groups table:
  - `new_member_history_access` (full | partial | none)
  - `partial_history_days` (default: 7)
  - `history_retention_days` (default: 90)
  - `sensitive_rooms_config` (JSON for per-room overrides)
- [ ] Build endpoints:
  - `GET /groups/{id}` - Get group details (including encryption policy)
  - `POST /groups` - Create group (admin only, for now)
  - `PATCH /groups/{id}` - Update group settings & encryption policy
  - `GET /groups/{id}/stats` - Member count, message count, etc.
  - `GET /groups/{id}/encryption-policy` - Get current policy
- [ ] Add input validation & error responses (validate history days >= 0)
- [ ] Create integration tests
- **Acceptance**: All endpoints tested, can CRUD group metadata including encryption policy

**Task 2.3: Member Management Endpoints (2 days)**
- [ ] Build endpoints:
  - `GET /groups/{id}/members` - List members (with pagination)
  - `POST /groups/{id}/members` - Add member (invite workflow)
  - `PATCH /groups/{id}/members/{uid}` - Update member role
  - `DELETE /groups/{id}/members/{uid}` - Remove member
  - `GET /groups/{id}/members/{uid}/warnings` - Get warning history
  - `POST /groups/{id}/members/{uid}/warnings` - Issue warning
  - `POST /groups/{id}/members/{uid}/suspend` - Suspend member
- [ ] Implement warning level tracking (1/2/3 system)
- [ ] Add Matrix API calls to sync (invite users, remove from rooms)
- [ ] Write integration tests
- **Acceptance**: Member lifecycle working (invite → warning → suspend → remove)

**Task 2.4: Authentication & Authorization Middleware (1 day)**
- [ ] Implement JWT token generation (using Matrix login)
- [ ] Create `authMiddleware` for API endpoints
- [ ] Define role-based access control (admin vs moderator vs member)
- [ ] Add rate limiting (100 req/min per user)
- **Acceptance**: Unauthenticated requests return 401, role checks work

**Subtotal: 7.5 days**

#### Developer B Tasks

**Task 2.5: Admin Member Management UI (3 days)**
- [ ] Build member list table:
  - Display name, role, status, join date
  - Search/filter by name or role
  - Pagination
  - Bulk selection
- [ ] Implement member detail modal:
  - Edit role dropdown
  - View warning history
  - Issue warning form
  - Suspend member form
  - Remove member button
- [ ] Connect to API endpoints from Task 2.3
- [ ] Add loading states & error messages
- [ ] Implement confirmation dialogs for destructive actions
- **Acceptance**: Admin can manage members from UI, all actions work

**Task 2.6: Real-Time Notifications & Toast System (2 days)**
- [ ] Build toast notification component (success/error/warning/info)
- [ ] Implement notification context & hooks
- [ ] Connect API responses to toast messages
- [ ] Add real-time event listeners (new member joined, member removed, warning issued)
- [ ] WebSocket integration for live updates
- **Acceptance**: Notifications appear on all admin actions, real-time updates working

**Task 2.7: Chat Features Enhancement (2 days)**
- [ ] Implement message reactions (emoji picker)
- [ ] Add typing indicators
- [ ] Build read receipts display
- [ ] Add user presence indicators (online/offline/idle)
- [ ] Implement message search (basic)
- [ ] Add copy/quote/reply message actions
- **Acceptance**: Chat feels responsive and feature-rich

**Task 2.8: Auth UI & Session Management (1 day)**
- [ ] Build login page (username/password form)
- [ ] Add "remember me" option
- [ ] Build logout functionality
- [ ] Add session timeout warning
- [ ] Create password recovery page (stub for now)
- **Acceptance**: Can log in/out, session persists, login page is polished

**Subtotal: 8 days**

**Sprint 2 Review**: Fully functional member management (UI + API), chat enhanced, auth flows working

---

## Sprint 3-4: Moderation & Moderation Features (Weeks 5-8)

### Sprint 3: Moderation System & Warnings

#### Developer A Tasks

**Task 3.1: Moderation Database Schema & API (2 days)**
- [ ] Create tables: `warnings`, `suspensions`, `message_reports`, `moderation_log`
- [ ] Build endpoints:
  - `GET /groups/{id}/moderation/queue` - Pending reports
  - `POST /groups/{id}/reports` - Report message/user
  - `POST /groups/{id}/moderation/tickets/{id}/resolve` - Handle report
  - `GET /groups/{id}/moderation/log` - Audit trail (admin only)
  - `POST /groups/{id}/appeals` - User appeal of action
  - `GET /groups/{id}/appeals/{id}` - Review appeal
- [ ] Implement warning expiration logic (cron job or scheduled task)
- [ ] Write integration tests
- **Acceptance**: Complete moderation workflow in API, warnings auto-expire

**Task 3.2: Matrix Moderation Integration (2 days)**
- [ ] Implement message moderation actions:
  - Hide message (user sees "[redacted by moderator]")
  - Delete message permanently
  - Flag message for review (internal only)
- [ ] Create Matrix room moderation:
  - Mute/unmute user in room
  - Ban/unban user
  - Pin/unpin messages
  - Lock/unlock rooms
- [ ] Add API bridge (API request → Matrix room action)
- [ ] Create event logging for audit trail
- **Acceptance**: Moderators can take actions that sync to Matrix

**Task 3.3: User Appeal Workflow (1 day)**
- [ ] Implement appeal submission & tracking
- [ ] Build appeal review form (admin endpoint)
- [ ] Add appeal notification system (email + in-app)
- [ ] Create appeal history queries
- **Acceptance**: Users can appeal warnings/suspensions, admins can review

**Subtotal: 6.5 days**

#### Developer B Tasks

**Task 3.4: Moderation Dashboard (3 days)**
- [ ] Build moderation queue view:
  - List of pending reports
  - Report details (context, evidence, reporter)
  - Resolution form (approve/dismiss/escalate)
- [ ] Create warning management UI:
  - Issue warning form
  - Warning history timeline
  - Auto-escalation display
  - Appeal status
- [ ] Add suspension management:
  - Suspend user form (date picker)
  - View active suspensions
  - Manual unsuspend button
- [ ] Build audit log viewer (read-only, filterable by user/action/date)
- **Acceptance**: Moderators can review & resolve reports, manage warnings through UI

**Task 3.5: Message Moderation UI (2 days)**
- [ ] Add context menu to messages (right-click or ... button):
  - Flag message
  - Hide message
  - Delete message
  - Report user
- [ ] Show moderation status badges on messages (hidden, flagged, etc.)
- [ ] Create moderation notes UI (add notes to flagged messages)
- [ ] Implement modal for viewing full message context before action
- **Acceptance**: Moderators can moderate from chat interface

**Task 3.6: User Appeal & Settings Page (1 day)**
- [ ] Build appeal submission form (for users who are warned/suspended)
- [ ] Create user preferences page:
  - Email notification settings
  - Privacy settings (DM visibility)
  - Block list UI
- [ ] Add account info display (member since, roles)
- **Acceptance**: Users can appeal and manage account settings

**Subtotal: 6 days**

**Sprint 3 Review**: Complete moderation workflow (report → review → action), warning system fully functional, encryption policy configurable

---

### Sprint 4: Threading, DMs & Blocking

#### Developer A Tasks

**Task 4.1: Thread Data Model & API (2 days)**
- [ ] Design thread schema in PostgreSQL (if not using Matrix native)
- [ ] Build Thread endpoints:
  - `GET /groups/{id}/rooms/{rid}/threads` - List threads
  - `GET /groups/{id}/rooms/{rid}/threads/{tid}` - Get thread details
  - `POST /groups/{id}/rooms/{rid}/threads/{tid}/pin` - Pin thread
  - `POST /groups/{id}/rooms/{rid}/threads/{tid}/lock` - Lock thread
  - `POST /groups/{id}/rooms/{rid}/threads/{tid}/summary` - Get summary
- [ ] Implement thread-specific history policy:
  - When new member joins thread (mid-discussion), share all thread session keys
  - Locked/completed threads don't rotate keys (easier to share full history)
  - Active threads share keys per room's history policy (typically full thread context)
- [ ] Integrate with Matrix thread API (`m.in_reply_to`)
- **Acceptance**: Thread API fully functional, threaded conversations persist, new thread joiners can see thread context

**Task 4.2: Direct Message & Blocking API (2 days)**
- [ ] Create DM endpoints:
  - `GET /groups/{id}/users/{uid}/dms` - List conversations
  - `POST /groups/{id}/users/{uid}/dms/new` - Start DM with user
  - `GET /groups/{id}/users/{uid}/dms/{dmid}/messages` - Get DM history
- [ ] Create blocking endpoints:
  - `POST /groups/{id}/users/{uid}/blocks` - Block user
  - `GET /groups/{id}/users/{uid}/blocks` - List blocked users
  - `DELETE /groups/{id}/users/{uid}/blocks/{bid}` - Unblock
  - Check blocks on DM creation (prevent blocked users from DMing)
- [ ] Implement Matrix DM room creation logic
- [ ] Add validation (can't block own account, can unblock self)
- **Acceptance**: DM creation and blocking working, blocked users can't message

**Task 4.4: End-to-End Encryption for DMs (1 day)**
- [ ] Configure Megolm encryption on DM rooms (Matrix handles this)
- [ ] Ensure device key verification workflow
- [ ] Add E2EE indicator to UI (show 🔒 on encrypted rooms)
- [ ] Document key rotation process
- **Acceptance**: DM rooms automatically encrypted, users see encryption status

**Subtotal: 5 days**

#### Developer B Tasks

**Task 4.4: Thread UI Components (2.5 days)**
- [ ] Build thread list component:
  - Display thread preview (root message + recent replies)
  - Message count and last activity
  - Pin/lock badges
  - Click to expand thread
- [ ] Create thread view:
  - Full thread conversation
  - Thread header (root message, metadata)
  - Reply form at bottom
  - Pin/lock controls (if moderator)
- [ ] Add thread collapse/expand animation
- [ ] Implement thread breadcrumb navigation
- **Acceptance**: Users can see threads, click to expand, reply to threads

**Task 4.5: Direct Message UI (2 days)**
- [ ] Build DM list sidebar:
  - List of conversations
  - Search conversations
  - Unread badge counts
  - Last message preview
  - Click to open conversation
- [ ] Create DM conversation view:
  - Message history
  - Message input
  - Typing indicator ("User is typing...")
  - Read receipts
- [ ] Add DM notification badge
- [ ] Implement DM search
- **Acceptance**: Can send/receive DMs, see conversation history, real-time updates

**Task 4.6: Blocking UI & Privacy Controls (1 day)**
- [ ] Build block list view (in user settings)
- [ ] Add block button to user profiles
- [ ] Show "user is blocked" message in attempted DMs
- [ ] Add unblock button with confirmation
- **Acceptance**: Users can block/unblock, no messages from blocked users visible

**Subtotal: 5.5 days**

**Sprint 4 Review**: Threading fully functional, DMs working with E2EE, blocking prevents communication

---

## Sprint 5-6: AT Protocol Integration (Weeks 9-12)

### Sprint 5: AT Protocol Identity & Bridge Service

#### Developer A Tasks

**Task 5.1: DID Service & AT Protocol Bridge (2.5 days)**
- [ ] Create DID generation service:
  - Generate `did:web:{groupDomain}:{username}` DIDs
  - Create DID documents (public key, resolver endpoints)
  - Store DID registry in database
- [ ] Implement DID resolver endpoint (HTTP GET for DID documents)
- [ ] Create DID-to-Matrix mapping service
- [ ] Build DID-to-Bluesky handle mapping
- [ ] Write DID generation tests
- **Acceptance**: Can generate DIDs, resolve them via HTTP, mappings stored and retrievable

**Task 5.2: Custom AT Protocol Lexicon (2 days)**
- [ ] Define lexicon schemas:
  - `demo.groups.group` (group metadata)
  - `demo.groups.member` (member info)
  - `demo.groups.post` (posts/announcements)
  - `demo.groups.warning` (warning records)
- [ ] Create lexicon JSON files (NSID format)
- [ ] Build validators for lexicon records
- [ ] Document lexicon for developers
- **Acceptance**: Lexicon schemas defined, validators working, docs clear

**Task 5.3: AT Protocol SDK Integration (1.5 days)**
- [ ] Install atproto SDK (`@atproto/sdk`)
- [ ] Implement PDS client (basic records reading/writing)
- [ ] Build record creation/update/delete methods
- [ ] Add signing logic (using DID keys)
- [ ] Implement error handling & retry logic
- **Acceptance**: Can create/read AT Protocol records, signing works

**Subtotal: 6 days**

#### Developer B Tasks

**Task 5.4: User Identity & Handle Management UI (2 days)**
- [ ] Build user profile page:
  - Display DID
  - Display Bluesky handle (if applicable)
  - Display Matrix ID
  - Show identity verification status
- [ ] Create DID/handle generation UI:
  - Button to generate DID (one-time)
  - Handle customization (if allowed)
  - Copy-to-clipboard buttons
- [ ] Add identity verification form (email, etc.)
- **Acceptance**: Users can view their identity, identifiers clearly displayed

**Task 5.5: Admin AT Protocol Configuration UI (2 days)**
- [ ] Build admin page for group AT Protocol settings:
  - Enable/disable public posting
  - Configure group DID
  - Set public posting relay
  - View lexicon status
- [ ] Create member identity management (admin can reset DIDs if needed)
- [ ] Build test interface for publishing AT Protocol records
- **Acceptance**: Admins can configure group's AT Protocol integration

**Task 5.6: Documentation & Integration Guide (1 day)**
- [ ] Write "AT Protocol Integration" technical guide
- [ ] Document DID generation flow
- [ ] Create API examples for public posting
- [ ] Write troubleshooting guide
- **Acceptance**: Developers can understand and modify AT Protocol integration

**Subtotal: 5 days**

**Sprint 5 Review**: DIDs working, AT Protocol lexicons defined, basic integration tested

---

### Sprint 6: Public Posting & Relay Integration

#### Developer A Tasks

**Task 6.1: Public Post Bridge API (2 days)**
- [ ] Build endpoints:
  - `POST /groups/{id}/publish` - Publish group message to AT Protocol
  - `GET /groups/{id}/posts` - Get published posts
  - `GET /groups/{id}/posts/{pid}` - Get single post
  - `DELETE /groups/{id}/posts/{pid}` - Unpublish post (soft-delete)
- [ ] Implement post signing (DID + key)
- [ ] Create post metadata:
  - Link back to Matrix room/thread
  - Author DID
  - Group DID reference
  - Timestamp
- [ ] Add validation (only admins can publish certain content types)
- [ ] Write integration tests
- **Acceptance**: Posts can be published to AT Protocol, records retrievable

**Task 6.2: Relay Federation (Optional but Recommended for Beta) (1.5 days)**
- [ ] Integrate with Bluesky relay or create small test relay
- [ ] Implement firehose subscription (receive Bluesky posts about group)
- [ ] Build relay health check endpoint
- [ ] Create relay sync job (daily)
- [ ] Add relay configuration to admin API
- **Acceptance**: Posts published to relay, relay responds with 200, posts visible in test relay

**Task 6.3: Rate Limiting & Quota Management (1 day)**
- [ ] Implement per-user posting quota (e.g., 10 posts/day)
- [ ] Add rate limiting to publishing endpoints
- [ ] Create quota reset scheduler
- [ ] Log quota violations for audit
- **Acceptance**: Users can't exceed post limits, quota tracking works

**Subtotal: 4.5 days**

#### Developer B Tasks

**Task 6.4: Public Post Publishing UI (2 days)**
- [ ] Build "publish to Bluesky" button in chat:
  - Show when public posting enabled
  - Show post preview before publishing
  - Display confirmation dialog
  - Show published post with link
- [ ] Create public post feed view (for admins):
  - Show all published posts
  - Unpublish button
  - View on Bluesky link (if applicable)
- [ ] Add post scheduling (optional, basic version)
- **Acceptance**: Users can publish messages to Bluesky, see published posts

**Task 6.5: Public Feed Display (1.5 days)**
- [ ] Create public-facing group feed page (read-only):
  - `/groups/{id}/public` - Public posts from group
  - Display post author, timestamp, content
  - Link to threaded discussion
- [ ] Implement pagination/infinite scroll
- [ ] Add search in public posts
- [ ] Mobile-responsive design
- **Acceptance**: Public can view group's public posts without login

**Task 6.6: Integration Testing & Demo Script (1 day)**
- [ ] Write end-to-end test:
  - Create group → Add member → Post in chat → Publish to AT Protocol → Verify on relay
- [ ] Create demo script (automated walkthrough)
- [ ] Document publishing workflow
- **Acceptance**: Demo can run end-to-end without errors

**Subtotal: 4.5 days**

**Sprint 6 Review**: Public posting to AT Protocol working, posts visible on relay, public feed display functional

---

## Sprint 7-8: Provisioning Automation & Monitoring (Weeks 13-16)

### Sprint 7: Infrastructure-as-Code & Provisioning Automation

#### Developer A Tasks

**Task 7.1: Terraform Modules for Group Provisioning (3 days)**
- [ ] Create Terraform modules:
  - `modules/synapse-instance/` - Helm deployment + config
  - `modules/database/` - PostgreSQL instance
  - `modules/networking/` - DNS, TLS, ingress
  - `modules/storage/` - S3 bucket
- [ ] Implement variable inputs (group name, domain, resource tier)
- [ ] Create outputs (endpoints, access info)
- [ ] Write Terraform validation tests
- [ ] Document variables and outputs
- **Acceptance**: Terraform plan shows complete infrastructure, no errors

**Task 7.2: Provisioning Orchestration Script (1.5 days)**
- [ ] Create `provision-group.sh` script:
  - Validates input (group name, admin DID)
  - Allocates next subdomain
  - Runs Terraform apply
  - Creates initial DB schema
  - Creates admin user
  - Registers DID
  - Sends notification
- [ ] Add error handling & rollback (if Terraform fails)
- [ ] Create provisioning status tracking
- [ ] Test with dry-run
- **Acceptance**: Script provisions complete group in <5 minutes, error handling works

**Task 7.3: API Provisioning Endpoint (1.5 days)**
- [ ] Build `/admin/provision` endpoint:
  - Accepts group creation request
  - Validates authorization
  - Queues provisioning job
  - Returns status URL
- [ ] Implement async job queue (Bull or similar)
- [ ] Create webhook for status updates
- [ ] Add provisioning log storage
- **Acceptance**: API can trigger provisioning, webhooks fire, logs captured

**Subtotal: 6 days**

#### Developer B Tasks

**Task 7.4: Monitoring Dashboard (Synapse/DB Metrics) (2.5 days)**
- [ ] Configure Prometheus scraping:
  - Synapse metrics (room count, user count, messages)
  - PostgreSQL metrics (connections, queries, disk)
  - API server metrics (request latency, error rate)
- [ ] Build Grafana dashboards:
  - Group health overview (one dashboard per group)
  - System health (CPU, memory, disk)
  - Message throughput
  - User activity heatmap
  - API performance
- [ ] Add alerting rules (CPU >80%, DB disk >85%, API errors >5%)
- **Acceptance**: Dashboards display real data, alerts configured

**Task 7.5: Logging & Audit Trail (2 days)**
- [ ] Set up centralized logging (ELK or Loki):
  - Synapse application logs
  - API server logs
  - Audit trail (user actions, admin actions)
  - Matrix event logs
- [ ] Create log indexing & searchability
- [ ] Build log viewer in admin dashboard
- [ ] Implement retention policies (90 days default)
- **Acceptance**: Can search logs, audit trail visible in UI, retention working

**Task 7.6: Backup & Disaster Recovery (1.5 days)**
- [ ] Implement automated backups:
  - Database backup (daily, encrypted)
  - Media backup (daily)
  - Helm chart snapshot
- [ ] Create restore test (verify backups work)
- [ ] Document recovery procedure
- [ ] Add backup status to monitoring dashboard
- **Acceptance**: Backups run daily, restore tested, procedures documented

**Subtotal: 6 days**

**Sprint 7 Review**: Complete provisioning automation working, monitoring fully operational, backups tested

---

### Sprint 8: Security, Testing & Beta Release

#### Developer A Tasks

**Task 8.1: Security Hardening (2.5 days)**
- [ ] Implement HTTPS/TLS everywhere
- [ ] Add security headers (CSP, HSTS, X-Frame-Options)
- [ ] Implement JWT token refresh + rotation
- [ ] Add CORS policy (restrict to group domain)
- [ ] Implement rate limiting on all endpoints
- [ ] Add input sanitization/validation
- [ ] Scan dependencies for vulnerabilities (Snyk)
- [ ] Document security practices
- **Acceptance**: Security checklist passed, no critical vulnerabilities

**Task 8.2: Load Testing & Performance Tuning (1.5 days)**
- [ ] Create load test scenarios (k6 or JMeter):
  - 100 concurrent users chatting
  - 1000 messages in quick succession
  - Provisioning under load
- [ ] Run load tests, identify bottlenecks
- [ ] Optimize database queries (indices, connection pooling)
- [ ] Configure caching (Redis for frequently accessed data)
- [ ] Tune Synapse workers (if needed)
- **Acceptance**: Can handle 100 concurrent users without degradation

**Task 8.3: Comprehensive Integration Testing (1.5 days)**
- [ ] Write end-to-end test suite:
  - User signup → chat → DM → block → warning → suspend
  - Admin provisioning → member management → moderation
  - Public posting → AT Protocol publish
- [ ] Create CI/CD tests (run on every merge)
- [ ] Test Matrix federation (if applicable)
- [ ] Document test procedures
- **Acceptance**: 95%+ tests passing in CI/CD

**Subtotal: 5.5 days**

#### Developer B Tasks

**Task 8.4: UI Polish & Accessibility (2 days)**
- [ ] Audit accessibility (WCAG 2.1 AA):
  - Keyboard navigation
  - Screen reader support
  - Color contrast
  - Focus indicators
- [ ] Implement dark mode toggle
- [ ] Mobile responsiveness testing & fixes
- [ ] Performance optimization (bundle size, lazy loading)
- [ ] Visual polish (animations, transitions, spacing)
- **Acceptance**: App is accessible, mobile works well, no layout issues

**Task 8.5: Comprehensive Documentation (2 days)**
- [ ] Write user guide:
  - Getting started
  - Chat features
  - DM & blocking
  - Reporting violations
- [ ] Write admin guide:
  - Member management
  - Moderation workflows
  - Provisioning new groups
  - Troubleshooting
- [ ] Write developer documentation:
  - Architecture overview
  - API reference (auto-generated from OpenAPI)
  - Contributing guide
  - Deployment guide
- [ ] Create video tutorials (optional, basic)
- **Acceptance**: Docs cover all major features, user can follow without support

**Task 8.6: Beta Release Preparation & Launch (1 day)**
- [ ] Create release checklist
- [ ] Deploy to staging → run final tests
- [ ] Write release notes
- [ ] Create status page (uptime monitoring)
- [ ] Set up support email/chat
- [ ] Deploy to production
- [ ] Announce beta release
- **Acceptance**: Live at https://ethelo1.demo.ca, team can demonstrate to stakeholders

**Subtotal: 5.5 days**

**Sprint 8 Review**: Production-ready beta launched, security hardened, fully documented

---

## Development Timeline Summary

| Week | Sprint | Focus | Developer A | Developer B | Deliverable |
|------|--------|-------|------------|------------|-------------|
| 1-4 | 1-2 | Foundation | Infrastructure setup, Synapse, API | Chat UI, Member mgmt | Basic group working |
| 5-8 | 3-4 | Moderation + History | Moderation system, Encryption policy, DMs | Moderation UI, History settings, Blocking | Full moderation + DMs + History policy |
| 9-12 | 5-6 | AT Protocol | DIDs, Lexicon, Bridge | Identity UI, Publishing | Public posting working |
| 13-16 | 7-8 | Production | Provisioning, Testing | Monitoring, Docs (+ encryption docs) | Beta Release 🎉 |

---

## Task Dependency Map

```
Sprint 1-2:
├── K8s Cluster (A) ────────┐
├── PostgreSQL (A) ─────┐   │
├── Synapse Deploy (A) ─┴──→├─→ Auth UI & Chat (B)
└── API Server (A) ────────→┘
    ├─ Group Endpoints (including encryption policy config)
    └─ Member Endpoints

Sprint 3-4:
├── Member API (A, Sprint 2) ──→ Member UI (B)
├── Encryption Policy API (A) ──→ Encryption Policy UI (B, Task 3.7)
├── Matrix History Sharing (A, Task 3.2) ──→ Group Settings UI (B)
├── Moderation API (A) ──────→ Moderation UI (B)
├── DM/Blocking API (A) ────→ DM UI (B)
└── Threading (A) with history ──→ Threading UI (B)

Sprint 5-6:
├── DID Service (A) ──→ Profile UI (B)
├── Lexicon (A) ────→ Identity UI (B)
└── AT Protocol SDK (A) ──→ Public Post UI (B) ──→ Publish (A)

Sprint 7-8:
├── Terraform Modules (A) ───→ Provisioning Endpoint (A)
├── Monitoring Setup (A) ────→ Dashboards (B)
├── Logging Setup (A) ───────→ Log Viewer (B)
├── Security (A) + Testing (A)
└── Docs (B, with encryption policy section) → Beta Release
```

---

## Risk Mitigation

| Risk | Probability | Impact | Mitigation |
|------|-------------|--------|-----------|
| **Matrix/Synapse learning curve** | Medium | High | Spike/POC in week 0; budget extra time sprint 1 |
| **Encryption & history visibility trade-offs** | Low | High | Design decision (Option 2) locked in; admin policy controls mitigate concerns |
| **AT Protocol SDK limitations** | Low | Medium | Maintain custom bridge if SDK insufficient |
| **Infrastructure cost overruns** | Low | High | Use managed services (RDS, EKS); set budget alerts |
| **Security audit failures** | Low | High | Run security scan early (sprint 7); fix issues iteratively |
| **Load testing reveals scaling issues** | Medium | Medium | Add Redis caching, DB optimization from sprint 7 |
| **Team member unavailability** | Low | High | Cross-train on key systems; document decisions |
| **Third-party service outages** (Synapse, Matrix SDK bugs) | Low | High | Monitor GitHub issues; maintain workarounds list |

---

## Quality Gates & Acceptance Criteria for Beta

**Code Quality**:
- ✅ Unit test coverage > 70%
- ✅ Integration test coverage > 50%
- ✅ Zero critical security vulnerabilities
- ✅ All code reviewed by peer

**Performance**:
- ✅ Chat message latency < 500ms
- ✅ API response time < 200ms (p95)
- ✅ Page load time < 3 seconds
- ✅ Support 100 concurrent users

**Documentation**:
- ✅ All APIs documented (OpenAPI)
- ✅ User guide exists
- ✅ Admin guide exists
- ✅ Developer guide exists

**Operations**:
- ✅ Monitoring & alerting operational
- ✅ Backup/restore tested
- ✅ 24-hour uptime achieved
- ✅ Runbooks documented

**User Experience**:
- ✅ No critical UI bugs
- ✅ Mobile responsive
- ✅ Accessible (WCAG 2.1 AA)
- ✅ All core features working
- ✅ New members can see message history (per policy)
- ✅ Encryption transparent to users (secure by default)

---

## Weekly Sync Format

**Daily Standup (15 min, async in Slack or sync at fixed time)**:
- What did you complete yesterday?
- What are you working on today?
- Any blockers?

**Friday Sprint Sync (1 hour, end of week)**:
- Sprint review (demo completed work)
- Sprint retrospective (what went well, what to improve)
- Backlog grooming (plan next sprint)

**Bi-weekly Architecture Sync (1 hour)**:
- Review architecture decisions
- Discuss major changes
- Alignment on upcoming work

---

## Success Criteria for Beta Launch

✅ **One fully operational group instance**: Users can create accounts, chat, use moderation features  
✅ **Admin controls working**: Member management, warnings, suspensions, moderation  
✅ **Encryption with history access**: All communications encrypted, admins control new member history visibility  
✅ **AT Protocol integration**: Groups have DIDs, public posts to Bluesky  
✅ **Encrypted end-to-end**: All communications encrypted by default (Megolm)  
✅ **Production-ready infrastructure**: Monitored, backed up, secure  
✅ **Documented & supportable**: Team can operate without developers present  
✅ **Performance acceptable**: Handles expected user load  
✅ **Security audited**: Third-party security review completed (or planned for post-beta)

---

## Post-Beta Roadmap (For Future Phases)

After beta launch, the following would be next priorities:

**Phase 2 (Post-Beta)**:
- Multi-group provisioning UI (self-service)
- Advanced analytics & reporting
- Single sign-on (SAML/OIDC)
- Custom branding per group

**Phase 3 (Long-term)**:
- Relay federation (groups can interoperate)
- AI-assisted moderation & summaries
- Advanced voting/polling features
- Integration with other AT Protocol apps

---

## Notes for Development

- **Encryption policy trade-off**: Sharing recent session keys with new members improves UX at slight cost to Perfect Forward Secrecy. This is intentional and documented. Sensitive groups can opt out (set to "none").
- **History retention**: Don't keep session keys indefinitely. Implement a cron job to delete keys older than `historyRetentionDays` (default: 90 days).
- **Pair programming**: Schedule pair sessions for complex architectural decisions (1-2x per week)
- **Code reviews**: All PRs reviewed before merge; aim for <24hr turnaround
- **Documentation**: Write as you code; don't leave it until the end
- **Communication**: Default to asynchronous (Slack/PRs); sync only when necessary
- **Testing**: Write tests alongside code, not after
- **Deployment**: Deploy to staging first, then production after approval
- **Monitoring**: Get monitoring in place early; pain points show up in metrics

---

This schedule is aggressive but achievable with two strong full-time developers. The key is staying focused on beta MVP scope and not adding features beyond what's listed above.