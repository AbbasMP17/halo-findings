# HALO-F-0002's reproduction: rtrlib at REF (a tag or commit), with fix.diff applied when FIX=1, and the repro program.
FROM ubuntu:24.04
ARG REF=v0.8.0
ARG FIX=0
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update -qq && apt-get install -y -qq --no-install-recommends git ca-certificates cmake build-essential \
    pkg-config >/dev/null
COPY repro.c fix.diff /src/
RUN git clone -q https://github.com/rtrlib/rtrlib.git /src/rtrlib && cd /src/rtrlib && git checkout -q "$REF" && \
    if [ "$FIX" = 1 ]; then git apply /src/fix.diff; fi && \
    cmake -D CMAKE_BUILD_TYPE=Release -D CMAKE_INSTALL_PREFIX=/usr -D RTRLIB_TRANSPORT_SSH=No -D UNIT_TESTING=No . \
      >/dev/null && make -j"$(nproc)" >/dev/null && make install >/dev/null && ldconfig && \
    if grep -q "rtr_mgr_setup_sockets" /usr/include/rtrlib/rtr_mgr.h; then OLD=; else OLD=-DOLD_API; fi && \
    gcc $OLD -o /usr/local/bin/repro /src/repro.c -lrtr -lpthread
ENTRYPOINT ["/usr/local/bin/repro"]
