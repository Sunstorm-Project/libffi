#!/bin/sh
# libffi/test.sh — runs on the Solaris 7 VM after pkgadd of SSTffi.
# Exit 0 = pass; non-zero = fail.

set -e
SST_PREFIX="${SST_PREFIX:-/opt/sst}"

LIB=${SST_PREFIX}/lib/libffi.so
HEADER=${SST_PREFIX}/lib/libffi-*/include/ffi.h

[ -f "$LIB" ] || { echo "FAIL: $LIB not found"; exit 1; }
# The header lives in a version-suffixed dir, so glob via find
header_path=$(find ${SST_PREFIX}/lib -name ffi.h 2>/dev/null | head -1)
[ -n "$header_path" ] || { echo "FAIL: ffi.h not found under ${SST_PREFIX}/lib"; exit 1; }

file "$LIB" | grep -qi sparc \
    || { echo "FAIL: $LIB is not SPARC ELF"; exit 1; }

inspect() {
    if command -v nm >/dev/null 2>&1; then
        nm -D "$1" 2>/dev/null || nm "$1" 2>/dev/null
    elif [ -x ${SST_PREFIX}/bin/nm ]; then
        ${SST_PREFIX}/bin/nm "$1" 2>/dev/null
    else
        strings "$1"
    fi
}

# Core libffi entrypoints — if any are missing, glib/python3/ruby/
# pixman/etc. won't link.
for sym in ffi_call ffi_prep_cif ffi_closure_alloc ffi_closure_free; do
    if ! inspect "$LIB" | grep -q "$sym"; then
        echo "FAIL: libffi.so missing symbol $sym"
        exit 1
    fi
done

# ffi.h should declare ffi_cif at the very least.
grep -q "ffi_cif" "$header_path" \
    || { echo "FAIL: ffi.h does not declare ffi_cif"; exit 1; }

echo "PASS: libffi library + header smoke test"
