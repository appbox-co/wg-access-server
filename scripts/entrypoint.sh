#!/bin/bash

if [[ ! -f  /config/private.key ]]; then
    wg genkey > /config/private.key
fi

export WG_WIREGUARD_PRIVATE_KEY="$(cat /config/private.key)"

mkdir -p /dev/net
if [ ! -c /dev/net/tun ]; then
    mknod /dev/net/tun c 10 200
fi

rm /run/wireguard/wg0.sock

# Tell Appbox the app is installed. This is sent on every start, in the
# background so that an unreachable API cannot delay wg-access-server. The
# helper retries temporary failures and stops on a rejection.
/scripts/appbox-installed-callback </dev/null &

exec "$@"
