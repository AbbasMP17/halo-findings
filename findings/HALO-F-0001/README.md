# HALO-F-0001: OpenBGPD sends an RTR Serial Query with no session after its cache restarts

**Software**: OpenBGPD · **Kind**: bug · **Status**: confirmed, report drafted · **First seen**: 2026-12-06 · **Last seen**: 2026-12-09

## The rule

OpenBGPD after its RTR cache restarts: does it ever send a Serial Query with no session (session ID 65535,
-1 on 16 bits)? The rule (RFC 8210 section 6, and bgpd's own CON_OPEN path): with no session, the router sends a
Reset Query. Found by HALO in v83 (OpenBGPD 9.3).

## The last run

Versions: OpenBGPD 9.3, StayRTR 0.6.4

3 of 8 cache restarts: a Serial Query with session 65535 (no session) went out before the Reset Query, the cache refused it, and the router stayed without ROAs one more retry interval

## Files

- [`capture.txt`](capture.txt)
- [`email-to-bugs-openbsd.txt`](email-to-bugs-openbsd.txt)
- [`evidence-capture.txt`](evidence-capture.txt)
- [`fix-openbgpd-9.3.diff`](fix-openbgpd-9.3.diff)
- [`fix-openbsd-current.diff`](fix-openbsd-current.diff)
- [`how-to-report.md`](how-to-report.md)
- [`report.md`](report.md)

| run | serial_query_without_session | mismatches | without_roas_s |
|---|---|---|---|
| 1 | 1 | 2 | 61 |
| 2 | 1 | 2 | 59 |
| 3 | 0 | 1 | 30 |
| 4 | 0 | 1 | 31 |
| 5 | 0 | 1 | 31 |
| 6 | 0 | 1 | 30 |
| 7 | 1 | 2 | 61 |
| 8 | 0 | 1 | 31 |

## Upstream

Not reported yet. Where: bugs@openbsd.org (the bgpd code), or https://github.com/openbgpd-portable/openbgpd-portable/issues. The steps and the text to send: [`how-to-report.md`](how-to-report.md).
