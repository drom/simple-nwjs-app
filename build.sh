#!/bin/bash

set -e

NWVERSION="v0.121.0"
V="v1.0.0"
N="simpleapp"
PREFIX=""

# target platforms (override via environment, e.g. OSX="" bash build.sh)
LINUX="${LINUX-linux-x64 linux-arm64}"
WIN="${WIN-win-x64}"
OSX="${OSX-osx-x64 osx-arm64}"

# command line arguments
while [[ $# -gt 1 ]]
do
key="$1"

case $key in
  -n|--name)
  N="$2"
  shift
  ;;
  -p|--prefix)
  PREFIX="$2"
  shift
  ;;
  -w|--nwversion)
  NWVERSION="$2"
  shift
  ;;
  -v|--version)
  V="$2"
  shift
  ;;
  *)
  ;;
esac
shift
done

URL="https://dl.nwjs.io/"$NWVERSION
NWV=$PREFIX$NWVERSION

# download $1 to $2 (cached); never keep partial or failed (HTTP error) downloads
urlget() {
  if ! [ -f "$2" ]; then
    rm -f "$2.part"
    if hash curl 2>/dev/null; then
      curl -fL "$1" -o "$2.part" || { rm -f "$2.part"; echo "download failed: $1"; exit 1; }
    elif hash wget 2>/dev/null; then
      wget "$1" -O "$2.part" || { rm -f "$2.part"; echo "download failed: $1"; exit 1; }
    else
      echo "wget or curl must be installed."
      exit 1
    fi
    mv "$2.part" "$2"
  fi
}

# verify cache/$1 against the official NW.js SHASUMS256.txt
sha256() {
  if hash sha256sum 2>/dev/null; then
    sha256sum "$1" | cut -d ' ' -f 1
  else
    shasum -a 256 "$1" | cut -d ' ' -f 1
  fi
}

verify() {
  local expected actual
  expected=$(grep " $1\$" cache/SHASUMS256-$NWV.txt | cut -d ' ' -f 1)
  if [ -z "$expected" ]; then
    echo "no checksum for $1 in SHASUMS256.txt"
    exit 1
  fi
  actual=$(sha256 cache/"$1")
  if [ "$expected" != "$actual" ]; then
    echo "checksum mismatch for $1 (expected $expected, got $actual); removing it"
    rm -f cache/"$1"
    exit 1
  fi
}

mkdir -p build

rm -rf build/*

# make app
pushd src && zip -r ../build/"$N"-$V.nw * && popd

mkdir -p cache
rm -rf cache/*/*

urlget $URL/SHASUMS256.txt cache/SHASUMS256-$NWV.txt

# get, verify and unpack NWJS packages
for P in $LINUX
do
  urlget $URL/nwjs-$NWV-$P.tar.gz cache/nwjs-$NWV-$P.tar.gz
  verify nwjs-$NWV-$P.tar.gz
  tar -xvf cache/nwjs-$NWV-$P.tar.gz -C cache
done

for P in $WIN $OSX
do
  urlget $URL/nwjs-$NWV-$P.zip cache/nwjs-$NWV-$P.zip
  verify nwjs-$NWV-$P.zip
  unzip -d cache/ -o cache/nwjs-$NWV-$P.zip
done

# clean cache
for P in $LINUX $WIN $OSX
do
  mkdir -p cache/"$N"-$V-$P
  rm -rf cache/"$N"-$V-$P/*
  cp -R cache/nwjs-$NWV-$P/* cache/"$N"-$V-$P
done

# pack APP packages
for P in $LINUX
do
  cat cache/"$N"-$V-$P/nw build/"$N"-$V.nw > cache/"$N"-$V-$P/"$N"
  chmod +x cache/"$N"-$V-$P/"$N"
  rm  cache/"$N"-$V-$P/nw
  pushd cache && tar -cvzf ../build/"$N"-$V-$P.tar.gz "$N"-$V-$P/* && popd
done

for P in $WIN
do
  cat cache/"$N"-$V-$P/nw.exe build/"$N"-$V.nw > cache/"$N"-$V-$P/"$N".exe
  rm  cache/"$N"-$V-$P/nw.exe
  pushd cache && zip -r ../build/"$N"-$V-$P.zip "$N"-$V-$P/* && popd
done

for P in $OSX
do
  cp build/"$N"-$V.nw cache/"$N"-$V-$P/nwjs.app/Contents/Resources/app.nw
  mv cache/"$N"-$V-$P/nwjs.app cache/"$N"-$V-$P/"$N".app
  pushd cache && zip -r --symlinks ../build/"$N"-$V-$P.zip "$N"-$V-$P/* && popd
done

echo "cache area:"
ls -l cache

echo "build area:"
ls -l build
