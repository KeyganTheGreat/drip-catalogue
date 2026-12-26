<p align="center"><img src="assets/logo.png" alt="Blood Gate" width="280"></p>

# Blood Gate

**Status:** ✅ CAST — built and verified 2026-12-25
**Stance:** Jailed — **Capabilities:** `std.sys.Stdio`, `std.sys.Fs`, `std.sys.Env` (arguments). The spell reads exactly one file: the policy named on its command line.
**Writing:** Communion (first batch). Gate speaks to COM-03 (destination policy). No COM gate is marked passed by this chapter; the battery stands 0/12.

A destination-policy gate. A caller writes a policy file — allowed schemes, host patterns, allowed ports, and the house stance on cleartext HTTP and private addresses — then pipes candidate URLs in. Every URL earns `ALLOW`, or `DENY` with the rule that decided it. The defaults fail closed and mirror `pkg/http`'s own defaults: cleartext HTTP is denied unless the policy allows it, and private addresses are denied unless the policy allows them.

## Protocol

```
$ blood_gate fixtures/policy.txt < fixtures/urls.txt
ALLOW url=https://example.com/a
DENY rule=cleartext_http url=http://example.com/
DENY rule=private_address url=http://127.0.0.1/admin
DENY rule=invalid_url reason=credentials_in_url url=https://user:pw@example.com/
GATE allow=1 deny=3        # exit 0 only when deny=0
```

Gate validates each URL with the Blood Vessel spec (the Blood source carries its own copy of the parser) before any policy rule runs: an invalid URL is denied as `invalid_url` with Vessel's reason attached. The policy format, the rule order, and the private-address ranges are specified in [SPELL.md](SPELL.md).

## Caller

`gate.py` is an independent Python implementation of the same written spec (its URL parser is `vessel.py`, the Vessel spec in Python, shipped in this repo):

- `python3 gate.py judge <policy-file>` — the Python gate alone (URLs on stdin)
- `python3 gate.py check` — runs both fixture policies over the fixture corpus and compares stdout and exit code, byte for byte

## Receipts (2026-12-25)

- `blood check` ok · `blood lint` 0 findings · `blood test` **6/6**
- Binary: `blood_gate`, 195,536 bytes, native ELF
- Cross-check: **AGREE** on both fixture policies — `fixtures/policy.txt` (stdout 1,048 bytes) and `fixtures/policy-open.txt` (stdout 785 bytes), both exit 1 — over `fixtures/urls.txt`, 20 URLs chosen to hit every rule

## The law

Blood is early pre-alpha: no backward compatibility before 1.0, an ownership checker with known gaps, unaudited cryptography/TLS. Everything in this org is **laboratory work** — no keys, no payments, no production. Claims are only what the receipts show.
