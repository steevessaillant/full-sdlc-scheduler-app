---
id: "NFR-004"
title: "Security: authentication, secrets and data isolation"
type: "nonfunctional"
category: "security"
focus_track: "security"
priority: "P0"
status: "draft"
version: "1.0"
created: "2027-01-01"
author: "requirement-author-agent"
reviewer: ""
source_files: ["docs/requirements/jira-backlog-snapshot.md", "CLAUDE.md"]
test_files: []
verification_method: "test"
---

# NFR-004: Security: auth, secrets, data isolation

Anchor: ISO/IEC 27001. Jira: SCRUM-28, SCRUM-29, SCRUM-34, SCRUM-13. Related: FR-010 (auth).

## Requirements
1. Passwords SHALL be stored hashed, never in plaintext (SCRUM-28).
2. The API SHALL issue JWTs; protected endpoints SHALL return 401 without a valid token (SCRUM-28).
3. The web client SHALL store the session securely and handle token expiry (SCRUM-28).
4. Appointments and resources SHALL be scoped to their owner; another user's record SHALL return 404. Admin role manages resources; standard role cannot (SCRUM-29).
5. CI/CD secrets SHALL come from GitHub Secrets, never committed (SCRUM-34). Production deployment is gated by GitHub Environment required-reviewer approval (NFR-008).
6. Seed data SHALL NOT be applied in production configuration (SCRUM-13).
7. Authorization and isolation behaviours SHALL be covered by integration tests (NFR-001).

## Current status
PLANNED. No authentication code exists. Requirement 5 is met for CI: the Claude credential is a GitHub secret. CI also scans the packages for known vulnerabilities and the code with CodeQL (ADR-002).

## Open questions (not decided; nothing invented)
- Password hashing algorithm and parameters.
- Token lifetime and refresh/expiry policy; where the web client stores the token.
- HTTPS/TLS requirements, including at staging/production.
- Rate limiting / brute-force protection.
- CORS policy between web and API.
- Hosting target for staging and production (affects secrets and TLS handling).
