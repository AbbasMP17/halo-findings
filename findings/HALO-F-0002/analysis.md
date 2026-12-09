# HALO-F-0002: the analysis (confirmed by a person, 9 Dec 2026)

**What the probe saw.** An FRR router (HALO's build of FRR 10.9.0-dev with rtrlib master de65985, 9 Sep 2026) and StayRTR
0.6.4. StayRTR restarts (a new Session ID). FRR connects again every 5 s, as its `rpki retry_interval 5` asks, and every
time sends a Serial Query with the old Session ID; StayRTR answers Corrupt Data ("Session ID mismatch") each time. FRR
keeps the cache's records meanwhile and never sends a Reset Query (3 of 3 restarts, 120 s each):

```
12:44:02.934 out Serial Query session 45115 serial 0
12:44:02.935 in  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
12:44:07.937 out Serial Query session 45115 serial 0
12:44:07.937 in  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
12:44:12.940 out Serial Query session 45115 serial 0
12:44:12.940 in  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
```

**What RFC 8210 asks** (section 5.1, Session ID): the party that finds the Session IDs differ "MUST immediately terminate
the session with an Error Report PDU with code 0 ("Corrupt Data"), and the router MUST flush all data learned from that
cache". Section 6: a router without that data "MUST fall back to a Reset Query". StayRTR does what the first part asks.

**Where it comes from** (rtrlib master, `rtrlib/rtr/packets.c` and `rtr.c`, read on 9 Dec 2026): an Error Report with
Corrupt Data puts the socket in `RTR_ERROR_FATAL`, which closes and connects again after the retry interval, keeping
`session_id`, the serial and the records. `request_session_id` (a Reset Query) is set again only by
`rtr_purge_outdated_records()`, when the expire interval has run out (600 s with this cache; 7200 s by default). So the
router keeps stale records and cannot resynchronise until then. That it recovers at the expire interval is read from the
code, not measured (RFC 8210 does not allow an expire interval under 600 s).

**The fix (built and tested, 9 Dec 2026): `fix-rtrlib.diff`.** On a received Corrupt Data error, and where rtrlib
itself finds a Cache Response with a wrong Session ID, set `request_session_id` and clear the serial, so the next
connection sends a Reset Query. The records stay until the new set has arrived and then are replaced, as rtrlib does for
any reset (`is_resetting`), so the router has no gap. RFC 8210 section 5.1 says the router "MUST flush" the old data; a
fix that flushes at once is possible too (`rtr_pfx_table_src_remove()` and the others, as in
`rtr_purge_outdated_records()`), at the price of the router holding no ROAs until the new set arrives. Which one rtrlib
wants is for its maintainers.

Tested with HALO's FRR build (FRR 10.9.0-dev, rtrlib master de65985) and StayRTR 0.6.4, FRR's `rpki retry_interval 5`,
the cache restarted 3 times each, the library built from the same commit with the same options as HALO's image:

| rtrlib | Connected and holding the ROA again within 120 s | Serial Queries refused per restart | Reset Query |
|---|---|---|---|
| master de65985 | 0 of 3 | 24 (one every 5 s, for 120 s) | never |
| with the fix | 3 of 3, after 11 s | 1 | at the next try |

`capture-with-fix.txt`: the refused Serial Query, then the Reset Query and the new session. rtrlib's own unit tests with
the fix: 13 of 15 pass; `test_packets` and `test_packets_static` do not compile on this compiler (Ubuntu 26.10's GCC:
"conflicting types for '__wrap_tr_send_all'" in the test file), with or without the fix.

**Where to report**: github.com/rtrlib/rtrlib (see `how-to-report.md`); FRR's tracker only if FRR should be told too
(FRR uses rtrlib as it is).
