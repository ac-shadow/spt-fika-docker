FROM ghcr.io/sp-tushonka/server-csharp:5.0.0@sha256:2050ecbdce9f5e8ff40fa7148adc822f3e94a62ca497f554cac53347ca8204d7

# Copy busybox which provides `unzip` so we don't need to install it manually.
COPY --from=busybox:1.37-musl@sha256:ab3c17bffe320906cb217e1ef8d840a2c188a4a133b53216f6f10acb6360981d \
    /bin/busybox /usr/local/bin/busybox

ENV FIKA_VERSION=3.0.0

COPY --chmod=755 fika-entrypoint.sh /usr/local/bin/fika-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/fika-entrypoint.sh"]
