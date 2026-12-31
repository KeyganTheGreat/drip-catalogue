# bloodstack-reference-app

A small notes application in pure Blood that composes the packages in
`vendor/` into one request flow: render a page, sign in, create a note
behind a CSRF check, queue a welcome-mail job, and export request
traces. It is a reference for wiring the pieces together, not a
deployable service: the handler is transport-free (`Request` /
`Response` values in `app.blood`), so a caller adapts its own HTTP
server, or a test, to those types.

## Run

```sh
blood run    # demo: render, sign in, add a note, drain jobs, print traces
blood test   # 40 tests over the full request flow
```

Demo accounts: `ana@example.com` and `bima@example.com`, both /
`correct horse battery staple` (two owners, so isolation is visible).

## Composition

| Concern | Package | How the app uses it |
|---|---|---|
| Page rendering | `bloodstack_template` | Base layout with inheritance, autoescaped note titles, sign-in / note forms |
| Session + CSRF | `bloodstack_auth` | Signed `__Host-session` cookie + synchronizer CSRF token bound to (session, action[, note id]), minted from OS randomness (`*_random`, fail-closed); server-side revocation denylist |
| Passwords + headers | `blood_security` | Argon2id seeded hashes (distinct salts) + `verify_password`, `security_headers()` on every response, hash-chained `AuditLog` forwarded to a durable sink |
| Locales | `bloodstack_i18n` | `en-US` and `id-ID` catalogs, Accept-Language negotiation, pluralized note count |
| Background jobs | `bloodstack_queue` | Welcome mail via transactional outbox + deterministic idempotency key, drained by `drain_jobs` into `mail_log`; duplicate deliveries acked without re-sending |
| SQL shape | `bloodstack_orm` | Insert/select built with the query builder; rows themselves stay in memory |
| Traces | `bloodstack_otel` | One server span per request, exported as OTLP JSON by `traces_json` |

Routes: `GET /`, `GET /healthz`, `POST /login`, `POST /logout`,
`POST /notes`, `GET /notes/<id>`, `POST /notes/<id>/delete`. Everything else is a 404 with the same
security headers.

Ownership (IDOR): notes are listed and counted only for their owner
(guests see none), the owner is taken from the session subject —
client-supplied `owner`/`id` form fields are ignored — and detail /
delete look up by `(id, owner)`, so another owner's note returns the
same uniform 404 as a missing id (no existence oracle). Note ids in
paths are canonical decimal only (`/notes/01`, `/notes/+1`,
`/notes/%31`, overflow strings, and `GET /notes/<id>/delete` are all
plain 404s). Negative cross-owner tests cover listing, detail,
delete, spoofing, and cross-owner/cross-action CSRF tokens.

CSRF tokens are bound to the action, not just the session: the home
page renders a `login` token for guests or a `notes:create` token
plus a separate `logout` token when signed in, and the note detail
page renders a `notes:delete:<id>` token. A token from one form
cannot drive another action or another note. Switching accounts
therefore means logging out first (the signed-in page renders no
login token), which also revokes the old session.

## Why the packages are vendored

A sibling path dependency (`source: .Path { path: "../some-package" }`)
only resolves when both packages are declared in a `workspace.blood`
at their common ancestor, and a symlinked package directory is
refused outright. For an application that must build from its own
checkout, that leaves vendoring: the modules under `vendor/` are
verbatim copies, declared as workspace members in `workspace.blood`
and depended on by path from `package.blood`. See
`vendor/README.md` for exactly what was copied and what was trimmed.

Friction found while composing, recorded as-is:

- Some modules only compile alongside their siblings. The auth
  session/CSRF code needs helpers that live in the WebAuthn module,
  so that module is vendored too even though the app never calls it.
  The ORM schema module references the connection type and its
  SQLite service, so only the query builder is vendored; that is why
  notes are stored in memory with the built SQL kept visible in
  `App.last_sql` instead of executed.
- The mail package's transport code depends on TLS packages fetched
  from outside this checkout, so the app stops at a queued job plus a
  log line. Swapping `drain_jobs` to build and send a real message is
  the intended next step for a deployment.
- Workspace members may not pin `toolchain` in their own
  `package.blood`; the pin lives in `workspace.blood`, and the
  vendored manifests were adjusted to match.

