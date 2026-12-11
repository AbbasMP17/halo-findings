# HALO-F-0002: rtrlib keeps its old RTR session after a Session ID mismatch: FRR does not resynchronise with a restarted cache

**Software**: rtrlib (FRR) · **Kind**: bug · **Status**: reported · **First seen**: 2026-12-09 · **Last seen**: 2026-12-11

## Upstream now

**not fixed in the source** (checked 2026-12-11, in rtrlib/rtrlib rtrlib/rtr/packets.c (master)). What the check looks for: a Corrupt Data error makes rtrlib ask for a new session (a Reset Query).

Issues and pull requests upstream on the subject (to see whether it is reported already):

- [#340](https://github.com/rtrlib/rtrlib/issues/340) (open) After a Session ID mismatch (Corrupt Data), rtrlib keeps the old session and never sends a Reset Que
- [#335](https://github.com/rtrlib/rtrlib/issues/335) (open) Session ID mismatch sends stack bytes in the Error Report
- [#334](https://github.com/rtrlib/rtrlib/issues/334) (open) Cache Response payload is applied after a Session ID mismatch
- [#337](https://github.com/rtrlib/rtrlib/pull/337) (open) rtr: bound EOD error report length
- [#79](https://github.com/rtrlib/rtrlib/pull/79) (closed) packets: save new interval values only after session_id check

## The rule

FRR (its RTR client is rtrlib) after its RTR cache restarts with a new Session ID: RFC 8210 section 5.1 asks the
router to flush what it learned from that cache, and section 6 to fall back to a Reset Query. With 'rpki
retry_interval 5', the rule is that FRR is connected again and holds the cache's ROA within 120 s.

## The last run

Versions: FRR 10.9.0-dev-halo, StayRTR 0.6.4

3 of 3 cache restarts: FRR was not connected again 120 s later although its retry interval is 5 s

## Files

- [`REPORT.md`](REPORT.md)
- [`analysis.md`](analysis.md)
- [`capture-with-fix.txt`](capture-with-fix.txt)
- [`capture-without-fix.txt`](capture-without-fix.txt)
- [`evidence-frr.txt`](evidence-frr.txt)
- [`fix-rtrlib.diff`](fix-rtrlib.diff)
- [`report.json`](report.json)
- [`repro`](repro)

| run | back_within_120_s | after_s |
|---|---|---|
| 1 | False | None |
| 2 | False | None |
| 3 | False | None |

## Reporting

Reported: https://github.com/rtrlib/rtrlib/issues/340
