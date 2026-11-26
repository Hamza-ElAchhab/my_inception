#!/bin/bash

set -e

if [ ! -f /the_certificate/server.crtf ] || [ ! -f /the_key/server.key ];then
    mkdir -p /the_certificate
    mkdir -p /the_key
    openssl req -x509 -nodes -out /the_certificate/server.crtf -keyout /the_key/server.key -subj="/CN=${DN}"
fi

exec nginx -g "daemon off;"
