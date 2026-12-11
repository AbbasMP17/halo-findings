# Report HALO-F-0002 upstream

**Reported at https://github.com/rtrlib/rtrlib/issues/340, but the posted text is incomplete**: missing Steps to reproduce the issue; Expected results; Actual results; Versions; A fix; Security; the finding's ID (HALO-F-0002), by which HALO follows the report; most of the text (1097 of 4669 characters).

1. Open the issue, then the **...** menu of its first text, **Edit**.
2. Replace all of its text with the text below (copy it from this page), then **Update comment**.
3. Nothing else: the next nightly run checks it again.

## The text

### Description

When the RTR cache restarts with a new Session ID, the router's next Serial Query carries the old Session ID, and the cache answers with an Error Report, Corrupt Data ("Session ID mismatch"), as RFC 8210 section 5.1 asks. rtrlib then goes to `RTR_ERROR_FATAL`, connects again after the retry interval, and sends the same Serial Query with the same old Session ID, which gets the same error, again and again. `request_session_id` is set again only in `rtr_purge_outdated_records()`, once the expire interval has run out (7200 s by default), so until then the router keeps the old records and cannot resynchronise with the cache.

**Impact.** After the RTR cache restarts, every router using rtrlib (FRR, among others) keeps the cache's old ROAs and cannot learn new ones or withdrawals until its expire interval runs out (up to 2 hours by default), while asking the cache again every retry interval and being refused each time.

RFC 8210 section 5.1: the party that finds the Session IDs differ "MUST immediately terminate the session with an Error Report PDU with code 0 ("Corrupt Data"), and the router MUST flush all data learned from that cache". Section 6: without that data the router "MUST fall back to a Reset Query".

Related, not the same: #334 (rtrlib itself finds a wrong Session ID in a Cache Response and goes on applying it) and #335 (the Error Report it sends then). Here the cache finds the mismatch and reports it, and rtrlib never starts a new session.

### Steps to reproduce the issue

**Reproduce it, the short way.** With Docker only (public images): the folder https://github.com/AbbasMP17/halo-findings/tree/main/findings/HALO-F-0002/repro, then `./run.sh v0.8.0`. HALO ran it on 2026-12-11: v0.8.0: BUG; de65985c78: BUG; de65985c78 with the fix: OK; v0.8.0 with the fix: OK.

Or with a router:

1. An RTR cache that restarts with a new Session ID: StayRTR 0.6.4, `stayrtr -cache roas.json -bind 127.0.0.1:8282 -rtr.retry 30` (one ROA in `roas.json` is enough).
2. A router using rtrlib: FRR with `rpki retry_interval 5` and `rpki cache tcp 127.0.0.1 8282 preference 1`.
3. Wait until the router holds the cache's ROA, then stop StayRTR and start it again.
4. Watch the RTR exchange, or StayRTR's log with `-loglevel debug` (it prints each query and why it refuses it).

### Expected results

After the Corrupt Data error, the next connection sends a Reset Query, and the router has the cache's data again within one retry interval.

### Actual results

FRR sent a Serial Query with the old Session ID every 5 s (24 in 120 s), each refused, and never a Reset Query; it kept the old records. In 3 of 3 restarts it was not resynchronised 120 s later. The exchange, captured on the router:

```
12:44:02.934 router -> cache  Serial Query session 45115 serial 0
12:44:02.935 cache -> router  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
12:44:07.937 router -> cache  Serial Query session 45115 serial 0
12:44:07.937 cache -> router  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
12:44:12.940 router -> cache  Serial Query session 45115 serial 0
12:44:12.940 cache -> router  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
```

### Versions

- rtrlib: master at de65985 (9 Sep 2026, "rtr: Fix debug build in FreeBSD 14"); the code in question is the same in `packets.c` today
- Operating system: Linux (Ubuntu 26.10), x86_64; GCC, CMake, `-D RTRLIB_TRANSPORT_SSH=No -D WITH_BGPSEC=No`
- RTR cache: StayRTR 0.6.4; router: FRR 10.9.0-dev (master of 1 Dec 2026) with this rtrlib
- Affects rtrlib v0.8.0 (the newest release) and the current code (de65985c78, 2026-09-09).

### A fix

Ask for a new session on Corrupt Data, both when the cache reports it and where rtrlib itself finds a wrong Session ID in a Cache Response (#334's place). The records are kept until the new set has arrived and then replaced, as for any reset (`is_resetting`), so the router has no gap; flushing them at once instead would follow section 5.1 to the letter, at the price of no ROAs until the new set arrives. Which one you prefer is yours to say; a pull request can follow.

```diff
diff --git a/rtrlib/rtr/packets.c b/rtrlib/rtr/packets.c
index f45a8af..ae6313f 100644
--- a/rtrlib/rtr/packets.c
+++ b/rtrlib/rtr/packets.c
@@ -597,6 +597,13 @@ static int rtr_handle_error_pdu(struct rtr_socket *rtr_socket, const void *buf)
 	switch (pdu->error_code) {
 	case CORRUPT_DATA:
 		RTR_DBG1("Corrupt data received");
+		/*
+		 * The cache found our session invalid (e.g. it restarted with a new
+		 * Session ID, RFC 8210 5.1): a Serial Query on the old session would
+		 * get the same answer again. Start over with a Reset Query.
+		 */
+		rtr_socket->request_session_id = true;
+		rtr_socket->serial_number = 0;
 		rtr_change_socket_state(rtr_socket, RTR_ERROR_FATAL);
 		break;
 	case INTERNAL_ERROR:
@@ -668,6 +675,9 @@ static int rtr_handle_cache_response_pdu(struct rtr_socket *rtr_socket, char *pd
 			const char txt[] =
 				"Wrong session_id in Cache Response PDU"; //TODO: Appendrtr_socket->session_id to string
 			rtr_send_error_pdu_from_host(rtr_socket, NULL, 0, CORRUPT_DATA, txt, sizeof(txt));
+			/* the same as for a received Corrupt Data: the next connection sends a Reset Query */
+			rtr_socket->request_session_id = true;
+			rtr_socket->serial_number = 0;
 			rtr_change_socket_state(rtr_socket, RTR_ERROR_FATAL);
 			return RTR_ERROR;
 		}
```

With it, the same 3 restarts: one refused Serial Query, a Reset Query at the next try, the cache's data again after 11 s, each time. rtrlib's unit tests with it: 13 of 15 pass; `test_packets` and `test_packets_static` do not compile here (GCC on Ubuntu 26.10: "conflicting types for '__wrap_tr_send_all'" in the test file), with or without the patch.

### Security

Assessed as not a vulnerability: it happens only when the cache itself restarts with a new Session ID; a forged Corrupt Data error or a reset TCP connection leaves the Session ID valid, and rtrlib is back at its next try. The project's security policy (https://github.com/rtrlib/rtrlib/blob/HEAD/SECURITY.md) was read first.

Found by HALO's findings pipeline: https://github.com/AbbasMP17/halo-findings/tree/main/findings/HALO-F-0002 (HALO-F-0002)
