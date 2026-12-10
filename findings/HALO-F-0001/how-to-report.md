# HALO-F-0001: how to report it upstream

> **Not to be reported.** OpenBSD fixed it in its tree on 7 December 2026, the day after HALO found it: commit
> c4ee18cc4e ("Improve the rtr activity timer handling", `rtr_proto.c` revision 1.56) stops the refresh timer when the
> session closes, which is this finding's fix. OpenBGPD's next release, made from OpenBSD's tree, is expected to have it.
> The e-mail (`email-to-bugs-openbsd.txt`) was never sent and stays as a record. (Found on 10 December by checking OpenBSD's current source; the pipeline now does that every night.)

A person sends the report; the pipeline never does.

0. **First, upstream now**: `halo findings check` (or the finding's *Upstream now* line from last night). If it says
   fixed, do not report.
1. **Where.** The bug is in bgpd's own code (`usr.sbin/bgpd/rtr_proto.c`), which OpenBSD develops and OpenBGPD-portable
   takes as it is, so the report goes to **bugs@openbsd.org** (OpenBSD's `sendbug(1)` needs an OpenBSD machine; a plain
   e-mail is the way without one). OpenBGPD-portable's GitHub (github.com/openbgpd-portable/openbgpd-portable/issues) is
   for problems of the portable build; an issue there can point to the e-mail once it is in the archive.
2. **The text.** `email-to-bugs-openbsd.txt`: the subject, then the body from `>Synopsis:` down. Send it as **plain text**
   (no HTML), with the diff **inline**, not as an attachment, and with line wrapping turned off, so the patch applies.
3. **Check it arrived.** It appears in the list's archive within an hour or so (marc.info, list `openbsd-bugs`).
4. **Record it here.** In `findings.json`, set this finding's `status` to `reported` and `upstream` to the archive link.
   The pipeline keeps what is set there.
5. **Afterwards.** Answer questions on the list. When a fix is committed, HALO's image watch picks up the release that
   has it, and this finding's probe says *no longer seen* on its issue.
