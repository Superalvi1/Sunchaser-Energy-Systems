# Sunchaser OS — Roadmap

**Source of truth for product and engineering priorities.**  
Human-oriented phase detail: [`docs/roadmap/ROADMAP.md`](docs/roadmap/ROADMAP.md) · [`docs/backlog/PRODUCT-BACKLOG.md`](docs/backlog/PRODUCT-BACKLOG.md)

---

## Completed Foundation

### Phase 1A — Security Foundation ✅

- JWT access tokens, Bearer auth, `/api/auth/me`
- Login rate limiting, production `JWT_SECRET` validation
- High-risk route protection

### Phase 1B — Authorization & Ownership ✅

| Phase | Delivered |
|-------|-----------|
| **1B.1** | Centralized auth middleware, `req.actor`, route policy, fail-closed defaults, AI chat auth |
| **1B.2A** | Customer ownership (`OwnershipResolver`), portal isolation |
| **1B.2B** | Technician ownership, `/api/technical/jobs/me` |
| **1B.2C** | Sales ownership, scoped `GET /api/state` |
| **1B.3A** | Finance route lockdown middleware |
| **1B.3B** | Finance ownership resolver, invoice/delivery guards |

**Status:** Phase 1B security and ownership **complete**. All `test:phase-1b*` suites green.

---

### AI Platform ✅

| Version | Capability | Location |
|---------|------------|----------|
| **V1** | Provider-agnostic chat, `/api/ai/chat`, JWT + role gates | `server/ai/chatV1.ts` |
| **V2** | `SafeBusinessContext` — bounded role-scoped summaries | `server/ai/context/` |
| **V3** | `BusinessInsightPromptBuilder` — safe prompt assembly | `server/ai/context/` |
| **V4** | `BusinessIntelligenceEngine` — deterministic insights, health score | `server/ai/intelligence/` |

Agents: CEO, Sales, Finance, Operations, Support, Procurement.

---

### Platform Architecture Modules

| Module | Backend status | Routes | UI |
|--------|----------------|--------|-----|
| **Knowledge** (V5) | ✅ Repository, permissions, collections, 150+ tests | ❌ | Mock only (`VITE_ENABLE_KNOWLEDGE_MOCK_UI`) |
| **Documents** | ✅ Pipeline, OCR/embedding queues (stubs), tests | Partial | — |
| **Workflow** | ✅ Engine, approvals, delays, audit, tests | ❌ | — |
| **Inventory** | ✅ Engine, ledger, serial uniqueness, 316+ tests | ❌ | — |
| **Automation** | ✅ Rules, triggers, queue, history, 342+ tests | ❌ | — |

### CRM / Finance (production)

- Leads, quotes, projects, customers, tickets, deliveries — **live** with ownership
- Invoices, party ledger, finance dashboard — **live** with finance ownership
- Enterprise Admin Overview dashboard — **live** (sanitized activity, no PII leakage)

---

### Shipped since the last update (July to October 2026)

| Area | Delivered | Key PRs |
|------|-----------|---------|
| **Hosting** | Production CRM, website, quote and marketplace cron moved to Railway (private Postgres, object storage, PostgREST compatibility, cutover smoke suite) | Sept 24–25 commits, #88–#92 |
| **Smart Quote** | Public self-service quote builder, staff Smart Quote, BOQ pricing, catalogue (GoodWe, Knox, Dyness), redesigned PDF + picture export, price controls, cover and payment-terms pages | #66–#76, #94–#96, #103, #118 |
| **WhatsApp** | Official Meta Cloud API inbox only (unofficial WhatsApp Web transport removed), Embedded Signup outbound credentials, business-portfolio verification, sales replies with confirmed Smart Quote estimates | #45, #47, #107 |
| **AI** | Selectable sales AI providers with connection diagnostics; Sunchaser AI Learning Studio with CRM SSO | #108, Sept 26–27 commits |
| **CRM / Finance** | Unified client workspace, saved client quotations, lead bulk-select/delete, Vyapar import, standalone Accounts workspace, invoice print-preview fix, session recovery | #48, #61, #102–#106, #110, #116, #119 |
| **Mobile** | Android Play releases up to 1.0.16 (API 36, Play policy pages, native PDF handoff fixes); iOS foundation | #40, #54, #56, #60, #62, #109 |
| **Marketplace** | Guarded daily supplier price sync, catalogue manager overrides, public RPC contract | #31–#39 |

---

## Release Queue (open, not yet in production)

Merging to `main` deploys to production, so these go in this order, each with the owner gate in `docs/ops/DEPLOYMENT_PLAN.md`.

