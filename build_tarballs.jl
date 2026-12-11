
using BinaryBuilder
using Pkg

# ============================================================
# 1. Информация о нативной библиотеке
# ============================================================

name = "libwebsockets"
version = v"5.1.0"

# ============================================================
# 2. Исходный код libwebsockets
# ============================================================

sources = [
    GitSource(
        "https://github.com/warmcat/libwebsockets.git",
        "5f39aa483715b813f4d85a692fcb361b5d8d0c1b"
    ),
]

# ============================================================
# 3. Скрипт сборки через CMake
# ============================================================
script = raw"""
cd ${WORKSPACE}/srcdir/libwebsockets

cmake -S . -B build \
    -DCMAKE_INSTALL_PREFIX=${prefix} \
    -DCMAKE_TOOLCHAIN_FILE=${CMAKE_TARGET_TOOLCHAIN} \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_C_STANDARD=99 \
    -DCMAKE_C_STANDARD_REQUIRED=ON \
    -DDISABLE_WERROR=ON \
    -DOPENSSL_ROOT_DIR=${prefix} \
    -DLWS_WITH_SHARED=ON \
    -DLWS_WITH_STATIC=OFF \
    -DLWS_WITHOUT_TESTAPPS=ON \
    -DLWS_LINK_TESTAPPS_DYNAMIC=ON \
    -DLWS_WITH_MINIMAL_EXAMPLES=OFF \
    -DLWS_WITH_SSL=ON \
    -DLWS_WITH_HTTP2=ON \
    -DLWS_WITH_HTTP3=OFF \
    -DLWS_WITH_LIBUV=ON \
    -DLWS_WITH_EVLIB_PLUGINS=OFF \
    -DLWS_WITH_ZLIB=ON \
    -DLWS_WITH_ACCESS_LOG=ON \
    -DLWS_WITHOUT_EXTENSIONS=OFF \
    -DLWS_WITH_SOCKS5=ON \
    -DLWS_IPV6=ON

cmake --build build --parallel ${nproc}
cmake --install build

mkdir -p ${prefix}/share/libwebsockets-build-info
cp build/CMakeCache.txt \
   ${prefix}/share/libwebsockets-build-info/CMakeCache.txt

echo "=== Built libwebsockets files ==="
find ${prefix}/lib -name '*websockets*' -print
"""

# ============================================================
# 4. Целевые платформы
# ============================================================

# Первый этап: Ubuntu / Linux x86_64.
# Windows добавим после успешной Linux-сборки.

platforms = [
    Platform("x86_64", "linux"),
]

# ============================================================
# 5. Бинарные продукты
# ============================================================

products = [
    LibraryProduct(
        "libwebsockets",
        :libwebsockets
    ),
]

# ============================================================
# 6. Зависимости нативной библиотеки
# ============================================================

dependencies = [
    Dependency("OpenSSL_jll"),
    Dependency("Zlib_jll"),
    Dependency("LibUV_jll"),
]

# ============================================================
# 7. Запуск BinaryBuilder
# ============================================================

build_tarballs(
    ARGS,
    name,
    version,
    sources,
    script,
    platforms,
    products,
    dependencies;
    julia_compat = "1.10",
    preferred_gcc_version = v"8"
)
