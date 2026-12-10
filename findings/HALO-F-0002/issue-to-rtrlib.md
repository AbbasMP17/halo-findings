After a Session ID mismatch (Corrupt Data), rtrlib keeps the old session and never sends a Reset Query

**What happens.** When the RTR cache restarts with a new Session ID, the router's next Serial Query carries the old
Session ID; the cache answers with an Error Report, Corrupt Data ("Session ID mismatch"), as RFC 8210 section 5.1
asks. rtrlib then goes to `RTR_ERROR_FATAL`, connects again after the retry interval, and sends the same Serial Query
with the same old Session ID, which gets the same error, again and again. `request_session_id` is set again only by
`rtr_purge_outdated_records()`, once the expire interval has run out (7200 s by default), so the router keeps the old
records and cannot resynchronise with the cache until then.

RFC 8210 section 5.1: the party that finds the Session IDs differ "MUST immediately terminate the session with an Error
Report PDU with code 0 ("Corrupt Data"), and the router MUST flush all data learned from that cache". Section 6: without
that data the router "MUST fall back to a Reset Query".

**Related, not the same**: #334 (rtrlib itself finds a wrong Session ID in a Cache Response and goes on applying it) and
#335 (the Error Report it sends then). Here the cache finds the mismatch and reports it; rtrlib then never starts a new
session. The patch below also asks for a new session in #334's place.

**Seen with** FRR 10.9.0-dev (rtrlib master de65985, 9 Sep 2026) and StayRTR 0.6.4, `rpki retry_interval 5`: after the
cache restarted, FRR sent a Serial Query with the old Session ID every 5 s (24 in 120 s), each refused, and never a
Reset Query (3 of 3 restarts):

```
12:44:02.934 router -> cache  Serial Query session 45115 serial 0
12:44:02.935 cache -> router  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
12:44:07.937 router -> cache  Serial Query session 45115 serial 0
12:44:07.937 cache -> router  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
```

**A fix (tested).** Ask for a new session on Corrupt Data, both when the cache reports it and where rtrlib itself finds a
wrong Session ID in a Cache Response. The records are kept until the new set has arrived and then replaced, as for any
reset (`is_resetting`), so the router has no gap; flushing them at once instead would follow section 5.1 to the letter,
at the price of no ROAs until the new set arrives. Which one you prefer is yours to say; a pull request can follow.

```diff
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

With it, the same 3 restarts: one refused Serial Query, a Reset Query at the next try, the cache's data again after 11 s,
each time. rtrlib's unit tests with it: 13 of 15 pass; `test_packets` and `test_packets_static` do not compile here
(GCC on Ubuntu 26.10: "conflicting types for '__wrap_tr_send_all'" in the test file), with or without the patch.

Found by HALO's findings pipeline, a BGP and RPKI lab: https://github.com/AbbasMP17/halo-findings (HALO-F-0002).