Login is defended in depth: pre-login CSRF bound to an anonymous
session (rotated to a fresh authenticated session at sign-in, the
anonymous id revoked so it cannot be replayed), a per-account rate
limit (5 attempts in one of 1024 fixed hash buckets that are never
cleared or evicted, so flooding distinct accounts cannot reset a
victim's limiter; accounts colliding in a bucket share an
allowance), oversized credentials (email > 254 or password > 1024
bytes) refused with the same uniform 401 before any Argon2 work, a
dummy Argon2id verify for unknown accounts so response and hash
cost do not enumerate users, and a durable audit sink for
login/logout events. The session cookie is `__Host-session`
(Secure, HttpOnly, SameSite=Lax, Path=/, no Domain), so a sibling
subdomain cannot toss a planted session cookie into this origin,
and a duplicate cookie name is refused rather than first/last-wins.

## Durable state (beside the queue WAL)

Notes and users are in memory, but the security/job state that
must survive a restart is append-only files next to `queue_path`,
each record flushed to stable storage before the operation that
caused it is reported done. All of it fails closed: a malformed
or torn record refuses boot (`std.Malformed`) instead of silently
resetting state.

- `<queue_path>.audit` — audit sink. Each line is
  `seq=<n> prev=<hash> hash=<hash> <AuditLog record>` with an
  app-level HMAC-SHA256 chain keyed by the app secret that
  continues across restarts (the in-memory `AuditLog` ring is
  only a per-process window); keying means a forged chain
  recomputed from genesis does not verify. Boot replays and
  verifies the whole chain. A sink write failure fails the
  audited action and poisons the sink for the process: later
  audited actions keep failing closed until a restart, rather
  than running unaudited. The file is never reset or truncated
  by the app; rotation/archival is the operator's job.
- `<queue_path>.audit-head` — append-only anchor of the audit
  head (`seq=<n> hash=<hash> mac=<hmac>` per audited event). A
  chain alone cannot see tail truncation (a prefix verifies);
  boot refuses when the audit file ends before the anchored
  head, when the anchor is missing/empty while audit lines
  exist, or when the anchored hash differs. An audit file ahead
  of the anchor is the crash window between the two appends and
  is re-anchored after chain verification. Rolling both files
  back to a consistent earlier state is undetectable locally
  and needs an external anchor (see Limits). Pre-anchor audit
  files (unkeyed chain, no `.audit-head`) refuse boot; archive
  them before upgrading.
- `<queue_path>.revoked` — revoked session ids (SHA-256 of the id
  plus the session's own expiry, pruned after expiry, capped at
  1024 unexpired entries). Logout revokes the exact session;
  replaying its cookie is signed-out, across restarts, while the
  account's other sessions stay valid. At the cap, logout fails
  closed (503, cookie not cleared) instead of evicting another
  revocation or pretending the session died.
- `<queue_path>.outbox` — transactional outbox for the welcome
  mail: `P` (pending, durable before dispatch), `D` (dispatched
  to the durable queue), `X` (consumer applied the effect). The
  idempotency key is deterministic per recipient and travels in
  the job payload (`v1|<key>|<email>`); the consumer validates
  kind, schema, key, and recipient, records `X` durably before
  the mail effect and the ack, and acks duplicate deliveries
  without re-sending. A well-formed job with no outbox row is
  foreign (login writes `P` before dispatch) and dead-letters
  instead of being adopted; an `X` record with no preceding `P`
  and a duplicate `D` record refuse boot rather than silently
  suppressing mail. Malformed/unknown jobs are failed and
  dead-lettered, never acked as done. Repeat sign-ins, relay
  retries, queue redelivery, and restarts therefore converge on
  exactly one welcome mail per account. (A real mail provider
  would also receive the key as its idempotency key; SMTP itself
  is still not sent, see Limits.)

Entropy: session and CSRF values are minted only through the
`*_random` constructors (operating-system randomness). An OS
randomness failure propagates as `std.os.Errno` and no page,
session, or token is issued; there is no deterministic fallback
stream. Seeded passwords are Argon2id PHC encodings
(m=19456, t=2, p=1) with distinct salts per account plus a dummy
hash for unknown accounts, and boot refuses a seed that
`password_needs_rehash` flags as weaker.

