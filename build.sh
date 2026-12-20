#!/bin/bash

curl https://github.com/sidex15/android_kernel_lge_sm8150/commit/c066052146868c9dac041d8455c4701a0262ad56.patch
patch -p1 < c066052146868c9dac041d8455c4701a0262ad56.patch

function compile() 
{
    source ~/.bashrc && source ~/.profile
    export LC_ALL=C && export USE_CCACHE=1
    ccache -M 100G
    export ARCH=arm64

    mkdir -p out

    make LLVM=1 O=out ARCH=arm64 LLVM_IAS=1 LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip READELF=llvm-readelf CROSS_COMPILE="aarch64-linux-gnu-" vendor/trinket-perf_defconfig vendor/xiaomi-trinket.config vendor/ksu.config vendor/ginkgo.config
    make -j$(nproc --all) LLVM=1 O=out ARCH=arm64 LLVM_IAS=1 \
        CROSS_COMPILE="aarch64-linux-gnu-" \
        CROSS_COMPILE_ARM32="arm-linux-gnueabi-" \
        HOSTLDFLAGS="-no-pie" \
        Image.gz CONFIG_NO_ERROR_ON_MISMATCH=y 2>&1 | tee error.log
}

compile
