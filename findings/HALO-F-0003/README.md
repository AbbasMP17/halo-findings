# HALO-F-0003: StayRTR does not speak RTR version 2, so it cannot serve ASPA

**Software**: StayRTR · **Kind**: limitation · **Status**: confirmed · **First seen**: 2026-12-06 · **Last seen**: 2026-12-09

## The rule

StayRTR and RTR version 2 (draft-ietf-sidrops-8210bis), the version that carries ASPA: HALO's FRR labs need it
to use rpki-client. A limitation, not a bug: version 2 is still a draft.

## The last run

Versions: StayRTR 0.6.4

OpenBGPD: 0 ROA, 0 ASPA; FRR: 1 ROA, 0 ASPA (1 and 1 expected, RTR version 2); StayRTR: 127.0.0.1:33654 (v0) / Serial: 0: has bad version (received: v2, current: v0) error

## Files

- [`analysis.md`](analysis.md)

| router | roas | aspas |
|---|---|---|
| openbgpd | 0 | 0 |
| frr | 1 | 0 |

## Upstream

Not reported yet. Where: https://github.com/bgp/stayrtr/issues. The analysis, when there is one, is next to this page; a person reports it after confirming it.
