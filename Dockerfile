FROM ghcr.io/sp-tushonka/server-csharp:5.0.1@sha256:9edec63d11e32f6ccdc594f752294858421601b81636d87c3c54f349f6b17d4a

# Copy busybox which provides `unzip` so we don't need to install it manually.
COPY --from=busybox:1.37-musl@sha256:ab3c17bffe320906cb217e1ef8d840a2c188a4a133b53216f6f10acb6360981d \
    /bin/busybox /usr/local/bin/busybox

ENV FIKA_VERSION=3.0.0

COPY --chmod=755 fika-entrypoint.sh /usr/local/bin/fika-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/fika-entrypoint.sh"]
