# Healthcare Reviews — MVP

## The brief

> Backend MVP test task. A small paid task to evaluate approach, structure, and
> code quality before moving forward with a larger MVP build. The goal is **not**
> to build a full system, but to demonstrate how key parts of the backend would be
> structured.
>
> **Test scope**
>
> 1. A brief explanation of the proposed database structure for:
>    - hospitals
>    - users
>    - roles / units
>    - reviews
> 2. A simple example implementation of:
>    - basic schema / models
>    - 1–2 sample API endpoints (e.g. submit review, fetch hospital data)
> 3. High-level explanation of:
>    - how duplicate / fake users would be prevented
>    - how user verification would be structured
> 4. A short note on what would be improved or expanded for production.
>
> **Deliverable**: GitHub repo + short README explaining structure and decisions.
> Keep it simple — focus on clarity, structure, and decision-making. Roughly 3–5 hours.

---

## Data structure

Six tables. Short names — context comes from associations.

| Table                      | Purpose |
|----------------------------|---------|
| `roles`                    | Reference table for clinician roles (RN, NP, MD, PA, CNA). |
| `hospitals`                | Facility being reviewed. |
| `units`                    | Departments inside a hospital (ICU, ER, …). Unique per hospital. |
| `users`                    | Reviewer. `verification_status` (pending/verified/rejected) + `verified_at`. |
| `verification_submissions` | **One row per attempt.** Active Storage `badge` + `selfie`, reviewer action, confidence score, timestamps, notes. |
| `reviews`                  | Structured: user, hospital, role, optional unit, integer `rating` (1–5), optional `body`. |

### Decisions worth flagging

- **Role as a reference table, not a string.** Free-text fragments analytics
  (`RN` vs `Registered Nurse`). A small lookup keeps `GROUP BY` clean and lets us
  evolve role metadata without touching review rows.
- **Reviews are structured.** Required bounded rating, optional capped body,
  hospital/role/unit as foreign keys — rollups like "average ICU-nurse rating at
  Mercy General" are a `GROUP BY`, not a text-mining problem.
- **Unit↔hospital integrity check on `Review`.** Prevents a frontend bug from
  creating rows that say "ICU @ Mercy General" using St. Mary's ICU.
- **Email is unique on `User`** — stable identity to anchor verification and abuse
  signals to.

---

## Verification: user-level status, attempt-level audit

This is the most important design choice.

- **`users.verification_status`** is the *current* answer to "should this person's
  reviews show a verified badge?" — single source of truth, indexable, the only
  column the read path consults. Revoking verification instantly affects every
  past review of theirs.
- **`verification_submissions`** is the *log* of how we got there. Every upload is
  a new row, preserving badge/selfie/notes/reviewer/score. A user who is rejected
  can re-submit; both attempts are kept. This gives us audit trail, per-attempt
  artefacts for re-running automated checks, and clean separation between
  "the policy outcome" and "the evidence."

Reviews are **not** gated by verification — anyone can submit. The `verified` flag
on the read response simply reflects the submitter's current status.

### Preventing duplicate / fake users (high level)

The MVP doesn't implement these, but the schema is shaped for them:

1. **Identity at signup** — email (already unique) + phone OTP.
2. **Doc + selfie match** — the verification submission already captures both.
   Production: Rekognition / Persona / Veriff writes a score into
   `verification_submissions.confidence_score`; high-confidence auto-approve,
   low-confidence queue for human review.
3. **NPI / licence lookup** for clinician roles that require one.
4. **Behavioural / device signals** — rate-limit per IP and device fingerprint,
   age-of-email signals, disposable-domain blocklists.
5. **Manual review queue** backed by the submission table (`reviewer_action`, `notes`).

No single layer is sufficient; the value is in stacking cheap signals.

---

## What's mocked / stubbed (and the production swap)

| Area              | MVP                                                    | Production |
|-------------------|--------------------------------------------------------|------------|
| Auth              | `X-User-Id` header; `X-Admin: 1` gates admin endpoints. | Real session/JWT/OAuth; admin flag on the user record (or a roles table). |
| File storage      | Active Storage on local disk.                          | S3 private bucket + signed URLs, direct-to-S3 upload from the client (presigned POST). |
| Identity match    | Files are simply stored.                               | Face-match service writes a score into `verification_submissions.confidence_score`; threshold-based auto-approve, else human review. |
| Admin UI          | None.                                                  | Internal queue with image preview, approve/reject, notes. |
| Abuse prevention  | Email uniqueness only.                                 | Phone OTP, Rack::Attack rate limits, IP/device fingerprinting, disposable-email blocklists, NPI lookup for licensed roles. |

