PKG_CODE="SSTlibfi"
VERSION="3.5.2"
URL="https://github.com/libffi/libffi/releases/download/v3.5.2/libffi-3.5.2.tar.gz"
SHA256="f3a3082a23b37c293a4fcd1053147b371f2ff91fa7ea1b2a52e335676bac82dc"

build_libffi() {
    banner "Building: libffi ${VERSION}"
    local dest="${STAGING}/libffi"
    rm -rf "$dest" "${WORK}/libffi-${VERSION}"

    download "${URL}" "${SOURCES}/libffi-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/libffi-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/libffi-${VERSION}.tar.gz"

    std_cross_build libffi "${WORK}/libffi-${VERSION}" "$dest" \
        --disable-static \
        --disable-multi-os-directory

    # Stage headers and libs for downstream (Python needs libffi)
    cp -rP "${dest}${PREFIX}/lib"/libffi.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${dest}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${dest}${PREFIX}/lib/pkgconfig"/libffi.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/libffi"
}
