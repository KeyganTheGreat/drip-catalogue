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
blood test   # 87 tests over the full request flow
```

Demo accounts: `ana@example.com` and `bima@example.com`, both /
`correct horse battery staple` (two owners, so isolation is visible).

## Composition

| Concern | Package | How the app uses it |
|---|---|---|
| Page rendering | `bloodstack_template` | Base layout with inheritance, autoescaped note titles, sign-in / note forms |
| Session + CSRF | `bloodstack_auth` | Signed `__Host-session` cookie + synchronizer CSRF token bound to (session, action[, note id], epoch) with per-form rotation on use, minted from OS randomness (`*_random`, fail-closed); server-side revocation denylist + per-subject epoch (sign out everywhere); Origin/Fetch-Metadata check on state-changing requests |
| Passwords + headers | `blood_security` | Argon2id seeded hashes (distinct salts) + `verify_password`, `security_headers_for("https")` plus an explicit `Content-Type` on every response, hash-chained `AuditLog` forwarded to a durable sink |
| Locales | `bloodstack_i18n` | `en-US` and `id-ID` catalogs, Accept-Language negotiation, pluralized note count |
| Background jobs | `bloodstack_queue` | Welcome mail via transactional outbox + deterministic idempotency key, drained by `drain_jobs` into `mail_log`; duplicate deliveries acked without re-sending |
| SQL shape | `bloodstack_orm` | Insert/select built with the query builder; rows themselves stay in memory |
| Traces | `bloodstack_otel` | One server span per request, exported as OTLP JSON by `traces_json` |

Routes: `GET /` (optionally `?cursor=<signed cursor>`),
`GET /healthz`, `POST /login`, `POST /logout`,
`POST /logout-all` (sign out everywhere),
`POST /notes`, `GET /notes/<id>`, `POST /notes/<id>/delete`. Everything else is a 404 with the same
security headers. The home list is one bounded page (50) of the
owner's notes; the next-page cursor is HMAC-signed over
(owner, last note id), so a tampered, borrowed, or guest cursor is
a plain 400 and deletions between pages do not skip notes. Note
titles are capped at 500 bytes (trimmed; no ASCII/C1 controls,
bidi overrides/isolates or directional marks, line/paragraph
separators, or invisible-only Unicode whitespace -- ZWNJ/ZWJ stay
legal for Persian text and emoji) and each owner at 1000 notes.
An exhausted, non-positive, or colliding next note id fails
closed with 503 before any audit write or CSRF consumption. There is no upload route and no
request Content-Type in the transport-free `Request` (the caller
owns parsing; extra form fields such as `role`, `owner`, `id`, or
`file` are ignored everywhere), while every `Response` carries an
explicit `Content-Type` (`text/html` only for rendered pages).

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
plus separate `logout` and `logout-all` tokens when signed in,
and the note detail
page renders a `notes:delete:<id>` token. A token from one form
cannot drive another action or another note. Switching accounts
therefore means logging out first (the signed-in page renders no
login token), which also revokes the old session.

Tokens also rotate per form: each render mints a fresh token under
the current (session, action) epoch, and a successful use advances
the epoch, so the submitted token and every earlier copy of that
form (second tab, leaked page, replayed POST) stop verifying. A
failed check does not rotate, and a 422 on note creation does not
burn the token; a failed or rate-limited login does consume its
form token, so the retry needs a fresh render. Epoch state is
per-process (a token minted before a restart no longer verifies),
and minting fails closed at the cap instead of evicting an epoch
and resurrecting its tokens. The cap is partitioned: pre-login
epochs (minted for unauthenticated anonymous sessions, so an
attacker can create them at will by omitting the cookie) live in
their own 1024-entry pool with a 900s token life and can never
starve the 4096-entry authenticated pool, nor the reverse.
Exhausting the login pool still denies new anonymous login forms
until entries expire (existing entries keep minting); a per-IP
edge limit is the deployment complement.

State-changing requests also pass an Origin / Fetch-Metadata
check before routing (and before any CSRF token is consumed, so a
refused cross-origin attempt does not burn the victim form's
token): the adapter copies `Origin`, `Host`, and `Sec-Fetch-Site`
into `Request.origin` / `host` / `sec_fetch_site`. A present
`Sec-Fetch-Site` must be the exact canonical token `same-origin`
(cross-site, same-site sibling subdomain, `none`, and malformed
values deny -- padded, uppercased, or comma-joined spellings are
not normalized into an Allow); a present
Origin/Host pair must be exactly `https://<host>` in canonical
serialized form (no path, userinfo, uppercase, trailing slash,
trailing dot, hyphen-edge label, broken IPv6 literal, or `null`;
a `:443` on either side is normalized). Host is never reflected
into a page or redirect (all `Location`s are relative), and there
is no password-reset/recovery route at all, so host-header reset
poisoning has no surface here. Partial metadata
(only one of Origin/Host) fails closed, and so does no metadata
at all: a browser POST always carries `Origin`, so total absence
means the adapter dropped the headers, and passing would silently
remove this layer exactly when it was misconfigured. An adapter
that copies only `Sec-Fetch-Site: same-origin` still passes (that
header is browser-set and forbidden to scripts); one that copies
nothing gets 403 on every state-changing request until it copies
the headers verbatim -- never synthesize them from client input.
Safe methods need no metadata.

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
limit (5 attempts, refill 1/10s; a known account has its own exact
limiter, bounded by the user table and never evicted, while
unknown accounts share one of 1024 HMAC-keyed buckets -- with the
old public hash bucket an attacker could grind offline for an
unknown email colliding with the victim and lock her out without
naming her, and flooding distinct accounts cannot reset an exact
limiter either; the shared buckets are still pollutable state a
known account does not have, so a limited login answers with the
same uniform 401, body, and dummy Argon2 cost as a wrong password
-- never a distinct 429, which after a bucket flood would
enumerate a candidate account on its first attempt. The trade:
the limiter bounds guessing, not hash CPU, since a limited
attempt still pays Argon2; rotating distinct unknown accounts
already forced that cost, and a per-IP edge limit is the CPU
complement), oversized credentials (email > 254 or password > 1024
bytes; raw email > 4096 refused before any hashing of it)
refused with the same uniform 401 before the limiter and
before any Argon2 work, so oversized attempts naming the
victim cannot spend her allowance, a
dummy Argon2id verify for unknown accounts so response and hash
cost do not enumerate users, email normalized (trim + lowercase)
before bucket, lookup, and audit so spelling variants cannot mint
a fresh limiter, login refused from an already-authenticated
session, and a durable audit sink for login/logout and
note create/delete events (audited before the mutation, fail
closed). Internal 500s are a fixed body, `App.last_sql` /
`notes_select_sql` expose SQL shape without parameter values, and
trace spans use route templates (`GET /notes/:id`), never raw
method/path. The session cookie is `__Host-session`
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
  back to a consistent earlier state is undetectable from the
  local files alone; the external pin below catches it.
  Pre-anchor audit
  files (unkeyed chain, no `.audit-head`) refuse boot; archive
  them before upgrading.
