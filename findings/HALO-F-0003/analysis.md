# HALO-F-0003: the analysis

A limitation, not a bug: RTR version 2 (draft-ietf-sidrops-8210bis), which carries ASPA, is still an Internet-Draft.

StayRTR 0.6.4 (the newest release, March 2026) refuses a router that offers version 2. Its own log:
`has bad version (received: v2, current: v0)`, also when started with `-protocol 2`. Its source defines only versions 0 and 1,
on its master branch too (last change August 2026), although its README lists ASPA. So a router validating with rpki-client
through StayRTR gets ROAs but no ASPA. Routinator (RTR version 2) serves both to the same routers (the probe's control).

Nothing to report as a bug. A feature request to github.com/bgp/stayrtr is possible if one is not already open.
