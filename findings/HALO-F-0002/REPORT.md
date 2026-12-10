# Report HALO-F-0002 upstream

1. **Check** it is still to be reported: `./halo findings report HALO-F-0002` (it checks upstream again and prints this link).
2. **Open** [this link](https://github.com/rtrlib/rtrlib/issues/new?title=After+a+Session+ID+mismatch+%28Corrupt+Data%29%2C+rtrlib+keeps+the+old+session+and+never+sends+a+Reset+Query&body=%23%23%23+Description%0A%0AWhen+the+RTR+cache+restarts+with+a+new+Session+ID%2C+the+router%27s+next+Serial+Query+carries+the+old+Session+ID%2C+and+the+cache+answers+with+an+Error+Report%2C+Corrupt+Data+%28%22Session+ID+mismatch%22%29%2C+as+RFC+8210+section+5.1+asks.+rtrlib+then+goes+to+%60RTR_ERROR_FATAL%60%2C+connects+again+after+the+retry+interval%2C+and+sends+the+same+Serial+Query+with+the+same+old+Session+ID%2C+which+gets+the+same+error%2C+again+and+again.+%60request_session_id%60+is+set+again+only+in+%60rtr_purge_outdated_records%28%29%60%2C+once+the+expire+interval+has+run+out+%287200+s+by+default%29%2C+so+until+then+the+router+keeps+the+old+records+and+cannot+resynchronise+with+the+cache.%0A%0ARFC+8210+section+5.1%3A+the+party+that+finds+the+Session+IDs+differ+%22MUST+immediately+terminate+the+session+with+an+Error+Report+PDU+with+code+0+%28%22Corrupt+Data%22%29%2C+and+the+router+MUST+flush+all+data+learned+from+that+cache%22.+Section+6%3A+without+that+data+the+router+%22MUST+fall+back+to+a+Reset+Query%22.%0A%0ARelated%2C+not+the+same%3A+%23334+%28rtrlib+itself+finds+a+wrong+Session+ID+in+a+Cache+Response+and+goes+on+applying+it%29+and+%23335+%28the+Error+Report+it+sends+then%29.+Here+the+cache+finds+the+mismatch+and+reports+it%2C+and+rtrlib+never+starts+a+new+session.%0A%0A%23%23%23+Steps+to+reproduce+the+issue%0A%0A1.+An+RTR+cache+that+restarts+with+a+new+Session+ID%3A+StayRTR+0.6.4%2C+%60stayrtr+-cache+roas.json+-bind+127.0.0.1%3A8282+-rtr.retry+30%60+%28one+ROA+in+%60roas.json%60+is+enough%29.%0A2.+A+router+using+rtrlib%3A+FRR+with+%60rpki+retry_interval+5%60+and+%60rpki+cache+tcp+127.0.0.1+8282+preference+1%60.%0A3.+Wait+until+the+router+holds+the+cache%27s+ROA%2C+then+stop+StayRTR+and+start+it+again.%0A4.+Watch+the+RTR+exchange%2C+or+StayRTR%27s+log+with+%60-loglevel+debug%60+%28it+prints+each+query+and+why+it+refuses+it%29.%0A%0A%23%23%23+Expected+results%0A%0AAfter+the+Corrupt+Data+error%2C+the+next+connection+sends+a+Reset+Query%2C+and+the+router+has+the+cache%27s+data+again+within+one+retry+interval.%0A%0A%23%23%23+Actual+results%0A%0AFRR+sent+a+Serial+Query+with+the+old+Session+ID+every+5+s+%2824+in+120+s%29%2C+each+refused%2C+and+never+a+Reset+Query%3B+it+kept+the+old+records.+In+3+of+3+restarts+it+was+not+resynchronised+120+s+later.+The+exchange%2C+captured+on+the+router%3A%0A%0Ahttps%3A%2F%2Fgithub.com%2FAbbasMP17%2Fhalo-findings%2Fblob%2Fmain%2Ffindings%2FHALO-F-0002%2Fcapture-without-fix.txt%0A%0A%23%23%23+Versions%0A%0A-+rtrlib%3A+master+at+de65985+%289+Sep+2026%2C+%22rtr%3A+Fix+debug+build+in+FreeBSD+14%22%29%3B+the+code+in+question+is+the+same+in+%60packets.c%60+today%0A-+Operating+system%3A+Linux+%28Ubuntu+26.10%29%2C+x86_64%3B+GCC%2C+CMake%2C+%60-D+RTRLIB_TRANSPORT_SSH%3DNo+-D+WITH_BGPSEC%3DNo%60%0A-+RTR+cache%3A+StayRTR+0.6.4%3B+router%3A+FRR+10.9.0-dev+%28master+of+1+Dec+2026%29+with+this+rtrlib%0A%0A%23%23%23+A+fix%0A%0AAsk+for+a+new+session+on+Corrupt+Data%2C+both+when+the+cache+reports+it+and+where+rtrlib+itself+finds+a+wrong+Session+ID+in+a+Cache+Response+%28%23334%27s+place%29.+The+records+are+kept+until+the+new+set+has+arrived+and+then+replaced%2C+as+for+any+reset+%28%60is_resetting%60%29%2C+so+the+router+has+no+gap%3B+flushing+them+at+once+instead+would+follow+section+5.1+to+the+letter%2C+at+the+price+of+no+ROAs+until+the+new+set+arrives.+Which+one+you+prefer+is+yours+to+say%3B+a+pull+request+can+follow.%0A%0AThe+patch%3A+https%3A%2F%2Fgithub.com%2FAbbasMP17%2Fhalo-findings%2Fblob%2Fmain%2Ffindings%2FHALO-F-0002%2Ffix-rtrlib.diff%0A%0AWith+it%2C+the+same+3+restarts%3A+one+refused+Serial+Query%2C+a+Reset+Query+at+the+next+try%2C+the+cache%27s+data+again+after+11+s%2C+each+time.+rtrlib%27s+unit+tests+with+it%3A+13+of+15+pass%3B+%60test_packets%60+and+%60test_packets_static%60+do+not+compile+here+%28GCC+on+Ubuntu+26.10%3A+%22conflicting+types+for+%27__wrap_tr_send_all%27%22+in+the+test+file%29%2C+with+or+without+the+patch.%0A%0AFound+by+HALO%27s+findings+pipeline%3A+https%3A%2F%2Fgithub.com%2FAbbasMP17%2Fhalo-findings%2Fblob%2Fmain%2Ffindings%2FHALO-F-0002+%28HALO-F-0002%29) (logged in to GitHub): the project's own issue form opens, filled in. Read it, then press **Submit new issue**.
3. **Nothing else.** The report names this finding; the next nightly run finds it upstream, records its link and follows it.

## The text

**Title**: After a Session ID mismatch (Corrupt Data), rtrlib keeps the old session and never sends a Reset Query

### Description

When the RTR cache restarts with a new Session ID, the router's next Serial Query carries the old Session ID, and the cache answers with an Error Report, Corrupt Data ("Session ID mismatch"), as RFC 8210 section 5.1 asks. rtrlib then goes to `RTR_ERROR_FATAL`, connects again after the retry interval, and sends the same Serial Query with the same old Session ID, which gets the same error, again and again. `request_session_id` is set again only in `rtr_purge_outdated_records()`, once the expire interval has run out (7200 s by default), so until then the router keeps the old records and cannot resynchronise with the cache.

RFC 8210 section 5.1: the party that finds the Session IDs differ "MUST immediately terminate the session with an Error Report PDU with code 0 ("Corrupt Data"), and the router MUST flush all data learned from that cache". Section 6: without that data the router "MUST fall back to a Reset Query".

Related, not the same: #334 (rtrlib itself finds a wrong Session ID in a Cache Response and goes on applying it) and #335 (the Error Report it sends then). Here the cache finds the mismatch and reports it, and rtrlib never starts a new session.

### Steps to reproduce the issue

1. An RTR cache that restarts with a new Session ID: StayRTR 0.6.4, `stayrtr -cache roas.json -bind 127.0.0.1:8282 -rtr.retry 30` (one ROA in `roas.json` is enough).
2. A router using rtrlib: FRR with `rpki retry_interval 5` and `rpki cache tcp 127.0.0.1 8282 preference 1`.
3. Wait until the router holds the cache's ROA, then stop StayRTR and start it again.
4. Watch the RTR exchange, or StayRTR's log with `-loglevel debug` (it prints each query and why it refuses it).

### Expected results

After the Corrupt Data error, the next connection sends a Reset Query, and the router has the cache's data again within one retry interval.

### Actual results

FRR sent a Serial Query with the old Session ID every 5 s (24 in 120 s), each refused, and never a Reset Query; it kept the old records. In 3 of 3 restarts it was not resynchronised 120 s later. The exchange, captured on the router:

https://github.com/AbbasMP17/halo-findings/blob/main/findings/HALO-F-0002/capture-without-fix.txt

### Versions

- rtrlib: master at de65985 (9 Sep 2026, "rtr: Fix debug build in FreeBSD 14"); the code in question is the same in `packets.c` today
- Operating system: Linux (Ubuntu 26.10), x86_64; GCC, CMake, `-D RTRLIB_TRANSPORT_SSH=No -D WITH_BGPSEC=No`
- RTR cache: StayRTR 0.6.4; router: FRR 10.9.0-dev (master of 1 Dec 2026) with this rtrlib

### A fix

Ask for a new session on Corrupt Data, both when the cache reports it and where rtrlib itself finds a wrong Session ID in a Cache Response (#334's place). The records are kept until the new set has arrived and then replaced, as for any reset (`is_resetting`), so the router has no gap; flushing them at once instead would follow section 5.1 to the letter, at the price of no ROAs until the new set arrives. Which one you prefer is yours to say; a pull request can follow.

The patch: https://github.com/AbbasMP17/halo-findings/blob/main/findings/HALO-F-0002/fix-rtrlib.diff

With it, the same 3 restarts: one refused Serial Query, a Reset Query at the next try, the cache's data again after 11 s, each time. rtrlib's unit tests with it: 13 of 15 pass; `test_packets` and `test_packets_static` do not compile here (GCC on Ubuntu 26.10: "conflicting types for '__wrap_tr_send_all'" in the test file), with or without the patch.

Found by HALO's findings pipeline: https://github.com/AbbasMP17/halo-findings/blob/main/findings/HALO-F-0002 (HALO-F-0002)