- External audit anchor (design + enforcement): the operator
  exports `audit_anchor(app)` -- one signed
  `seq=<n> hash=<hash> mac=<hmac>` line, verifiable with
  `audit_anchor_valid(secret, line)` -- into an append-only
  system a local-file attacker cannot rewrite (another host, a
  transparency log), after audited events or on a schedule, and
  boots with `App.new_with_external_anchor(secret, queue_path,
  now, seq, hash)` carrying the newest pinned line's seq/hash.
  Boot replay must reach that seq with that exact hash, so a
  coordinated rollback of `.audit` + `.audit-head` refuses boot;
  a local chain ahead of the pin is normal (events since the
  last export) as long as the pinned seq still hashes the same.
  The external store only preserves the line and never sees the
  secret. Without a pin, coordinated rollback remains
  undetectable (see Limits).
- External state anchor: `state_anchor(app)` exports one signed
  `v3 seq=<n> hash=<hash> revoked=<count>:<hash>
  outbox=<count>:<hash> wal=<count>:<hash> mac=<hmac>` line
  (verifiable with `state_anchor_valid(secret, line)`; v2 lines
  without the WAL prefix no longer verify) pinning, beside the
  audit head, keyed hash-chain prefixes over the raw
  `.revoked`, `.outbox`, and queue-WAL lines. It reads the WAL
  at export (hence `needs { std.sys.Fs }`) and refuses a torn
  final WAL record rather than pinning a prefix the queue is
  about to truncate -- open the queue once (e.g. `drain_jobs`)
  and re-export. Booting with
  `App.new_with_external_state_anchor_v3(...)` refuses when any
  pinned file is shorter than its count (rows deleted / rolled
  back -- a revoked session, a subject-epoch bump, a processed
  outbox key, or a dispatched job resurrecting/vanishing) or
  hashes differently at that count (a valid-format row
  substituted); rows appended since the export are normal ahead
  state, exactly like the audit pin, and a torn WAL tail after
  the pinned prefix boots (the queue truncates it on open).
  The older `App.new_with_external_state_anchor(...)` entry
  point still boots with no WAL pin. Queue compaction rewrites
  the whole WAL, so a pin exported before compacting refuses
  boot afterwards: re-export after compacting (the app itself
  never compacts).
