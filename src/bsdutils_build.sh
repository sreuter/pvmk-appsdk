#!/usr/bin/env bash
#bsdutils_build.sh
#Makes subset of BSD Utilities for PVMK application SDK
#Bryan E. Topp <betopp@betopp.com> 2025

set -x
set -e

mkdir -p obj/bsdutils
pushd obj/bsdutils

SRCDIR="../../src/bsdutils"

CC=gcc

CFLAGS+=" -I${SRCDIR}"
CFLAGS+=" -g -O2"
CFLAGS+=" -std=c11"
CFLAGS+=" -D_DEFAULT_SOURCE"

# On macOS, don't use -Werror or -Wno-clobbered (clang doesn't have that option)
if [ "$(uname -s)" != "Darwin" ]; then
	CFLAGS+=" -Werror"
	CFLAGS+=" -Wno-clobbered"
fi

OUTDIR=../../out
PLATDIR=${OUTDIR}/bin/$(uname -o)/$(uname -m)
mkdir -p ${PLATDIR}

SHARED=${SRCDIR}/shared/*.c



#Windows needs libs linked for regex
LIBS+=$(pkg-config regex --cflags --libs || true)

# On macOS, always link with iconv; on Linux check if needed
if [ "$(uname -s)" = "Darwin" ]; then
	LIBS+=" -liconv"
	STATIC_FLAG=""
else
	if [[ $(ldd $(which iconv) 2>/dev/null | grep iconv) ]]; then
		LIBS+=" -liconv"
	fi
	STATIC_FLAG="-static"
fi

${CC} ${CFLAGS} ${SHARED} ${SRCDIR}/rm/*.c       -o ${PLATDIR}/pvmk-rm       ${STATIC_FLAG} ${LIBS}
${CC} ${CFLAGS} ${SHARED} ${SRCDIR}/realpath/*.c -o ${PLATDIR}/pvmk-realpath ${STATIC_FLAG} ${LIBS}
${CC} ${CFLAGS} ${SHARED} ${SRCDIR}/mkdir/*.c    -o ${PLATDIR}/pvmk-mkdir    ${STATIC_FLAG} ${LIBS}
${CC} ${CFLAGS} ${SHARED} ${SRCDIR}/cp/*.c       -o ${PLATDIR}/pvmk-cp       ${STATIC_FLAG} ${LIBS}
${CC} ${CFLAGS} ${SHARED} ${SRCDIR}/date/*.c     -o ${PLATDIR}/pvmk-date     ${STATIC_FLAG} ${LIBS}
${CC} ${CFLAGS} ${SHARED} ${SRCDIR}/cat/*.c      -o ${PLATDIR}/pvmk-cat      ${STATIC_FLAG} ${LIBS}
${CC} ${CFLAGS} ${SHARED} ${SRCDIR}/find/*.c     -o ${PLATDIR}/pvmk-find     ${STATIC_FLAG} ${LIBS}


popd
