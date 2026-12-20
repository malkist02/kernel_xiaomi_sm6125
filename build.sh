#!/bin/bash
curl -L "https://github.com/sidex15/android_kernel_lge_sm8150/commit/c066052146868c9dac041d8455c4701a0262ad56" -o c066052146868c9dac041d8455c4701a0262ad56.patch
curl -L "https://github.com/sidex15/android_kernel_lge_sm8150/commit/bb2f164bc19795ef704f17c82f04885d44421418" -o bb2f164bc19795ef704f17c82f04885d44421418.patch

function compile() 
{
    source ~/.bashrc && source ~/.profile
    export LC_ALL=C && export USE_CCACHE=1
    ccache -M 100G
    export ARCH=arm64
    export LD=ld.lld
    export LLVM_AR=llvm-ar
    export LLVM_NM=llvm-nm
    export LLVM_OBJCOPY=llvm-objcopy
    export LLVM_OBJDUMP=llvm-objdump
    export LLVM_RANLIB=llvm-ranlib
    export LTO_CACHE_DIR="$PWD/out/lto-cache"
    mkdir -p "$LTO_CACHE_DIR"
    export LDFLAGS="-Wl,--O2 -Wl,--icf=all -Wl,--no-keep-memory
    -Wl,--plugin-opt=cache-dir=$LTO_CACHE_DIR
    -Wl,--plugin-opt=cache-policy=cache"

    mkdir -p out

    make LLVM=1 O=out ARCH=arm64 LLVM_IAS=1 LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip READELF=llvm-readelf CROSS_COMPILE="aarch64-linux-gnu-" vendor/trinket-perf_defconfig vendor/xiaomi-trinket.config vendor/ksu.config vendor/ginkgo.config
    make -j$(nproc --all) LLVM=1 O=out ARCH=arm64 LLVM_IAS=1 \
        CROSS_COMPILE="aarch64-linux-gnu-" \
        CROSS_COMPILE_ARM32="arm-linux-gnueabi-" \
        HOSTLDFLAGS="-no-pie" \
        Image.gz CONFIG_NO_ERROR_ON_MISMATCH=y 2>&1 | tee error.log
}

compile
