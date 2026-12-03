# simple nw app builder

[![Build Status](https://travis-ci.org/drom/simple-nwjs-app.svg?branch=master)](https://travis-ci.org/drom/simple-nwjs-app)

The BASH script `build.sh` that builds simple JS APP `src/` with [nwjs](http://nwjs.io) for Linux/Mac/Windows desktops.

## Run Linux/MacOS

  * Put your NWJS APP into the `src/` folder.
  * Download & run script
```bash
wget https://raw.githubusercontent.com/drom/simple-nwjs-app/master/build.sh -O build.sh
bash build.sh --name myapp --version v1.2.3
```
  * Grab builds from the `build/` folder.

## Platforms

`linux-x64`, `linux-arm64`, `win-x64`, `osx-x64`, `osx-arm64`.

Build a subset by overriding the platform lists (empty = skip):

```bash
LINUX=linux-arm64 WIN= OSX= bash build.sh --name myapp --version v1.2.3
```

Downloaded NW.js archives are cached in `cache/` and verified against the
official `SHASUMS256.txt` of the selected NW.js version; failed downloads and
checksum mismatches abort the build and are not cached.

## Options

### -n, --name

App name

### -v, --version

App version

### -w, --nwversion

NWJS version (default `v0.121.0`)

### -p, --prefix

NWJS prefix

  * sdk-
  * ""