| Order | PR | What | Status |
|-------|----|------|--------|
| 1 | #124 (supersedes #112) | Hotfix: stop returning password-reset and verification links to the caller, without relying on `NODE_ENV` | Draft. **Security, ship first.** |
| 2 | #114, #115 | Backports: invoice id collisions, customer-code clash retry | Draft |
| 3 | #111 | Release candidate: Smart Quote versions, server-side logout, payment guard, atomic invoice save (4 migrations, backend first) | Draft, has conflicts with `main` |
| 4 | #117 | Android 1.0.18 (21) signed bundle + native CRM routing | Draft, needs physical-device test |
| 5 | #113 → #121 → #122 | SaaS multi-company pilot, hosted acceptance, installer staff setup | Draft, stacked on #111 |
| — | #101 | WhatsApp approved-template sending (first WA CRM port) | Needs rebase + one Meta test-number send |
| — | #120 | Muse text-only WhatsApp pilot | Draft, needs separate approval to activate |

---

## Next Visible Product Priorities

| # | Initiative | Description | Depends on |
|---|------------|-------------|------------|
| 1 | **Ship the release queue** | Land #124 (password-reset hotfix), backports, #111 and Android 1.0.18 so production matches tested work | Owner gates, migrations reviewed |
| 2 | **WhatsApp template sending** | Message customers outside the 24-hour window from the inbox | #101 rebased, Meta test send |
| 3 | **Repo hygiene** | Remove committed `database.json`, backups, zip and screenshots from a public repo; rotate any exposed credentials | Owner decision |
| 4 | **SaaS pilot** | Company isolation, ownership, numbering, branding, onboarding | #111 merged, then #113 stack |
| 5 | **Executive dashboard / Knowledge Center** | Carried over from Q3 plan, not started | AI V4, knowledge routes |

---

## Q4 2026 – Q1 2027 Plan

### December 2026

- [ ] Ship #124 password-reset hotfix (supersedes #112)
- [ ] Ship #114/#115 backports
- [ ] Close superseded July–September WhatsApp Web and Railway cutover PRs
- [ ] Update docs that still name Render/Vercel as hosting

### January 2027

- [ ] Resolve #111 conflicts and ship the release candidate (backend first)
- [ ] Android 1.0.18 internal test, then Play release
- [ ] WhatsApp template sending (#101), then staff notifications and consent tracking (WA CRM port order from #100)

### February – March 2027

- [ ] SaaS multi-company pilot with one installer (#113, #121, #122)
- [ ] Permission-controlled WhatsApp broadcasts
- [ ] Executive dashboard on `BusinessIntelligenceEngine`
- [ ] Decide on Muse pilot (#120) activation

---

## 12-Month Roadmap (2026–2027)

| Quarter | Theme | Milestones |
|---------|-------|------------|
| **Q3 2026** ✅ | Railway + Smart Quote | Railway cutover, public/staff Smart Quote, Meta-only WhatsApp inbox |
| **Q4 2026** | Stabilise and ship | Security hotfix, release candidate, Android 1.0.18, template sending |
| **Q1 2027** | SaaS pilot + messaging | Multi-company pilot, WhatsApp notifications/consent/broadcasts |
| **Q2 2027** | Intelligence + field | Executive dashboard, Knowledge Center, mobile field workflows |

---

## Release Milestones

| Milestone | Target | Status |
|-----------|--------|--------|
| **M1 — Secure CRM** | — | Shipped |
| **M2 — AI Assistant** | — | Shipped |
| **M3 — AI Intelligence** | — | Shipped |
| **M4 — Architecture engines** | — | Shipped |
| **M5 — AI Quote Builder** | Q3 2026 | Shipped as Smart Quote (public + staff) |
| **M6 — Executive OS** | Q2 2027 | Not started (moved from Q3 2026) |
| **M7 — Knowledge Center** | Q2 2027 | Not started (moved from Q4 2026) |
| **M8 — Mobile Field** | Q2 2027 | Android app live on Play; field workflows not started |
| **M9 — SaaS Platform** | Q1 2027 pilot | In draft PRs (#113, #121, #122) |
| **M10 — Railway hosting** | Q3 2026 | Shipped |

---

## Explicitly Not Started (do not assume shipped)

- FIFO inventory costing (architecture only)
- Supplier payments / accounting integration
- WhatsApp template sending, broadcasts and automations (inbox and replies are live; these are not)
- Knowledge embeddings / vector search
- Multi-tenant production auth (pilot only, in draft PRs)

---

## How Agents Should Use This Document

1. Check **Completed Foundation** before proposing work already done.
2. Align new features with **Next Visible Product Priorities** unless the user overrides.
3. Architecture-only backend work follows **extension points** in [`ARCHITECTURE.md`](ARCHITECTURE.md) — routes and UI come later.
4. Update this file when a milestone ships — not when code is merely drafted.

---

*Last updated: 2026-12-05 (draft)*
