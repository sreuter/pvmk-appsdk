#!/usr/bin/env bash
#make_build.sh
#builds GNU Make for PVMK application SDK
#Bryan E. Topp <betopp@betopp.com> 2025

set -e

mkdir -p out/bin/$(uname -o)/$(uname -m)/

mkdir -p obj
cd obj
tar -xf ../src/make-4.4.1.tar.gz

mkdir -p make-build
cd make-build

OUTDIR=$(bash ../../src/realpath.sh ../..)/out
PLATDIR=${OUTDIR}/bin/$(uname -o)/$(uname -m)/

# On macOS, static linking is not supported
if [ "$(uname -s)" = "Darwin" ]; then
    ../make-4.4.1/configure CFLAGS="-std=c99 -D_cdecl=__cdecl" MAKEINFO="true" --prefix=${OUTDIR} --disable-nls --program-prefix=pvmk- --bindir=${PLATDIR} --libdir=${PLATDIR} --libexecdir=${PLATDIR} --includedir=${OUTDIR}/trash --mandir=${OUTDIR}/trash --infodir=${OUTDIR}/trash --docdir=${OUTDIR}/trash --without-guile
else
    ../make-4.4.1/configure CFLAGS="-std=c99 -D_cdecl=__cdecl" MAKEINFO="true" LDFLAGS="--static" --prefix=${OUTDIR} --disable-nls --program-prefix=pvmk- --bindir=${PLATDIR} --libdir=${PLATDIR} --libexecdir=${PLATDIR} --includedir=${OUTDIR}/trash --mandir=${OUTDIR}/trash --infodir=${OUTDIR}/trash --docdir=${OUTDIR}/trash --without-guile
fi 

MAKE=gmake
if [ "$(which ${MAKE})" == "" ]
then
        MAKE=make
fi

${MAKE}
${MAKE} install

