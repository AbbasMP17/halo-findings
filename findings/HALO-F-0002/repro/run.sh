#!/bin/sh
# HALO-F-0002, reproduced with Docker only: StayRTR (its official image) and rtrlib with a 5 s retry interval. StayRTR is
# restarted (a new Session ID); rtrlib should then send a Reset Query (RFC 8210 sections 5.1 and 6).
#   ./run.sh [REF] [FIX]     REF: an rtrlib tag or commit (v0.8.0); FIX=1 applies fix.diff
# Prints StayRTR's view of every query after the restart, then: BUG (no Reset Query, the old session again and again)
# or OK (a Reset Query, the cache's data again).
set -e
REF=${1:-v0.8.0}; FIX=${2:-0}; T=halo-f-0002-$$; HERE=$(cd "$(dirname "$0")" && pwd)
docker build -q -t "$T" --build-arg REF="$REF" --build-arg FIX="$FIX" "$HERE" >/dev/null
docker run -d --name "$T-cache" --entrypoint sh rpki/stayrtr:v0.6.4 -c 'sleep 600' >/dev/null
trap 'docker rm -f "$T-cache" "$T-router" >/dev/null 2>&1; docker rmi "$T" >/dev/null 2>&1' EXIT
docker exec -i "$T-cache" sh -c 'cat > /tmp/roas.json' < "$HERE/roas.json"
CACHE='./stayrtr -cache /tmp/roas.json -bind 127.0.0.1:8282 -checktime=false -rtr.retry 5 -loglevel debug >>/tmp/log 2>&1'
docker exec -d "$T-cache" sh -c "$CACHE"; sleep 2
docker run -d --name "$T-router" --network "container:$T-cache" "$T" 127.0.0.1 8282 5 100 >/dev/null
sleep 10
docker exec "$T-cache" sh -c "pkill stayrtr; sleep 1; echo RESTART >> /tmp/log; $CACHE &" ; sleep 60
docker exec "$T-cache" sh -c 'sed -n "/RESTART/,\$p" /tmp/log' | grep -E "Received PDU|Invalid request" | sed 's/^time=//' | head -12
SQ=$(docker exec "$T-cache" sh -c 'sed -n "/RESTART/,\$p" /tmp/log' | grep -c "Received PDU Serial Query" || true)
RQ=$(docker exec "$T-cache" sh -c 'sed -n "/RESTART/,\$p" /tmp/log' | grep -c "Received PDU Reset Query" || true)
echo "rtrlib $REF$( [ "$FIX" = 1 ] && echo ' with the fix'): in 60 s after the restart, $SQ Serial Queries, $RQ Reset Queries"
if [ "$RQ" -eq 0 ] && [ "$SQ" -ge 3 ]; then echo "BUG: the old session again and again, never a Reset Query"; exit 1; fi
if [ "$RQ" -ge 1 ]; then echo "OK: a Reset Query after the mismatch"; exit 0; fi
echo "UNCLEAR: neither (see the log above)"; exit 3