- `<queue_path>.revoked` — revoked session ids (SHA-256 of the id
  plus the session's own expiry and a subject-partition hash,
  pruned after expiry). Capacity is partitioned (256 unexpired
  per subject, 1024 for legacy unknown-subject rows, 8192
  global ceiling) so filling one partition cannot deny logout
  to everyone. Logout revokes the exact session; replaying its
  cookie is signed-out, across restarts, while the account's
  other sessions stay valid. At a subject's cap, that subject's
  logout fails closed (503, cookie not cleared) instead of
  evicting another revocation or pretending the session died.
  Unauthenticated login audit events are coalesced (one durable
  record per 60s per account/bucket, repeats counted; unknown
  subjects recorded as a short hash) so failed logins cannot
  amplify audit-disk writes per attempt. The same file
  carries subject-epoch bumps (`S <subject-hash> <epoch>`,
  written by `POST /logout-all` and by the operator-callable
  `revoke_subject_sessions(app, subject)` -- the wiring a
  password-change/compromise flow uses): authenticated
  sessions carry their subject's epoch at mint time in their
  signed data, so one bump signs the subject out everywhere
  (current session included; other subjects untouched), across
  restarts, with no live-session inventory. Epoch rows never
  expire, do not count toward the session cap, must name a
  seeded subject, and must advance by exactly one -- a planted,
  repeated, or gap row refuses boot. Pre-epoch sessions (old
  data shape) are signed-out, not grandfathered.
- `<queue_path>.outbox` — transactional outbox for the welcome
  mail: `P` (pending, durable before dispatch), `D` (dispatched
  to the durable queue), `X` (consumer applied the effect). The
  idempotency key is deterministic per recipient and travels in
  the job payload (`v1|<key>|<email>`); the consumer validates
  kind, schema, key, and recipient, records `X` durably before
  the mail effect and the ack, and acks duplicate deliveries
  without re-sending. A well-formed job with no outbox row is
  foreign (login writes `P` before dispatch) and dead-letters
  instead of being adopted; an `X` record with no preceding `P`,
  a duplicate `D` record, and a `P` row naming a recipient who
  is not a seeded account refuse boot rather than silently
  suppressing mail or growing the outbox past the user count
  (removing a user means archiving their outbox row first). Malformed/unknown jobs are failed and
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
  denylist and per-subject epoch (above). There is still no
  password-change route; `revoke_subject_sessions` is the
  subject-wide wiring such a route (or an operator) calls, and
  `POST /logout-all` is its self-service form.

## Limits

- In-memory users and notes; what survives a restart is the queue
  WAL plus the audit/revoked/outbox files above. Notes created
  before a restart are gone (ORM is query-builder only here).
- Login limiter buckets are in-memory only: a restart refills
  every account's five-attempt allowance (and the CSRF epoch
  pools reset with it), so restart frequency bounds guessing
  only together with the per-IP edge limit in G1. Persisting
  limiter state needs a durable, anchored store like the
  revoked/outbox files, which the app does not implement yet.
- The demo password is public and its Argon2id seed hashes are in
  the source. A deployment seeds its own accounts and rotates
  these away; the hashes being Argon2id does not make a known
  password safe.
- The audit file grows without bound until the operator rotates
  it; boot verifies the full chain, so a huge file makes boot
  proportionally slow. No checkpoint/compaction yet.
- Coordinated rollback of the durable files to a consistent
  earlier state is not detectable from the local files alone:
  single-file audit truncation is (anchor above), and rollback of
  `.audit` + `.audit-head`, `.revoked`, or `.outbox` is caught
  only when the operator pins `state_anchor(app)` externally and
  boots with `App.new_with_external_state_anchor_v3` (above);
  the audit-only pin does not cover `.revoked` / `.outbox` /
  WAL, and the older state-anchor entry point pins no WAL
  prefix, so rolling the WAL back under either of those can
  still lose a dispatched job whose outbox row already says
  `D` (the relay only re-dispatches undispatched rows).
- Origin check is only as good as the adapter: `Request`
  carries `origin` / `host` / `sec_fetch_site` and the adapter
  must copy them verbatim from the real headers (never
  synthesize them from client input). Supplying none no longer
  degrades to CSRF-token-only: state-changing requests fail
  closed with 403 until the adapter copies at least
  `Sec-Fetch-Site`, so a header-dropping adapter is an
  availability bug, not a silent security downgrade.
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
- Clock discipline: the caller advances `app.now` from its wall
  clock. Within a process the effective time is monotonic -- a
  rewound reading is clamped to the highest plausible value seen,
  so it cannot revive an expired session/CSRF token, refill a
  login limiter, or move audit timestamps backwards, and a
  transient implausible future reading fails that request closed
  without bricking the process. Across a restart the floor is
  the boot time, so a clock rolled back before a restart can
  still revive a session until its expiry; that needs a trusted
  time source or a durable clock file.
