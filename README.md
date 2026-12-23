# spt-fika-docker

SPT server with the Fika server mod, built on the official SPT image
[`ghcr.io/sp-tushonka/server-csharp`](https://github.com/SP-Tushonka/server-csharp/pkgs/container/server-csharp).

## Running

1. Copy [`compose.yaml`](deploy/compose.yaml) and [`.env.example`](deploy/.env.example) into a directory on your server.
2. Rename `.env.example` to `.env` and adjust it.
3. Start the server:

   ```bash
   docker compose up -d
   ```

4. Open the web UI at `https://<host>:6969` (self-signed certificate). The default login is `spt` / `spt`; it is set in
   `SPT_Data/configs/http.json` inside the image, so changes there don't persist.

Data is stored in `./user`: mods, profiles and the Fika config. Old Fika installs are moved to `user/backups/`.

To update, set `SPT_FIKA_TAG` to the new SPT version and run `docker compose pull && docker compose up -d`.

## Environment variables

| Variable           | Default   | Description                                                        |
| ------------------ | --------- | ------------------------------------------------------------------ |
| `PUID` / `PGID`    | 1000      | Owner of `./user`, and the user the server runs as                 |
| `SPT_IP`           | 0.0.0.0   | Address the server listens on inside the container                 |
| `SPT_PORT`         | 6969      | Listen port                                                        |
| `SPT_BACKEND_IP`   | 0.0.0.0   | Address the server reports to clients                              |
| `SPT_BACKEND_PORT` | SPT_PORT  | Port the server reports to clients                                 |
| `FIKA_VERSION`     | see image | Fika release to install                                            |
| `FIKA_AUTO_UPDATE` | true      | Replace an installed Fika version that differs from `FIKA_VERSION` |

The listen settings are also written into `fika.jsonc` on every start, since Fika overrides SPT's `http.json`.

## Releasing

The SPT version is read from the `FROM` tag in the Dockerfile, the default Fika version is `ENV FIKA_VERSION`. Dependabot keeps
the base image and the actions up to date.

Run the `Release` workflow on `main` to push `:<version>`, `:<major>.<minor>`, `:<major>` and `:latest`. Running it
again for the same version overwrites them.

## Local development

```bash
docker compose up -d --build
docker compose logs -f
```

Linting, as in CI:

```bash
docker run --rm -v "$PWD:/repo" -w /repo rhysd/actionlint
docker run --rm -v "$PWD:/repo" -w /repo koalaman/shellcheck fika-entrypoint.sh
docker run --rm -v "$PWD:/repo" -w /repo mvdan/shfmt -d .
docker run --rm -i hadolint/hadolint < Dockerfile
```

On Windows Git Bash, prefix the `docker run` commands with `MSYS_NO_PATHCONV=1`.

## Credits

Inspired by [zhliau/fika-spt-server-docker](https://github.com/zhliau/fika-spt-server-docker).
