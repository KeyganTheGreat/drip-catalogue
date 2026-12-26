<p align="center"><img src="assets/logo.png" alt="Blood Vessel" width="280"></p>

# Blood Vessel

**Status:** ✅ CAST — built and verified 2026-12-25
**Stance:** Jailed — **Capabilities:** `std.sys.Stdio` only. The compiler proves this spell cannot read files, read the environment, or touch a network.
**Writing:** Communion (first batch). Vessel speaks to COM-03 (destination policy) as support: every later Communion spell validates its destinations here first. No COM gate is marked passed by this chapter; the battery stands 0/12.

A URL validator. A caller pipes one URL per line; Vessel parses each one into scheme, host, port, path, query, and fragment, and prints one verdict per line. A valid URL earns its parsed parts. An invalid URL earns the named reason it failed — bad scheme, empty host, bad port, credentials in the URL, a bad percent escape, and the rest of the court's list. Vessel validates text. Vessel fetches nothing.

## Protocol

```
$ blood_vessel < urls.txt
OK scheme=https host=example.com port=- path=/a/b query=x=1 fragment=-
INVALID reason=credentials_in_url url=https://user:pass@example.com/
VESSEL ok=1 invalid=1        # exit 0 only when invalid=0
```

Verdict grammar, the full check order, and the failure reasons are specified in [SPELL.md](SPELL.md). A fragment is reported, never an error: a caller decides what a fragment means for its own purpose.

## Caller

`vessel.py` is an independent Python implementation of the same written spec, plus the fixture corpus:

- `python3 vessel.py judge` — the Python validator alone (stdin)
- `python3 vessel.py check` — runs the corpus through both implementations and compares stdout and exit code, byte for byte

## Receipts (2026-12-25)

- `blood check` ok · `blood lint` 0 findings · `blood test` **10/10**
- Binary: `blood_vessel`, 173,824 bytes, native ELF
- Cross-check: **AGREE** — stdout 3,183 bytes, exit 1, over the 50-entry corpus in `vessel.py`, including the hostile cases: userinfo credentials, a unicode host, a 0x7F byte in the path, port 0, port 65536, port 99999, and a bad percent escape. `fixtures/urls.txt` carries the 47 printable corpus lines; the unicode-host, DEL-byte, and empty-line cases live only in `vessel.py`

## The law

Blood is early pre-alpha: no backward compatibility before 1.0, an ownership checker with known gaps, unaudited cryptography/TLS. Everything in this org is **laboratory work** — no keys, no payments, no production. Claims are only what the receipts show.
