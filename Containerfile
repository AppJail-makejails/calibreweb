ARG FREEBSD_RELEASE

FROM ghcr.io/appjail-makejails/core:${FREEBSD_RELEASE}

ARG PYVER
ARG NO_PKGCLEAN

LABEL org.opencontainers.image.title="Calibre-Web" \
    org.opencontainers.image.description="Web interface for viewing and downloading eBooks from a Calibre DB" \
    org.opencontainers.image.source="https://github.com/AppJail-makejails/calibreweb" \
    org.opencontainers.image.url="https://github.com/AppJail-makejails/calibreweb" \
    org.opencontainers.image.vendor="DtxdF" \
    org.opencontainers.image.authors="Jesús Daniel Colmenares Oviedo <dtxdf@disroot.org>"

RUN set -xe; \
    \
    pkg update; \
    pkg install -y py${PYVER}-calibreweb calibre kepubify unrar; \
    \
    if [ -z "${NO_PKGCLEAN}" ]; then \
        pkg clean -a; \
        rm -rf /var/cache/pkg/*; \
    fi; \
    rm -rf /var/db/pkg/repos/*

WORKDIR /conf

VOLUME ["/conf", "/books"]

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh && \
    mkdir -p /conf /books && \
    fetch -qo /books/metadata.db \
        https://github.com/janeczku/calibre-web/raw/master/library/metadata.db

EXPOSE 8083
ENTRYPOINT ["/entrypoint.sh"]
CMD ["cps", "-i", "0.0.0.0", "-p", "/conf/app.db", "-g", "/conf/gdrive.db", "-o", "/dev/stdout"]