- No HTTP server is included. Headers, cookies, status codes, and
  redirects are all present on `Response`; binding them to a socket
  is the caller's job.

## Breaking changes (r3 differential)

- `Request` gained `origin`, `host`, and `sec_fetch_site` fields:
  direct struct literals must add them (`request(...)` defaults
  them empty). A state-changing request carrying foreign or
  malformed Origin/Fetch-Metadata now gets 403 before routing.
- CSRF tokens are single-use per form (epoch rotation): replaying
  a used token, submitting a stale second tab, or resubmitting a
  failed-login form now gets 403 instead of acting (a replayed
  delete was 404); re-render the form. Tokens minted before a
  restart no longer verify.
- Login limiter keys changed: known accounts are exact
  (`acct:<email>`), unknown accounts use HMAC-keyed buckets.
  Anything inspecting `App.login_limiters` keys must adapt.
- Home list is paginated (50/page, signed `?cursor=`; a tampered
  or borrowed cursor is 400), note titles are capped at 500 bytes
  with no control characters, each owner is capped at 1000 notes,
  login email is normalized (trim + lowercase) and refused from
  an already-authenticated session, note create/delete are
  audited before the mutation, internal 500s are a fixed body,
  and `App.last_sql` / `notes_select_sql` no longer inline
  parameter values.
- Additive, not breaking: `App.new_with_external_anchor`,
  `audit_anchor`, `audit_anchor_valid`.

## Breaking changes (r4 differential)

- `App` gained fields (`csrf_login_epochs`, the revoked/outbox
  chain counters, and the external state-pin fields): direct
  struct literals must add them. `App.csrf_epochs` now holds
  authenticated-action epochs only; pre-login epochs moved to
  `App.csrf_login_epochs` (1024 cap, 900s token life instead of
  3600s, so a login form left open over 15 minutes must be
  re-rendered).
- Non-canonical `Sec-Fetch-Site` spellings (padded, uppercased,
  comma-joined) and non-canonical hosts (trailing dot,
  hyphen-edge label, broken IPv6 literal) now get 403 on
  state-changing requests instead of being normalized.
- Additive, not breaking: `App.new_with_external_state_anchor`,
  `state_anchor`, `state_anchor_valid`, `MAX_LOGIN_CSRF_EPOCHS`.

## Breaking changes (r5 differential)

- `App` gained a private monotonic-clock high-water field: direct
  struct literals no longer compile (use `App.new` /
  `App.new_with_external_anchor`). A rewound `app.now` is clamped
  instead of reviving expired sessions/tokens (see Limits).
- Note titles containing bidi/C1/invisible-only Unicode (above)
  now get 422; an exhausted or colliding note-id space gets 503
  before audit/CSRF consumption; `POST /notes/delete` is a plain
  404 (it used to trap the process on an inverted slice).
- An outbox `P` row for a non-seeded recipient refuses boot.

## Breaking changes (subject-epoch + WAL pin differential)

- Authenticated sessions minted before this change carry no
  epoch in their signed data and are signed-out; users sign in
  again. `App` gained fields (`subject_epochs`,
  `external_wal_count`, `external_wal_hash`): direct struct
  literals must add them.
- `state_anchor(app)` now needs Fs and can fail (torn WAL at
  export), and exports a v3 line; `state_anchor_valid` rejects
  v2 lines. Boot with
  `App.new_with_external_state_anchor_v3(...)` to enforce the
  WAL prefix; the v2-shaped constructor remains, pinning no
  WAL. A WAL pin exported before a queue compaction refuses
  boot after it -- re-export.
- Additive: `POST /logout-all`, `revoke_subject_sessions`,
  `subject_epoch`.

## Breaking changes (r6 differential)

- A state-changing request whose adapter supplied no Origin,
  Host, or Sec-Fetch-Site metadata now gets 403 before routing
  (it used to pass on the CSRF token alone). Adapters must copy
  the headers verbatim; `request(...)` still defaults them empty,
  so demo/test POSTs must fill them in.
- A rate-limited login now returns the uniform
  `401 invalid credentials` (with the dummy Argon2 cost) instead
  of `429 too many attempts`, so bucket flooding cannot
  enumerate accounts. Clients must not key UX or retry logic
  off a 429 from `/login`; the `login_rate_limited` audit kind
  is unchanged server-side.

