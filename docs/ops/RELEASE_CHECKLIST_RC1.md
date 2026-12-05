# Release checklist: RC1 (PR #111 + #114 + #115, rebased on main)

Branch `claude/project-thread-252xnb` = #111 + `main` up to #119 + #114 (collision-free ids) + #115 (customer-code retry).
Merging this branch to `main` **deploys to production on Railway**. Nothing below is done until the owner ticks it.
The full procedure and gates stay in `DEPLOYMENT_PLAN.md`; this is the short tick-list for the release window.

## A. Verified on this branch (2026-12-05, scratch environment, synthetic data)

| Check | Result |
|---|---|
| Typecheck (`tsc --noEmit`) | 0 errors |
| Web + server bundle (`vite build`, esbuild) | builds |
| `npm run test:ci` required suites | 18/18 pass (now includes `test:invoice-ids`, `test:customer-code`) |
| Tracked suites | 2 not passing, both known before this release: `marketplace-live-suppliers-phase1`, `startup-smoke` (needs DB credentials) |
| M1 `test:smart-quote-migration` (PostgreSQL 16) | 9/9 |
| M3 + M4 `test:invoice-atomic-pg` (PostgreSQL 16) | 7/7 |
| M2 session revocation, by hand (PostgreSQL 16) | preflight, apply twice, rollback, re-apply all clean; with a held lock it now gives up after 5 s and changes nothing |
| Marketplace Docker suites, PostgreSQL 17 | **not run here** (Docker Hub rate limit); see CI on the PR |

Change made during review: `session-revocation-schema.sql` (M2) had no `lock_timeout`, so `ALTER TABLE users` could queue
behind a long transaction and block every sign-in. It now sets `lock_timeout 5s` / `statement_timeout 60s`, like M1, M3, M4.

## B. Migrations

| # | File | What it changes | Locks | Rollback |
|---|---|---|---|---|
| M1 | `smart-quote-versions-schema.sql` | new table `smart_quote_versions` + immutability trigger, RLS | 5 s guard | `smart-quote-versions-rollback.sql` (keeps a backup copy; `-restore.sql` brings history back) |
| M2 | `session-revocation-schema.sql` | new column `users.session_epoch` (default 0), new table `revoked_sessions`, RLS | 5 s guard (added) | `session-revocation-rollback.sql` (drops the column and table: revocations are lost, nobody is signed out) |
| M3 | `invoice-payments-integrity.sql` | triggers on `invoices` / `invoice_payments` (payment guard, header sync) | 5 s guard | `invoice-payments-integrity-rollback.sql` |
| M4 | `invoice-save-atomic.sql` (needs M3) | function `invoice_save_atomic` | 5 s guard | `invoice-save-atomic-rollback.sql` |

All are additive and idempotent; no existing row is rewritten on apply. The app falls back to the old behaviour while a
migration is absent, so the backend goes first.

## C. Before the window (owner)

- [ ] Reset-link fix deployed first: draft PR #124 (supersedes #112; #111 only carries the older #112 commit, which depends on NODE_ENV). Merge #124 before this, then update this branch.
- [ ] Restore rehearsal from the real daily backup on scratch PostgreSQL 17 passed (`MAC_RESTORE_REHEARSAL.md`), 0 failures.
- [ ] A fresh production backup taken and downloadable, timestamp written here: ________
- [ ] Current PostgREST image recorded, then pinned (`POSTGREST_PIN.md`), not in the same window as a migration.
- [ ] Railway: confirm which service is production; replicas stay at 1 until M3 is live.
- [ ] Read-only preflights run on production (`*-preflight.sql`), output saved.
- [ ] CI green on this PR head (typecheck, build, test suites, Docker suites on PG 16 and 17).
- [ ] Quiet time chosen (no staff invoicing / payments in progress).

## D. Release window

1. [ ] Merge the PR (backend only, **no migration**). Wait for the Railway deploy, check `/health`.
2. [ ] Smoke: staff login, open a lead, create a Smart Quote, create an invoice, record a payment, print an invoice.
3. [ ] M1 -> verify (`smart-quote-versions-verify.sql`) -> smoke -> wait 5 min.
4. [ ] M2 -> `/health` shows `sessionRevocationActive=true` -> log out / log in -> wait 5 min.
5. [ ] M3 -> record a payment, try an overpayment (must be refused) -> wait 5 min.
6. [ ] M4 -> edit an invoice's lines, reload, totals match -> wait 5 min.
7. [ ] Watch Railway logs for 500s on invoices, customers, leads, payments for 30 minutes.

## E. Stop and roll back if

- any migration times out twice, or a verify step fails;
- payments or invoice saves return 500;
- staff cannot sign in.

Order: M4 -> M3 -> M2 -> M1 (each with its `-rollback.sql`), **then** redeploy the previous backend from Railway.
Never redeploy the old backend while M3 is still applied (old code + M3 returns 500 on payments).

## F. After

- [ ] Close #111, #114, #115 as included in this release.
- [ ] Note the deploy time and the migrations applied in `EVIDENCE_LEDGER.md`.
