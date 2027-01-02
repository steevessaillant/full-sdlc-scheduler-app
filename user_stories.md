# User stories

Every user story in Jira, by epic. Jira holds the details and the official status.

Format: `[x] key - title - epic - Scrum iteration - IsFunctional [x]`. "Not planned" means that the story is in the backlog.
A story is checked when it is **Terminé** in Jira, in the pull request that delivers it.
A product epic is one feature, and its stories are slices from the screen to the database, in the order we build them
([methodology.md](methodology.md)).
**IsFunctional** is checked for a real business story, and empty for plumbing: technical work, tests and tools.

## E1 Project foundation & CI/CD (SCRUM-5)

- [ ] SCRUM-3 - As an operator, I want health checks, structured logging and consistent error handling so that the service is observable - E1 Project foundation & CI/CD - Not planned - IsFunctional [ ]
- [x] SCRUM-11 - As a developer, I want a solution skeleton (React/TS, C# API, SQL) so that the team can start building - E1 Project foundation & CI/CD - Scrum Iteration 1 - IsFunctional [ ]
- [x] SCRUM-12 - As a developer, I want a CI pipeline that runs every test layer so that regressions are caught early - E1 Project foundation & CI/CD - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-13 - As a developer, I want seed data and one-command local setup so that I can demo and test quickly - E1 Project foundation & CI/CD - Not planned - IsFunctional [ ]
- [x] SCRUM-42 - As a teacher, I want one visual report of every test layer so that students can see the test pyramid and its traceability - E1 Project foundation & CI/CD - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-44 - As a reviewer, I want the AI review to check library usage against current documentation (Context7) so that outdated or misused APIs are caught - E1 Project foundation & CI/CD - Not planned - IsFunctional [ ]
- [ ] SCRUM-94 - As a teacher, I want to deploy the released images to a cloud from a fork so that students can see a real hosted environment - E1 Project foundation & CI/CD - Not planned - IsFunctional [ ]

## E2 Book and manage appointments (SCRUM-6)

- [ ] SCRUM-14 - As a user, I want to see the appointments in a list so that I know what is booked - E2 Book and manage appointments - Scrum Iteration 1 - IsFunctional [x]
- [ ] SCRUM-15 - As a user, I want to book a time slot with a simple form so that my appointment is in the list - E2 Book and manage appointments - Scrum Iteration 1 - IsFunctional [x]
- [ ] SCRUM-16 - As a user, I want to list appointments for a date range so that I can see my schedule - E2 Book and manage appointments - Scrum Iteration 1 - IsFunctional [x]
- [ ] SCRUM-17 - As a user, I want to update or cancel an appointment so that my schedule stays accurate - E2 Book and manage appointments - Not planned - IsFunctional [x]
- [ ] SCRUM-1 - As a user, I want to search and filter appointments so that I can find one quickly - E2 Book and manage appointments - Not planned - IsFunctional [x]
- [ ] SCRUM-4 - As a user, I want to export appointments to iCalendar (.ics) so that I can import them into other calendars - E2 Book and manage appointments - Not planned - IsFunctional [x]

## E3 Calendar views (SCRUM-7)

- [ ] SCRUM-20 - As a user, I want month, week and day calendar views so that I can see my schedule at a glance - E3 Calendar views - Not planned - IsFunctional [x]
- [ ] SCRUM-21 - As a user, I want to open the booking form from a calendar slot so that I can book from the calendar - E3 Calendar views - Not planned - IsFunctional [x]
- [ ] SCRUM-22 - As a user, I want to edit or cancel an appointment from the calendar so that I can fix mistakes - E3 Calendar views - Not planned - IsFunctional [x]
- [ ] SCRUM-2 - As a user, I want correct time zone handling so that appointments show the right time wherever I am - E3 Calendar views - Not planned - IsFunctional [x]
- [ ] SCRUM-24 - As a user, I want loading, empty and error states and an accessible UI so that the app is usable for everyone - E3 Calendar views - Not planned - IsFunctional [x]

## E4 Recurring appointments (SCRUM-8)

- [ ] SCRUM-25 - As a user, I want recurring appointments (daily, weekly, monthly) so that I don't rebook repeatedly - E4 Recurring appointments - Not planned - IsFunctional [x]
- [ ] SCRUM-26 - As a user, I want to edit or cancel one occurrence or the whole series so that I keep control of recurring events - E4 Recurring appointments - Not planned - IsFunctional [x]

## E5 Sign-in and permissions (SCRUM-9)

- [ ] SCRUM-28 - As a user, I want to sign in so that my schedule is private - E5 Sign-in and permissions - Not planned - IsFunctional [x]
- [ ] SCRUM-29 - As a user, I want my data isolated from other users so that nobody else sees my appointments - E5 Sign-in and permissions - Not planned - IsFunctional [x]

## E10 Prevent double bookings (SCRUM-142)

- [ ] SCRUM-18 - As a user, I want double bookings rejected so that a resource is never booked twice at once - E10 Prevent double bookings - Not planned - IsFunctional [x]

## E11 Manage resources (SCRUM-143)

- [ ] SCRUM-19 - As an admin, I want to add resources (rooms, people, equipment) and see them in a list so that appointments can be assigned to them - E11 Manage resources - Not planned - IsFunctional [x]
- [ ] SCRUM-23 - As an admin, I want to rename and delete resources so that the list stays correct - E11 Manage resources - Not planned - IsFunctional [x]

## E12 Reminders (SCRUM-144)

- [ ] SCRUM-27 - As a user, I want reminders before an appointment so that I don't miss it - E12 Reminders - Not planned - IsFunctional [x]

## E6 Quality & test pyramid (SCRUM-10)

- [x] SCRUM-30 - As a developer, I want unit test standards and a coverage gate so that the base of the pyramid is strong - E6 Quality & test pyramid - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-31 - As a developer, I want API integration tests against a real database so that data access and HTTP contracts are verified - E6 Quality & test pyramid - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-32 - As a developer, I want React component tests with a mocked API so that UI behaviour is verified without a backend - E6 Quality & test pyramid - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-33 - As a QA engineer, I want Playwright end-to-end tests for critical journeys so that the full stack is verified - E6 Quality & test pyramid - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-43 - As a test automation engineer, I want UI tests to start already signed in so that only the sign-in page test uses the real form - E6 Quality & test pyramid - Not planned - IsFunctional [ ]
- [x] SCRUM-134 - As a developer, I want method coverage in the code coverage report so that I can see which methods no test runs - E6 Quality & test pyramid - Scrum Iteration 1 - IsFunctional [ ]

## E7 Bootstrapping and plumbing (SCRUM-46)

- [x] SCRUM-45 - As a new team member, I want one setup script and ready-made VS Code tasks so that I can start working without pasting commands - E7 Bootstrapping and plumbing - Scrum Iteration 1 - IsFunctional [ ]

## E8 Functional coverage (SCRUM-49)

- [x] SCRUM-50 - As a test architect, I want one requirements catalogue so that every test can point to an exact behaviour - E8 Functional coverage - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-51 - As a product owner, I want a separate Allure report for functional coverage so that I can see which requirements are proven - E8 Functional coverage - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-52 - As a product owner, I want the listed sources read automatically, starting with Jira, so that the catalogue follows the business rules - E8 Functional coverage - Not planned - IsFunctional [ ]
- [ ] SCRUM-53 - As a product owner, I want an AI agent to choose the sources and propose the missing requirements so that I only review and approve - E8 Functional coverage - Not planned - IsFunctional [ ]
- [ ] SCRUM-54 - As a developer, I want mutation testing on the business rules so that weak tests are found - E8 Functional coverage - Not planned - IsFunctional [ ]
- [ ] SCRUM-55 - As a product owner, I want a warning when a source changes an approved requirement so that no test is silently out of date - E8 Functional coverage - Not planned - IsFunctional [ ]
- [ ] SCRUM-56 - As a reviewer, I want a second AI to check that each acceptance criterion is really proven by its test and met by the code - E8 Functional coverage - Not planned - IsFunctional [ ]
- [ ] SCRUM-57 - As a product owner, I want to add another type of source, such as a URL or a PDF, so that rules written outside Jira are covered - E8 Functional coverage - Not planned - IsFunctional [ ]
- [x] SCRUM-147 - As the product owner, I want the examples I approve to run as tests (Gherkin) so that I can see that each rule is tested - E8 Functional coverage - Scrum Iteration 1 - IsFunctional [ ]

## E9 One-command pipeline (SCRUM-96)

- [ ] SCRUM-100 - As a product owner, I want each story checked for readiness so that only complete stories are built automatically - E9 One-command pipeline - Not planned - IsFunctional [ ]
- [ ] SCRUM-101 - As a product owner, I want AI agents to build a ready story, tests first, so that I only review the result - E9 One-command pipeline - Not planned - IsFunctional [ ]
- [x] SCRUM-102 - As the owner, I want to start the pipeline with one command so that AI builds the next Jira story and opens a pull request - E9 One-command pipeline - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-103 - As the reviewer, I want one command line tool to check a pull request against its acceptance criteria so that I can decide quickly - E9 One-command pipeline - Not planned - IsFunctional [ ]
- [ ] SCRUM-130 - As the owner, I want the AI review to use a code review skill so that it finds more bugs - E9 One-command pipeline - Scrum Iteration 1 - IsFunctional [ ]
- [ ] SCRUM-131 - As the owner, I want the AI developer to use skills for the story check and the test design so that stories are built with better tests - E9 One-command pipeline - Scrum Iteration 1 - IsFunctional [ ]
- [x] SCRUM-145 - As the product owner, I want a published page of the tickets with open questions so that I know what waits for my answer - E9 One-command pipeline - Scrum Iteration 1 - IsFunctional [ ]
