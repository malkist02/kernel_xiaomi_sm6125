#!/bin/bash
ZIPNAME="Yoru-Ginkgo-$(TZ=Asia/Jakarta date +"%Y%m%d-%H%M").zip"

# ===== TELEGRAM CONFIG =====
BOT_TOKEN="8338188311:AAFgWEjptCCroGaaYd9oSLgGMNeu_D0pip0"
CHAT_ID="-1002001516627"
API_URL="https://api.telegram.org/bot${BOT_TOKEN}"

tg_msg() {
curl -s -X POST "${API_URL}/sendMessage" \
-d chat_id="${CHAT_ID}" \
-d text="$1" \
-d parse_mode=HTML > /dev/null
}

tg_file() {
curl -s -X POST "${API_URL}/sendDocument" \
-F chat_id="${CHAT_ID}" \
-F document=@"$1" \
-F caption="$2" > /dev/null
}

# ===== START NOTIF =====
tg_msg "🚀 <b>Kernel Build Started</b>
Device: <b>Redmi Note 8 (Ginkgo)</b>
Time: <code>$(date)</code>"

function compile() 
{
    source ~/.bashrc && source ~/.profile
    export LC_ALL=C && export USE_CCACHE=1
    ccache -M 100G
    export ARCH=arm64
    export KBUILD_BUILD_HOST=malkist01
    export KBUILD_BUILD_USER="guthub"
    export DEVICE="GINKGO"

    mkdir -p out

    make LLVM=1 O=out ARCH=arm64 LLVM_IAS=1 LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip READELF=llvm-readelf CROSS_COMPILE="aarch64-linux-gnu-" vendor/trinket-perf_defconfig vendor/xiaomi-trinket.config vendor/ksu.config vendor/ginkgo.config
    make -j$(nproc --all) LLVM=1 O=out ARCH=arm64 LLVM_IAS=1 \
        CROSS_COMPILE="aarch64-linux-gnu-" \
        CROSS_COMPILE_ARM32="arm-linux-gnueabi-" \
        HOSTLDFLAGS="-no-pie" \
        Image.gz CONFIG_NO_ERROR_ON_MISMATCH=y 2>&1 | tee error.log
}

function zupload()
{
    if ! [ -d "AnyKernel" ]; then
        git clone --depth=1 -b ginkgo https://github.com/malkist01/AnyKernel3.git AnyKernel
    fi
    cp out/arch/arm64/boot/Image.gz AnyKernel/
    cd AnyKernel
    zip -r9 4.14.357-$DEVICE.zip * -x .git .github README.md "*.zip"
    cd ..
}

# ===== CHECK RESULT =====
if [ -f "out/arch/arm64/boot/Image.gz" ] && [ -f "out/arch/arm64/boot/dtbo.img" ]; then
tg_msg "✅ <b>Build Success</b>
Zipping kernel..."

if [ -d "$AK3_DIR" ]; then
cp -r $AK3_DIR AnyKernel3
else
git clone -q -b ginkgo https://github.com/malkist01/AnyKernel3 || {
tg_msg "❌ Failed cloning AnyKernel3"
}
fi

cp out/arch/arm64/boot/Image.gz-dtb AnyKernel3
cp out/arch/arm64/boot/dtbo.img AnyKernel3

rm -rf *zip
cd AnyKernel3
git checkout main &> /dev/null
zip -r9 "../$ZIPNAME" * -x '*.git*' README.md *placeholder
cd ..

# ===== SEND ZIP =====
tg_file "$ZIPNAME" "📦 Kernel Build Finished
⏱ Time: $((SECONDS / 60))m $((SECONDS % 60))s"

rm -rf AnyKernel3
rm -rf out/arch/arm64/boot
else
tg_msg "❌ <b>Build Failed</b>
Check <code>log.txt</code>"
fi

tg_msg "🎉 <b>Done!</b>"

compile
zupload
