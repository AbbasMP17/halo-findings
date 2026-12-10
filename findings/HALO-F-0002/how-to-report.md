# HALO-F-0002: how to report it upstream

A person reports it; the pipeline never does.

0. **First, upstream now**: `halo findings check --probe frr-rtr-reconnect` (or the finding's *Upstream now* line).
   If it says fixed, do not report. Read the related open issues it lists (#334, #335 on 10 December): they are about
   the same part of rtrlib, not this fault; mention them in the report.
1. **Where.** The fault is in rtrlib (FRR's RTR client library): **github.com/rtrlib/rtrlib/issues**, a new issue. rtrlib takes
   pull requests on GitHub too; open the issue first and offer the patch there, so its maintainers can say which fix they want
   (see the analysis: keep the records until the new set arrives, or flush at once as RFC 8210 section 5.1 says).
2. **The text.** `issue-to-rtrlib.md`: its first line is the title, the rest the body (GitHub's Markdown). Attach nothing: the
   patch and the capture are in the body.
3. **Record it here.** In `findings.json`, set this finding's `status` to `reported` and `upstream` to the issue's link. The
   next nightly run says so on this finding's issue.
4. **Afterwards.** Answer the maintainers' questions. When rtrlib has a fix and HALO's FRR image is rebuilt with it, the
   probe `frr-rtr-reconnect` passes and, after three nights, the issue here says *no longer seen*.
