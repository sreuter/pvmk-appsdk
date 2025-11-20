#!/usr/bin/env bash
#picolibc_build.sh
#Builds picolibc for PVMK app SDK

set -e
set -x

mkdir -p obj
mkdir -p out
pushd obj
tar -xf ../src/picolibc-1.8.6.tar.xz

# Create cross-compiler config for armv5te-pvmk-eabi
# First, copy and rename the architecture
sed 's/arm-none-eabi/armv5te-pvmk-eabi/g' picolibc-1.8.6/scripts/cross-arm-none-eabi.txt > picolibc-1.8.6/scripts/cross-armv5te-pvmk-eabi.txt
# Then, fix the tool names to use pvmk- prefix (matching our GCC --program-prefix)
sed -i '' 's/armv5te-pvmk-eabi-/pvmk-/g' picolibc-1.8.6/scripts/cross-armv5te-pvmk-eabi.txt
# Add explicit linker specification after the 'strip' line
sed -i '' "/^strip = 'pvmk-strip'/a\\
ld = 'pvmk-ld'
" picolibc-1.8.6/scripts/cross-armv5te-pvmk-eabi.txt

popd

mkdir -p obj/picolibc-build
pushd obj/picolibc-build

OUTDIR=$(bash ../../src/realpath.sh ../../out)
PLATDIR=${OUTDIR}/bin/$(uname -o)/$(uname -m)

# Add GCC binaries to PATH so Meson can find pvmk-gcc
export PATH="${PLATDIR}:${PATH}"

# Create symlinks for tools without pvmk- prefix (GCC collect2 looks for these)
# Also need them in GCC's internal lib directory
GCCDIR="${PLATDIR}/gcc/armv5te-pvmk-eabi/15.1.0"
for tool in ld as ar nm ranlib strip objcopy objdump; do
    if [ -f "${PLATDIR}/pvmk-${tool}" ] && [ ! -f "${PLATDIR}/${tool}" ]; then
        ln -s "pvmk-${tool}" "${PLATDIR}/${tool}"
    fi
    # Also link in GCC's internal directory where collect2 looks
    # Use absolute path since relative path doesn't work from nested GCC lib dir
    if [ -f "${PLATDIR}/pvmk-${tool}" ] && [ ! -f "${GCCDIR}/${tool}" ]; then
        ln -s "${PLATDIR}/pvmk-${tool}" "${GCCDIR}/${tool}"
    fi
done

# Use armv5te-pvmk-eabi instead of arm-none-eabi (since we built GCC with --program-prefix=pvmk-)
# Add GCC's include directory for compiler headers like float.h, stddef.h, etc.
../picolibc-1.8.6/scripts/do-configure armv5te-pvmk-eabi -Dc_args=" -fno-short-enums -fsigned-char -isystem ${GCCDIR}/include-gcc " -Dnewlib-mb=true -Dnewlib-locale-info=true -Dthread-local-storage=false -Dmultilib=false -Dsemihost=false -Dtests=false -Dpicocrt=false -Dpicolib=false -Dposix-console=true -Dprefix=${OUTDIR} -Dspecsdir=${OUTDIR}/armv5te-pvmk-eabi/lib -Doptimization=2 -Dincludedir=${OUTDIR}/armv5te-pvmk-eabi/include -Dlibdir=${OUTDIR}/armv5te-pvmk-eabi/lib
ninja
ninja install
popd

