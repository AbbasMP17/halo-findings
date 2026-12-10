# HALO-F-0002: rtrlib keeps its old RTR session after a Session ID mismatch: FRR does not resynchronise with a restarted cache

**Software**: rtrlib (FRR) · **Kind**: bug · **Status**: confirmed, fix tested · **First seen**: 2026-12-09 · **Last seen**: 2026-12-10

## The rule

FRR (its RTR client is rtrlib) after its RTR cache restarts with a new Session ID: RFC 8210 section 5.1 asks the
router to flush what it learned from that cache, and section 6 to fall back to a Reset Query. With 'rpki
retry_interval 5', the rule is that FRR is connected again and holds the cache's ROA within 120 s.

## The last run

Versions: FRR 10.9.0-dev-halo, StayRTR 0.6.4

3 of 3 cache restarts: FRR was not connected again 120 s later although its retry interval is 5 s

## Files

- [`analysis.md`](analysis.md)
- [`capture-with-fix.txt`](capture-with-fix.txt)
- [`evidence-frr.txt`](evidence-frr.txt)
- [`fix-rtrlib.diff`](fix-rtrlib.diff)
- [`how-to-report.md`](how-to-report.md)
- [`issue-to-rtrlib.md`](issue-to-rtrlib.md)

| run | back_within_120_s | after_s |
|---|---|---|
| 1 | False | None |
| 2 | False | None |
| 3 | False | None |

## Upstream

Not reported yet. Where: https://github.com/rtrlib/rtrlib/issues. The steps and the text to send: [`how-to-report.md`](how-to-report.md).
