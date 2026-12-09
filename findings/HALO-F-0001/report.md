# HALO-F-0001: the analysis

_The analysis behind the report. The text to send is `email-to-bugs-openbsd.txt`; the patches are the two `.diff` files._

**Subject:** bgpd: RTR refresh timer fires on a closed session and queues a Serial Query with session_id -1

**Versions:** OpenBGPD-portable 9.3 on Linux (Ubuntu 26.10); the same code in OpenBSD's `usr.sbin/bgpd/rtr_proto.c`
revision 1.55 (4 August 2026). Cache: StayRTR 0.6.4 (RTR version 1).

**What happens.** After the RTR cache restarts (a new session ID), bgpd's first Serial Query gets Corrupt Data
("Session ID mismatch"), as expected; bgpd resets the session (`rtr_reset_cache`: session_id = -1) and closes it. If
the refresh timer set at the last End of Data runs out while the session is closed, `RTR_EVNT_TIMER_REFRESH` calls
`rtr_send_serial_query()`, which queues a Serial Query with session_id -1 (65535 on the wire) in `rs->w`. On the next
connection that query goes out first, before the Reset Query that `RTR_EVNT_CON_OPEN` sends; the cache refuses it
with Corrupt Data again, and bgpd stays without the cache's ROAs for one more retry interval.

Captured on the router (bgpd 9.3, StayRTR restarted at 20:11:01; refresh 60 s, retry 30 s):

```
20:11:31.121 out Serial Query session 58031 serial 0
20:11:31.121 in  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
20:12:01.137 out Serial Query session 65535 serial 0          <- queued by the refresh timer while closed
20:12:01.137 out Reset Query session 0
20:12:01.137 in  Error Report Corrupt Data: 'Session ID mismatch: client is desynchronized'
20:12:31.167 out Reset Query session 0
20:12:31.168 in  Cache Response session 45817, 10 IPv4 Prefix, End of Data
```

**Cause.** The `RTR_EVNT_RESET_AND_CLOSE` / `RTR_EVNT_CON_CLOSE` case stops the retry handling and (through
`rtr_reset_cache`) the expire timer, but not `Timer_Rtr_Refresh`; and `RTR_EVNT_TIMER_REFRESH` sends a Serial Query
whatever the state and session_id are.

**A fix (tested on 9.3):** stop the refresh timer when the session closes.

```diff
--- openbgpd-9.3/src/bgpd/rtr_proto.c
+++ openbgpd-9.3/src/bgpd/rtr_proto.c
@@ -1167,6 +1167,9 @@
 			rtr_recalc();
 		}
 
+		/* a closed session has nothing to refresh */
+		timer_stop(&rs->timers, Timer_Rtr_Refresh);
+
 		if (rs->fd != -1) {
 			/* flush buffers */
 			msgbuf_clear(rs->w);
```

(Another way: in `RTR_EVNT_TIMER_REFRESH`, send a Reset Query when session_id is -1, and nothing while the session
is closed.)

**Test.** One bgpd and one StayRTR 0.6.4 (`-rtr.refresh 10 -rtr.retry 30`) in containers; StayRTR killed and
started again at a different point of the refresh interval each run:

| bgpd | Runs | Two mismatches | Without the cache's ROAs |
|---|---|---|---|
| 9.3 as released | 11 | 4 (about 60 s) | 30 to 31 s in 7, 59 to 61 s in 4 |
| 9.3 with the fix | 11 | 0 | 30 to 31 s in all 11 |

**Impact.** A router that validates with one cache is without that cache's ROAs for an extra retry interval (30 s
here; 600 s with RFC 8210's default retry, when the cache sends none) after a cache restart, depending only on where
the refresh timer stands.