## Breaking changes (r8 differential)

- Host is checked verbatim, never lowercased into canonical
  form: an uppercase `Host` (or uppercase IPv6 hex) now gets
  403 on state-changing requests, matching the Origin side.
  A host name ending in a number must be the canonical dotted
  quad (`999.1.1.1`, `1.2.3`, `2130706433`, `0x7f.0.0.1`,
  `example.123` are refused; `192.0.2.1` and `123.example.com`
  still pass).
- Oversized login credentials are refused before the rate
  limiter (raw email over 4096 bytes before any hashing of
  it), so they no longer spend the named account's allowance.
  The refusal is unchanged: uniform 401, coalesced audit.
- Vendored `bloodstack-auth` manifest realigned to 0.5.0
  (modules were already byte-identical to the sibling).

## Breaking changes (r9 differential)

- Boot refuses a wall-clock reading past 2100-01-01
  (`MAX_PLAUSIBLE_NOW`, the bound sessions/CSRF already used):
  it used to seed the monotonic high-water, bricking the
  process and pruning every revocation as expired at load.
- `revoke_session*` refuses an expiry past the same bound
  (returns false, writes nothing) and a `.revoked` row with
  one refuses boot: such an entry would never prune and
  would hold a revocation-partition slot forever.
- An `.outbox` `P -> X` progression with no `D` refuses boot:
  `drain_jobs` relays (writing `D`) before processing, so
  `X` without dispatch is a planted row claiming the mail
  already happened. Genuine `P -> D -> X` is unchanged.
- A bare `0x` final host label (`example.0x`, `0x`) now gets
  403 on state-changing requests: a URL parser reads it as
  the IPv4 number 0, so it is not a host a browser serializes
  into `Origin`. Conversely the 253-byte cap now applies to
  the DNS name rather than `host[:port]`, so a maximal-length
  name with an explicit `:443` on either side passes instead
  of being refused at 257 bytes; a 254-byte name still fails.
- Vendored `bloodstack-i18n` / `bloodstack-orm` manifests
  realigned to 0.3.0 (modules were already byte-identical to
  the siblings). Limiter and the remaining vendored modules
  were probed this round with no new bypass found;
  `bloodstack-template` / `bloodstack-queue` siblings had
  newer in-flight edits at probe time and were deliberately
  not re-copied mid-flight -- re-vendor once those land.

## Breaking changes (r10 re-vendor)

- Vendored `bloodstack-template` / `bloodstack-queue` re-copied
  verbatim from the landed siblings (both still 0.4.0; the r9
  in-flight edits are in). Template: whole-url filters
  (`|url`, `|cssurl`) can no longer assemble `javascript:` /
  `data:` / `//host` from a literal prefix/suffix or a second
  output -- strict rendering rejects the assembly, the default
  engine neutralizes the fragment; tier-A context lint is not
  masked by an earlier tier-B finding, and include/block/call/
  filter producers are writer-floored outside text positions.
  Queue: a checksum/UTF-8-damaged WAL suffix with no
  record-shaped successor is a torn tail (quarantined,
  truncated, opened on the valid prefix) instead of repeated
  corruption, with id/token counters stepped past anything the
  suffix could have issued via chained `B` records -- a dropped
  lease's fencing token is never reissued. Breaking: WALs
  containing `B` records are not readable by older readers
  (they fail closed). Middle damage stays corrupt, WAL
  untouched.
- `vendor.lock.json` now pins every vendored file by SHA-256
  (modules/LICENSE verbatim from the sibling packages, narrowed
  `package.blood` manifests pinned as-is); regenerate it on
  every re-vendor and verify before trusting a copy.

## Breaking changes (r11 re-vendor)

- Vendored `blood-security`, `bloodstack-i18n`,
  `bloodstack-queue`, and `bloodstack-template` re-copied
  verbatim from the landed siblings (versions unchanged);
  `vendor.lock.json` regenerated. Upstream changes now in the
  copies include: security `hash_password*` returning
  `Result<str, str>` and the 1 MiB `blake2b` data cap (the app
  calls neither; `verify_password` / `password_needs_rehash`
  are unchanged), i18n plural/ordinal entry points falling
  back to `other` for locales outside the supported table
  (checked variants return an explicit error), template
  URL-assembly guards reading literal neighbours through
  character references / tab stripping / CSS escapes, and
  queue WAL snapshot/idempotency replay refusing duplicate
  keys and shared fencing tokens. No app code change was
  needed.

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
