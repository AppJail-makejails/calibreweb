# Calibre-Web

Calibre-Web is a web app that offers a clean and intuitive interface for browsing, reading, and downloading eBooks using a valid Calibre database.

github.com/janeczku/calibre-web

<img src="https://raw.githubusercontent.com/janeczku/calibre-web/refs/heads/master/cps/static/icon.png" width="30%" height="auto" alt="Calibre-Web logo">

## How to use this Makejail

### Application Setup

WebUI can be found at `http://your-ip:8083` (from external hosts) or at `http://calibre-web:8083` (from the same host, provided you have [enabled DNS in AppJail](https://appjail.readthedocs.io/en/latest/networking/DNS/) and the jail is named `calibre-web`).

On the initial setup screen, enter `/books` as your calibre library location.

**Default admin login**: *Username*: `admin` *Password*: `admin123`

If you lock yourself out or forget a password, you will need to specify the app.db similar to this: `appjail oci exec calibre-web cps -p /conf/app.db -s <user>:<pass>`. If you fail to specify the proper db, it will appear to succeed, but it will not work.

[unrar](https://freshports.org/archivers/unrar) is included by default and needs to be set in the Calibre-Web admin page (`Basic Configuration:External Binaries`) with a path of `/usr/local/bin/unrar`.

Ebook conversion is enabled by default utilising [Calibre](https://freshports.org/deskutils/calibre), this means if you don't require this feature the container isn't uneccessarily bloated but should you require it, it is easily available. To use this option, go to the Calibre-Web admin page (`Basic Configuration:External Binaries`) set the **Path to Calibre E-Book Converter** to `/usr/local/bin/ebook-convert` on versions 0.6.21 and lower. For 0.6.22 and higher, set the directory, `/usr/local/bin/` only.

This image contains the [kepubify](https://freshports.org/textproc/kepubify) ebook conversion tool to convert epub to kepub. In the Calibre-Web admin page (`Basic Configuration:External Binaries`) set the **Path to Kepubify E-Book Converter** to `/usr/local/bin/kepubify`.

### Standalone

```console
$ mkdir -p /var/appjail-volumes/calibre-web/conf
$ appjail oci run -Pd \
    -o overwrite=force \
    -o virtualnet=":<random> default" \
    -o nat \
    -o fstab="/var/appjail-volumes/calibre-web/conf /conf" \
    -o fstab="/path/to/your/calibre/library /books <pseudofs>" \
    -e OAUTHLIB_RELAX_TOKEN_SCOPE=1 \ # See https://github.com/janeczku/calibre-web/issues/1472
    -e TZ=UTC \
    -e PUID=1000 \
    -e PGID=1000 \
    ghcr.io/appjail-makejails/calibreweb calibre-web
```

### Deploy using `appjail-director`

```yaml
options:
  - virtualnet: ':<random> default'
  - nat:
  - container: 'args:--pull'

services:
  calibre-web:
    name: calibre-web
    makejail: gh+AppJail-makejails/calibreweb
    volumes:
      - conf: /conf
      - books: /books
    oci:
      environment:
        - PUID: 1000
        - PGID: 1000
        - TZ: UTC
        # see https://github.com/janeczku/calibre-web/issues/1472
        - OAUTHLIB_RELAX_TOKEN_SCOPE: 1
    options:
      - expose: 8083

volumes:
  conf:
    device: /var/appjail-volumes/calibre-web/conf
  books:
    device: /path/to/your/calibre/library
```

### Arguments (stage: build)

* `calibreweb_from` (default: `ghcr.io/appjail-makejails/calibreweb`): Location of OCI image. See also [OCI Configuration](#oci-configuration).
* `calibreweb_tag` (default: `latest`): OCI image tag. See also [OCI Configuration](#oci-configuration).

### Environment (OCI image)

* `TZ` (optional): Timezone (IANA name)
* `PGID` (default: `1000`): Equivalent to `PUID` but for the Process Group ID.
* `PUID` (default: `1000`): Process User ID for the container's main process, allowing you to match the owner of files written to mounted host volumes to your host system's user. Writable volumes are changed based on this environment variable.
* `UMASK` (default: `0022`): Override default umask setting.

### Volumes

| Name | Owner | Group | Perm | Type | Mountpoint |
| --- | --- | --- | --- | --- | --- |
| appjail-12484f0067-books | `${PUID}` | `${PGID}` | - | - | /books |
| appjail-43af61d1bf-conf | `${PUID}` | `${PGID}` | - | - | /conf |

## OCI Configuration

```yaml
build:
  variants:
    - tag: 15.1
      containerfile: Containerfile
      aliases: ["latest"]
      default: true
      args:
        FREEBSD_RELEASE: "15.1"
        PYVER: "312"
        NO_PKGCLEAN: "1"
      cache_dirs: ["pkgcache0:/var/cache/pkg"]
```

## Notes

1. The ideas present in the Docker image of Calibre-Web are taken into account for users who are familiar with it.
