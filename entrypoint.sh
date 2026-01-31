#!/bin/sh
set -e

CONFIG_FILE="/data/psiphon.json"
SOCKS_PORT=${SOCKS_PORT:-1080}
HTTP_PORT=${HTTP_PORT:-8443}
PSIPHON_CHANNEL_ID=${PSIPHON_CHANNEL_ID:-FFFFFFFFFFFFFFFF}
PSIPHON_SPONSOR_ID=${PSIPHON_SPONSOR_ID:-FFFFFFFFFFFFFFFF}
REMOTE_SERVER_LIST_URL=${REMOTE_SERVER_LIST_URL:-"https://s3.amazonaws.com//psiphon/web/mjr4-p23r-puwl/server_list_compressed"}
REMOTE_SERVER_LIST_SIGNATURE_PUBLIC_KEY=${REMOTE_SERVER_LIST_SIGNATURE_PUBLIC_KEY:-"MIICIDANBgkqhkiG9w0BAQEFAAOCAg0AMIICCAKCAgEAt7Ls+/39r+T6zNW7GiVpJfzq/xvL9SBH5rIFnk0RXYEYavax3WS6HOD35eTAqn8AniOwiH+DOkvgSKF2caqk/y1dfq47Pdymtwzp9ikpB1C5OfAysXzBiwVJlCdajBKvBZDerV1cMvRzCKvKwRmvDmHgphQQ7WfXIGbRbmmk6opMBh3roE42KcotLFtqp0RRwLtcBRNtCdsrVsjiI1Lqz/lH+T61sGjSjQ3CHMuZYSQJZo/KrvzgQXpkaCTdbObxHqb6/+i1qaVOfEsvjoiyzTxJADvSytVtcTjijhPEV6XskJVHE1Zgl+7rATr/pDQkw6DPCNBS1+Y6fy7GstZALQXwEDN/qhQI9kWkHijT8ns+i1vGg00Mk/6J75arLhqcodWsdeG/M/moWgqQAnlZAGVtJI1OgeF5fsPpXu4kctOfuZlGjVZXQNW34aOzm8r8S0eVZitPlbhcPiR4gT/aSMz/wd8lZlzZYsje/Jr8u/YtlwjjreZrGRmG8KMOzukV3lLmMppXFMvl4bxv6YFEmIuTsOhbLTwFgh7KYNjodLj/LsqRVfwz31PgWQFTEPICV7GCvgVlPRxnofqKSjgTWI4mxDhBpVcATvaoBl1L/6WLbFvBsoAUBItWwctO2xalKxF5szhGm8lccoc5MZr8kfE0uxMgsxz4er68iCID+rsCAQM="}

cat <<EOF > "$CONFIG_FILE"
{
    "LocalSocksProxyPort": $SOCKS_PORT,
    "LocalHttpProxyPort": $HTTP_PORT,
    "ListenInterface": "any",
    "PropagationChannelId": "$PSIPHON_CHANNEL_ID",
    "SponsorId": "$PSIPHON_SPONSOR_ID",
    "RemoteServerListUrl": "$REMOTE_SERVER_LIST_URL",
    "RemoteServerListSignaturePublicKey": "$REMOTE_SERVER_LIST_SIGNATURE_PUBLIC_KEY",
    "DataRootDirectory": "/data",
    "UseIndistinguishableTLS": true
EOF

if [ -n "$TARGET_SERVER_ENTRY" ]; then
    echo "    ,\"TargetServerEntry\": \"$TARGET_SERVER_ENTRY\"" >> "$CONFIG_FILE"
fi

if [ -n "$EGRESS_REGION" ]; then
    echo "    ,\"EgressRegion\": \"$EGRESS_REGION\"" >> "$CONFIG_FILE"
fi

echo "}" >> "$CONFIG_FILE"

exec /usr/local/bin/psiphon-tunnel-core -config "$CONFIG_FILE"