---

## What I'd improve for production

- **Real auth + RBAC** — replace the header stub; put `admin` on `users` (or a roles table).
- **Direct-to-S3 uploads** — keeps PHI-adjacent bytes off the app server.
- **Async verification pipeline** — Solid Queue job for OCR + face-match,
  writing into `confidence_score`. The admin UI only sees ambiguous cases.
- **Soft-delete + edit history on reviews** — reviews shape reputations; we want
  an audit trail, not destructive deletes.
- **Multi-tenancy** — the schema is already tenant-friendly. A future B2B
  offering needs a tenant/organization layer above hospitals and scoping on every query.
- **Aggregations + caching** — hospital/unit rollups (avg rating, verified-only
  avg, sample size) are the actual product surface; precompute in a materialized
  view or a denormalized table.
- **Postgres `check` constraints** for `rating BETWEEN 1 AND 5` as a defence in depth.
- **Observability** — structured logging on the verification path, metrics on
  approve/reject rates and score distributions, alerts on drift.

---

## API quick start

All endpoints live under `/api/v1/`. Auth is a header stub — set `X-User-Id` to the
id of the acting user. Admin endpoints also require `X-Admin: 1`.

The `bin/rails db:setup` seed creates 5 roles and 1 hospital with 3 units. You'll
need a user — easiest from the console:

```bash
bin/rails runner 'User.create!(email: "nurse@example.com", role: Role.first, hospital: Hospital.first)'
```

### Fetch hospital data

```bash
curl -s http://localhost:3000/api/v1/hospitals/1 \
  -H "X-User-Id: 1"
```

Returns the hospital, its units, total review count, and average rating.

### Create a review

```bash
curl -s -X POST http://localhost:3000/api/v1/reviews \
  -H "Content-Type: application/json" \
  -H "X-User-Id: 1" \
  -d '{
    "review": {
      "hospital_id": 1,
      "role_id": 1,
      "unit_id": 1,
      "rating": 5,
      "body": "Great team in the ICU."
    }
  }'
```

### List reviews (verified flag reflects each submitter's current status)

```bash
curl -s "http://localhost:3000/api/v1/reviews?hospital_id=1&limit=20" \
  -H "X-User-Id: 1"
```

### Submit a verification (badge + selfie)

```bash
curl -s -X POST http://localhost:3000/api/v1/verifications \
  -H "X-User-Id: 1" \
  -F "badge=@./badge.jpg" \
  -F "selfie=@./selfie.jpg" \
  -F "notes=first attempt"
```

### Mark a user verified (admin)

```bash
curl -s -X PATCH http://localhost:3000/api/v1/users/1/verification \
  -H "Content-Type: application/json" \
  -H "X-User-Id: 1" \
  -H "X-Admin: 1" \
  -d '{ "verification_status": "verified", "submission_id": 1 }'
```

`verification_status` ∈ `pending | verified | rejected`. If you include
`submission_id`, that submission row is updated with reviewer + timestamp in the
**same transaction** as the user-status flip.

---

## Stack

- Ruby 3.4.7, Rails 8.1, PostgreSQL
- **interactor-rails** — service objects (one class, one job, transactional)
- **jbuilder** — JSON serialization
- **rswag** — OpenAPI generated from request specs (UI at `/api-docs`)
- **rspec-rails + FactoryBot + FFaker + shoulda-matchers** — tests
- Active Storage on local disk (S3 + signed URLs in production)
- Solid Queue / Cache / Cable (Rails 8 defaults, kept as-is)

## Getting started

```bash
bundle install
bin/rails db:setup            # creates DB, runs the six per-table migrations, seeds roles + a hospital
bundle exec rspec             # 40 specs
bin/rails server              # boots on http://localhost:3000
```

API docs (Swagger UI): `http://localhost:3000/api-docs`.

To regenerate the OpenAPI spec after changing endpoints:

```bash
RAILS_ENV=test bundle exec rake rswag
```
