# HALO-F-0003: StayRTR does not speak RTR version 2, so it cannot serve ASPA

**Software**: StayRTR · **Kind**: limitation · **Status**: confirmed · **First seen**: 2026-12-06 · **Last seen**: 2026-12-10

## Upstream now

**not fixed in the source** (checked 2026-12-10, in bgp/stayrtr lib/structs.go (master)). What the check looks for: RTR version 2 defined.

Issues and pull requests upstream on the subject (to see whether it is reported already):

- [#2](https://github.com/bgp/stayrtr/issues/2) (closed) Remove -verify option
- [#187](https://github.com/bgp/stayrtr/pull/187) (open) Always send the version Error Report before closing the connection
- [#126](https://github.com/bgp/stayrtr/pull/126) (open) First stab at implementing draft-ietf-sidrops-8210bis-14
- [#156](https://github.com/bgp/stayrtr/pull/156) (open) Putting back ASPA support.
- [#168](https://github.com/bgp/stayrtr/issues/168) (closed) Connection drops when enabling Version 2 (ASPA + ROA) on Huawei NetEngine8000
- [#165](https://github.com/bgp/stayrtr/issues/165) (closed) RTR v2 clients cannot negotiate down to v1 — connection closed without Error Report
- [#147](https://github.com/bgp/stayrtr/issues/147) (closed) StayRTR RPM packaging, missing stayrtr binary
- [#142](https://github.com/bgp/stayrtr/pull/142) (closed) Fix race sending error report before tcp connection closed

## The rule

StayRTR and RTR version 2 (draft-ietf-sidrops-8210bis), the version that carries ASPA: HALO's FRR labs need it
to use rpki-client. A limitation, not a bug: version 2 is still a draft.

## The last run

Versions: StayRTR 0.6.4

OpenBGPD: 0 ROA, 0 ASPA; FRR: 1 ROA, 0 ASPA (1 and 1 expected, RTR version 2); StayRTR: 127.0.0.1:49240 (v0) / Serial: 0: has bad version (received: v2, current: v0) error

## Files

- [`analysis.md`](analysis.md)

## Reporting

Not reported yet. Where: https://github.com/bgp/stayrtr/issues. The analysis, when there is one, is next to this page; a person reports it after confirming it. Before sending: `halo findings check` (upstream, now).
