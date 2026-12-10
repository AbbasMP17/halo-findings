# HALO findings

Bugs and limitations that [HALO](#about) finds in the software of its BGP and RPKI labs: router software (OpenBGPD,
FRR), RPKI validators and RTR caches. Each one comes from a probe: a small, repeatable experiment in throwaway
containers with a rule, fixed before it ran, for what counts as a fault. The probes run every night; this page and
each finding's issue are updated by them.

| Finding | Software | What | Kind | Status | Upstream now | First seen | Last seen |
|---|---|---|---|---|---|---|---|
| [HALO-F-0001](findings/HALO-F-0001/README.md) | OpenBGPD | OpenBGPD sends an RTR Serial Query with no session after its cache restarts | bug | fixed upstream before it was reported | fixed in the source by c4ee18cc4e (2026-12-07), not in a release yet (newest: 9.3) | 2026-12-06 | 2026-12-10 |
| [HALO-F-0002](findings/HALO-F-0002/README.md) | rtrlib (FRR) | rtrlib keeps its old RTR session after a Session ID mismatch: FRR does not resynchronise with a restarted cache | bug | confirmed, fix tested | not fixed in the source | 2026-12-09 | 2026-12-10 |
| [HALO-F-0003](findings/HALO-F-0003/README.md) | StayRTR | StayRTR does not speak RTR version 2, so it cannot serve ASPA | limitation | confirmed | not fixed in the source | 2026-12-06 | 2026-12-10 |

**Upstream now** is checked every night, before anything else: the project's current source, its newest release, and
its open issues. A finding fixed upstream is not to be reported, even if it was found here first.

**Status**: *needs triage* (found by a probe, not yet confirmed by a person); *confirmed* (cause understood);
*reported* (sent upstream, with the link); *fixed upstream*; *no longer seen* (a newer version passes the probe).

**Reporting upstream** is done by a person, never by the pipeline: each finding has a drafted report and the steps.

## About

HALO is a BGP security tool for network operators and for teaching: real routers in containers with a routed RPKI
(CAs, validators, RTR), attack and fault scenarios, and a what-if engine. Its own code is not in this repository.
Each finding here holds what is needed to see it without HALO: versions, the rule, the evidence, and a way to repeat it.

## Licence

Apache License 2.0 ([LICENSE](LICENSE)), except the patches (`*.diff`): each is offered under the licence of the
project it changes (OpenBGPD: ISC), so that project can take it.

_Updated by HALO's findings pipeline, 2026-12-10 14:18 UTC._
