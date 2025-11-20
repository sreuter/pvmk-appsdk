#!/usr/bin/env bash
#binutils_build.sh
#builds GNU BinUtils for PVMK application SDK
#Bryan E. Topp <betopp@betopp.com> 2025

set -e

mkdir -p out/bin/$(uname -o)/$(uname -m)/

mkdir -p obj
cd obj
tar -xf ../src/binutils-2.44.tar.xz

# On macOS, patch zlib's zutil.h to not redefine fdopen
if [ "$(uname -s)" = "Darwin" ]; then
    # Delete all lines that define fdopen as a macro (to avoid conflicts with macOS system headers)
    sed -i '' '/^#.*define fdopen/d' binutils-2.44/zlib/zutil.h
fi

mkdir -p binutils-build
cd binutils-build

OUTDIR=$(bash ../../src/realpath.sh ../..)/out
PLATDIR=${OUTDIR}/bin/$(uname -o)/$(uname -m)/

# On macOS, static linking is not supported
if [ "$(uname -s)" = "Darwin" ]; then
    ../binutils-2.44/configure MAKEINFO="true" --prefix=${OUTDIR} --target=armv5te-pvmk-eabi --disable-nls --with-sysroot --program-prefix=pvmk- --bindir=${PLATDIR} --libdir=${PLATDIR} --libexecdir=${PLATDIR} --mandir=${OUTDIR}/trash --infodir=${OUTDIR}/trash --docdir=${OUTDIR}/trash
else
    ../binutils-2.44/configure MAKEINFO="true" LDFLAGS="--static" --prefix=${OUTDIR} --target=armv5te-pvmk-eabi --disable-nls --with-sysroot --program-prefix=pvmk- --bindir=${PLATDIR} --libdir=${PLATDIR} --libexecdir=${PLATDIR} --mandir=${OUTDIR}/trash --infodir=${OUTDIR}/trash --docdir=${OUTDIR}/trash --disable-host-shared  --enable-host-static --enable-static --disable-shared
fi 


MAKE=gmake
if [ "$(which ${MAKE})" == "" ]
then
        MAKE=make
fi

${MAKE}
${MAKE} install

