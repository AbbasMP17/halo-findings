# HALO-F-0002: the analysis (to be confirmed by a person)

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

**Likely fix (not built or tested yet).** On a received Corrupt Data error: remove this socket's records (as
`rtr_purge_outdated_records()` does) and set `request_session_id`, so the next connection sends a Reset Query.

**Where to report** (after a person has confirmed it): github.com/rtrlib/rtrlib/issues; FRR's issue tracker only if FRR
should be told too (FRR uses rtrlib as it is).
