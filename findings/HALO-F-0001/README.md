# HALO-F-0001: OpenBGPD sends an RTR Serial Query with no session after its cache restarts

> **Fixed upstream: do not report it.** fixed in the source by c4ee18cc4e (2026-12-07), not in a release yet (newest: 9.3): [Improve the rtr activity timer handling](https://github.com/openbsd/src/commit/c4ee18cc4e80ad4b23971a95593739fb44496948).

**Software**: OpenBGPD · **Kind**: bug · **Status**: fixed upstream before it was reported · **First seen**: 2026-12-06 · **Last seen**: 2026-12-12

## Upstream now

**fixed in the source by c4ee18cc4e (2026-12-07), not in a release yet (newest: 9.3)** (checked 2026-12-12, in openbsd/src usr.sbin/bgpd/rtr_proto.c rev 1.60 (2026/12/10)). What the check looks for: the refresh timer stopped when the session closes (or no Serial Query without a session).

Commits to that file since the finding:

- [c34c0195ca](https://github.com/openbsd/src/commit/c34c0195ca2e1438d6f1dc927baf0df04538325c) 2026-12-10 Another round of cleanups in the rtr_proto code.
- [3782d94c0c](https://github.com/openbsd/src/commit/3782d94c0cc86c8328ae4b5aa6c986ca4c359675) 2026-12-10 Check the session state early before fumbling with the session_id.
- [4482fcc38b](https://github.com/openbsd/src/commit/4482fcc38b08b21411fc128b7435bb61526ce7fd) 2026-12-09 Improve the aspa merge function rtr_aspa_insert
- [6da749fd90](https://github.com/openbsd/src/commit/6da749fd906bf46f45f4fcc91f48c82476d8e7f4) 2026-12-09 Improve error message. The error is triggered is the provider set is
- [c4ee18cc4e](https://github.com/openbsd/src/commit/c4ee18cc4e80ad4b23971a95593739fb44496948) 2026-12-07 Improve the rtr activity timer handling

## The rule

OpenBGPD after its RTR cache restarts: does it ever send a Serial Query with no session (session ID 65535,
-1 on 16 bits)? The rule (RFC 8210 section 6, and bgpd's own CON_OPEN path): with no session, the router sends a
Reset Query. Found by HALO in v83 (OpenBGPD 9.3).

## The last run

Versions: OpenBGPD 9.3, StayRTR 0.6.4

2 of 8 cache restarts: a Serial Query with session 65535 (no session) went out before the Reset Query, the cache refused it, and the router stayed without ROAs one more retry interval

## Files

- [`REPORT.md`](REPORT.md)
- [`capture.txt`](capture.txt)
- [`email-to-bugs-openbsd.txt`](email-to-bugs-openbsd.txt)
- [`evidence-capture.txt`](evidence-capture.txt)
- [`fix-openbgpd-9.3.diff`](fix-openbgpd-9.3.diff)
- [`fix-openbsd-current.diff`](fix-openbsd-current.diff)
- [`report.json`](report.json)
- [`report.md`](report.md)

| run | serial_query_without_session | mismatches | without_roas_s |
|---|---|---|---|
| 1 | 0 | 1 | 31 |
| 2 | 0 | 1 | 31 |
| 3 | 1 | 2 | 60 |
| 4 | 1 | 2 | 60 |
| 5 | 0 | 1 | 30 |
| 6 | 0 | 1 | 31 |
| 7 | 0 | 1 | 30 |
| 8 | 0 | 1 | 31 |

## Reporting

Not to be reported: it is fixed upstream (above). The drafted report stays here as a record.
