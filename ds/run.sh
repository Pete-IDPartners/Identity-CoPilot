#!/bin/bash
#
# Compose-friendly launcher for PingDS.
# Runs the K8s-style init (idempotent) then exec's start-ds in the foreground.
# PEM keys/truststore are baked into the image at build time.

set -eu

bash /opt/opendj/docker-entrypoint.sh init
exec bash /opt/opendj/docker-entrypoint.sh start
