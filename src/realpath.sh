#!/usr/bin/env bash
# realpath.sh - Cross-platform realpath implementation
# Provides readlink -f functionality on macOS and Linux

if [ "$(uname -s)" = "Darwin" ]; then
    # macOS doesn't have readlink -f, use Python as a fallback
    if [ -z "$1" ]; then
        pwd
    else
        python3 -c "import os,sys; print(os.path.realpath(sys.argv[1]))" "$1"
    fi
else
    # Linux has readlink -f
    readlink -f "$1"
fi
