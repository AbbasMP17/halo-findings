# HALO-F-0001: how to report it upstream

A person sends the report; the pipeline never does.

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
