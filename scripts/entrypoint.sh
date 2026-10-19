#!/bin/bash

CALLBACK_PENDING_FLAG="/etc/appbox_callback_pending"
CALLBACK_HELPER="/usr/local/bin/appbox-installed-callback"

# Send the pending Appbox installed callback. This runs in the background: the
# API accepts one installed callback per install or update and rejects the
# rest (401 once the token has been used or cleared, or when serverapi has
# already called back), so waiting for it in front of `exec` kept
# wg-access-server down forever. The helper stops after a rejection.
send_pending_callback() {
    set +e
    "${CALLBACK_HELPER}"
    rm -f "${CALLBACK_PENDING_FLAG}"
}

if [[ ! -f  /config/private.key ]]; then
    wg genkey > /config/private.key
fi

export WG_WIREGUARD_PRIVATE_KEY="$(cat /config/private.key)"

mkdir -p /dev/net
if [ ! -c /dev/net/tun ]; then
    mknod /dev/net/tun c 10 200
fi

rm /run/wireguard/wg0.sock

# The callback is still requested on every start, as before, but it is only
# marked pending here and sent in the background, so it never delays the app.
touch "${CALLBACK_PENDING_FLAG}"

if [[ -f "${CALLBACK_PENDING_FLAG}" ]]; then
    send_pending_callback </dev/null &
fi

exec "$@"
