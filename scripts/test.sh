#!/bin/sh
set -eu

cd "$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

if [ "$(uname -s)" = Darwin ]; then
    developer_dir="$(xcode-select --print-path)"
    case "$developer_dir" in
        */CommandLineTools)
            # Some CLT releases omit these Swift Testing search paths. Pass
            # them to SwiftPM so both the tests and generated runner use them.
            frameworks="$developer_dir/Library/Developer/Frameworks"
            libraries="$developer_dir/Library/Developer/usr/lib"
            exec swift test \
                -Xswiftc -F -Xswiftc "$frameworks" \
                -Xlinker "-F$frameworks" \
                -Xlinker -rpath -Xlinker "$frameworks" \
                -Xlinker -rpath -Xlinker "$libraries" \
                "$@"
            ;;
    esac
fi

exec swift test "$@"
