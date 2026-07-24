#!/bin/sh

. /lib.subr

set -e

create_user

chown -R noroot:noroot /conf /books

if [ ! -f /conf/client_secrets.json ]; then
    echo "{}" > /conf/client_secrets.json
fi

export CALIBRE_DBPATH=/conf

if [ "$1" = "cps" ]; then
    if [ ! -f /conf/app.db ]; then
        info "First time run, creating app.db"

        su-exec noroot cps -d

        sqlite3 /conf/app.db <<EOS
update settings set config_kepubifypath='/usr/bin/kepubify' where config_kepubifypath is NULL or LENGTH(config_kepubifypath)=0;
EOS

        info "Successfully set kepubify paths in '/conf/app.db'!"
    fi

    set -- su-exec noroot "$@"
fi

exec "$@"
