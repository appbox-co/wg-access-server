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

until [[ $(curl -i -H "Accept: application/json" -H "Content-Type:application/json" -X POST "https://api.cylo.io/v1/apps/installed/${INSTANCE_ID}" | grep '200') ]]
    do
    sleep 5
done

exec "$@"