#!/bin/sh
# Custom entrypoint for the docker image.
# Installs or updates the Fika server mod in the user/ volume and syncs Fika's SPT http override
set -eu

MODS_DIR=/opt/spt/user/mods
BACKUP_DIR=/opt/spt/user/backups
FIKA_DIR="${MODS_DIR}/fika-server"
FIKA_CONFIG="${FIKA_DIR}/assets/configs/fika.jsonc"
VERSION_FILE="${FIKA_DIR}/.fika-version"
FIKA_URL="https://github.com/project-fika/Fika-Server-CSharp/releases/download/v${FIKA_VERSION}/Fika.Server.Release.${FIKA_VERSION}.zip"

# Downloads FIKA_VERSION and installs it into FIKA_DIR, backing up any existing install
install_fika() {
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    # Download and extract the fika release
    if ! curl -fsSL "$FIKA_URL" -o "${tmp}/fika.zip"; then
        echo "[fika] ERROR: failed to download ${FIKA_URL}" >&2
        exit 1
    fi
    busybox unzip -q "${tmp}/fika.zip" -d "$tmp"
    src="${tmp}/SPT_Runtime/user/mods/fika-server"
    if [ ! -d "$src" ]; then
        echo "[fika] ERROR: fika-server not found in ${FIKA_URL}" >&2
        exit 1
    fi

    # Move the current install to the backup dir
    backup=
    if [ -d "$FIKA_DIR" ]; then
        backup="${BACKUP_DIR}/fika-server-$(date +%Y%m%dT%H%M%S)"
        mkdir -p "$BACKUP_DIR"
        mv "$FIKA_DIR" "$backup"
        echo "[fika] Previous install moved to ${backup}"
    fi
    mkdir -p "$MODS_DIR"
    mv "$src" "$FIKA_DIR"
    # Restore the previous config
    if [ -n "$backup" ] && [ -d "${backup}/assets/configs" ]; then
        cp -a "${backup}/assets/configs" "${FIKA_DIR}/assets/"
    fi
    # Remember which version is installed, compared on the next start
    echo "$FIKA_VERSION" > "$VERSION_FILE"

    # The EXIT trap would not run after the final exec
    rm -rf "$tmp"
    trap - EXIT
    echo "[fika] Fika ${FIKA_VERSION} installed"
}

# Check installed fika version
if [ -f "${FIKA_DIR}/FikaServer.dll" ]; then
    installed=$(cat "$VERSION_FILE" 2> /dev/null || echo unknown)
else
    installed=none
fi

# Install fika when it isn't installed yet
if [ "$installed" = "$FIKA_VERSION" ]; then
    :
elif [ "$installed" = none ] || [ "${FIKA_AUTO_UPDATE:-true}" = true ]; then
    echo "[fika] Installed Fika: ${installed}, installing ${FIKA_VERSION}"
    install_fika
else
    echo "[fika] WARNING: installed Fika version ${installed} != ${FIKA_VERSION}; FIKA_AUTO_UPDATE=false, leaving it as is"
fi

# Fika overrides SPT's http.json with its own server.SPT.http block, so a 127.0.0.1 there would make the
# server unreachable from outside the container. Same values and fallbacks as the official entrypoint.
if [ -f "$FIKA_CONFIG" ]; then
    tmp_config="${FIKA_CONFIG}.tmp"
    if jq \
        --arg ip "${SPT_IP:-0.0.0.0}" \
        --argjson port "${SPT_PORT:-6969}" \
        --arg bip "${SPT_BACKEND_IP:-127.0.0.1}" \
        --argjson bport "${SPT_BACKEND_PORT:-${SPT_PORT:-6969}}" \
        '.server.SPT.http += {ip: $ip, port: $port, backendIp: $bip, backendPort: $bport}' \
        "$FIKA_CONFIG" > "$tmp_config"; then
        # Only replace the file when something changed
        if cmp -s "$tmp_config" "$FIKA_CONFIG"; then rm -f "$tmp_config"; else mv "$tmp_config" "$FIKA_CONFIG"; fi
    else
        rm -f "$tmp_config"
        echo "[fika] WARNING: could not update ${FIKA_CONFIG} (comments in the file?), leaving it as is" >&2
    fi
fi

# Run the entrypoint script from the official image
exec /usr/local/bin/entrypoint.sh "$@"
