# Course Platform

[![CI](https://github.com/rupinski75/course-platform/actions/workflows/ci.yml/badge.svg)](https://github.com/rupinski75/course-platform/actions/workflows/ci.yml)

A Ruby on Rails course platform in development: admins author courses and lessons in Markdown, students enroll, work through lessons and track their progress. It is intended to present [App Academy Open Ruby & Rails courses](https://github.com/rupinski75/aa-public-ruby-curriculum) which are no longer available in a hosted form.

## Demo

Live at https://learn.rupinski.pl

| Role | Email | Password |
|------|-------|----------|
| Student | student@demo | demopass123 |
| Admin | admin@demo | demopass123 |

## How it works

- Two Devise roles: admin, student. Admin can CRUD courses, sections and lessons. Student can enroll and mark lessons as done or undone.
- Courses have sections, sections have lessons, shallow routes keep URLs short.
- Enrollment and lesson completion are join tables with unique pair indexes, duplicates are rejected at the database level.
- User's course progress is displayed on the course outline page and the student dashboard.
- Lessons done/undone buttons and toggles are wired via Turbo streams and broadcasts, so toggles update in place without a page reload. Inline admin forms stream validation errors back into the form.
- Lesson content renders from Markdown via kramdown, sanitized to an allowlist of tags to ensure a safe html.

## Stack

* Ruby 4.0.10, Rails 8.1, PostgreSQL, Tailwind, Hotwire (Turbo Streams), Devise, RSpec
* CI on GitHub Actions with default checks (brakeman, bundler-audit, importmap audit, rubocop) and RSpec specs
* RSpec suite: 100+ examples, request specs per resource plus model specs
* Deployed with Kamal to a Docker container behind a TLS reverse proxy with a Let's Encrypt certificate
* Development: features were built on branches and merged via pull requests after CI passed ([merged PRs](https://github.com/rupinski75/course-platform/pulls?q=author%3Arupinski75+sort%3Aupdated-desc+is%3Apr+state%3Amerged))

## Schema

```mermaid
erDiagram
    USERS ||--o{ ENROLLMENTS : enrolls
    COURSES ||--o{ ENROLLMENTS : ""
    USERS ||--o{ LESSON_COMPLETIONS : completes
    LESSONS ||--o{ LESSON_COMPLETIONS : ""
    COURSES ||--o{ SECTIONS : contains
    SECTIONS ||--o{ LESSONS : contains
```

## Run locally

```bash
git clone https://github.com/rupinski75/course-platform.git
cd course-platform
docker compose up -d # PostgreSQL database
bin/rails db:prepare
bin/rails server
```
## Roadmap

- [x] Dashboard listing enrolled courses and their progress
- [x] Continue button jumping to the first unfinished lesson of a course
- [x] Next-lesson link on the lesson page
- [ ] Daily learning streak via a background job
- [x] Lesson content rendered as Markdown to import AAO Curriculum
- [ ] UI polish
- [ ] Toast auto dismiss via Stimulus
- [ ] CI-built docker images
- [ ] Loading the App Academy Open curriculum into the live instance