## GLUE-GAP list (composition gaps, after Luna wave-2 08/S20)

- G1: no HTTP server/router/form parser in the packages; `handle`
  is transport-free and the caller owns sockets, parsing, client IP
  (so the login rate limit keys on account, not IP+account).
- G2: template/ORM/i18n value types differ; note rows are converted
  to template maps by hand.
- G6: queue payload is still a bare `str` in the package; the app
  now defines the schema (`v1|<idempotency-key>|<email>`), the
  outbox, and the idempotent consumer itself. A shared job-schema
  helper in a core package would delete that glue.
- ORM is query-builder only here: SQL is built and shown in
  `App.last_sql`, rows stay in memory (schema/connection modules
  could not be vendored, see above). No persistence claim.
- Mail stops at a queued job + `mail_log` line; no SMTP is sent.
- Sessions are signed tokens plus a server-side revocation
  denylist (above). There is no password-change route, so
  subject-wide revocation ("sign out everywhere") is not wired;
  `revoke_session` is per-session.

## Limits

- In-memory users and notes; what survives a restart is the queue
  WAL plus the audit/revoked/outbox files above. Notes created
  before a restart are gone (ORM is query-builder only here).
- The demo password is public and its Argon2id seed hashes are in
  the source. A deployment seeds its own accounts and rotates
  these away; the hashes being Argon2id does not make a known
  password safe.
- The audit file grows without bound until the operator rotates
  it; boot verifies the full chain, so a huge file makes boot
  proportionally slow. No checkpoint/compaction yet.
- Coordinated rollback of the durable files to a consistent
  earlier state (audit + audit-head together, or deleting
  `.revoked` / `.outbox` rows) is not detectable from inside
  the app; single-file audit truncation is (anchor above), but
  a revoked session or a processed outbox key can be resurrected
  by an attacker who can rewrite those files. Pin the audit
  head (and ideally the other files) in an external system if
  that attacker is in scope.
- No Origin/Referer check: the transport-free `Request` carries
  no Origin header, so login CSRF by an attacker who can already
  plant cookies in the victim's browser is only mitigated by
  the `__Host-` prefix and session rotation, not eliminated.
  A deployment should add an Origin check at its HTTP edge.
- One writer process per queue path: the queue WAL itself is
  multi-writer safe, but the `.audit` / `.audit-head` /
  `.revoked` / `.outbox` appends take no inter-process lock, so
  two app processes
  sharing one queue path can interleave audit sequence numbers
  or duplicate outbox rows (boot then refuses the audit chain).
  Run one process, or put the files behind a real database.
- The outbox processed-key set is bounded by known recipients
  (unknown-recipient jobs dead-letter), but a deployment with
  unbounded job kinds needs key expiry/compaction, which the app
  does not implement.
- Span timestamps are fixed values, and traces are returned as a JSON
  string for the caller to post to a collector; nothing is exported
  over the network.
- No HTTP server is included. Headers, cookies, status codes, and
  redirects are all present on `Response`; binding them to a socket
  is the caller's job.

## Layout

- `app.blood` — the application: `App`, `handle`, `drain_jobs`
- `main.blood` — the demo run
- `tests.blood` — request-flow tests (render, locale switch,
  sign-in, CSRF rejection, queued job, traces)
- `vendor/` — copied package modules, one directory per package

## Measured locally (2026-12-31, this VM, swarm load present; before the durable-state work, not re-measured since)

- `blood build --release`: one stripped ELF binary, 1,043,096
  bytes, dynamically linked only against libc.
- Running it executes the whole flow in-process (SSR id-ID page,
  session login, note create with ORM-built SQL, welcome-mail job
  enqueue + drain, OTLP trace export).
- 11 demo-process runs: median 382 ms, p95 708 ms wall — measured
  while parallel build lanes loaded the VM (load average 4–10 on
  1.5 CPUs; the same flow used ~59 ms user CPU in an earlier run),
  so treat these as contention-inflated, not a performance claim.
  Max child RSS 12.3 MiB.
- No RPS figure: there is no HTTP server (G1), so requests/second
  is not measurable for this app and is not claimed.
