#!/bin/bash
# 京东云亚瑟 RE-SS-01 ImmortalWrt 一键重新编译脚本
# 用法: bash rebuild.sh [源码目录]
# 默认源码目录: /workspace/build/immortalwrt
# 前置: 普通用户执行（非 root），已装 git/curl/build-essential 等编译依赖

set -e

SRC_DIR="${1:-/workspace/build/immortalwrt}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO="https://github.com/VIKINGYFY/immortalwrt.git"
BRANCH="owrt"

# 编译必须用普通用户，拒绝 root
if [ "$(id -u)" = "0" ]; then
    echo "错误：请用普通用户执行（OpenWrt 禁止 root 编译）"
    echo "例如: sudo -u builder bash $0"
    exit 1
fi

echo "=========================================="
echo " 京东云亚瑟 RE-SS-01 ImmortalWrt 重编"
echo " 源码目录: $SRC_DIR"
echo "=========================================="

# 1. 拉取/更新源码
if [ -d "$SRC_DIR/.git" ]; then
    echo "[1/7] 源码已存在，更新 owrt 分支..."
    cd "$SRC_DIR"
    git checkout -q "$BRANCH"
    git pull -q origin "$BRANCH" || echo "  (pull 失败，用现有源码继续)"
else
    echo "[1/7] 首次编译，拉取 VIKINGYFY/immortalwrt ($BRANCH)..."
    mkdir -p "$(dirname "$SRC_DIR")"
    git clone -q -b "$BRANCH" "$REPO" "$SRC_DIR"
    cd "$SRC_DIR"
fi

# 2. 更新 feeds
echo "[2/7] 更新 feeds..."
./scripts/feeds update -a
./scripts/feeds install -a

# 3. 应用编译配置
echo "[3/7] 应用 .config（设备/插件/中文全在里面）..."
cp "$SCRIPT_DIR/config/.config" ./.config
cp "$SCRIPT_DIR/config/localmirrors" ./scripts/localmirrors

# 4. 应用构建修复补丁（下载 fallback / 源地址 / hash 跳过）
echo "[4/7] 应用构建修复补丁..."
git apply "$SCRIPT_DIR/patches/01-build-fixes.patch" || \
    echo "  (补丁可能已应用，跳过)"

# 5. CUPS Web 界面 + 默认中文
echo "[5/7] 开启 CUPS Web 管理 + 设置默认中文..."
sed -i 's/^WebInterface No/WebInterface Yes/' feeds/packages/utils/cups/files/etc/cups/cupsd.conf
mkdir -p files/etc/config
cp feeds/luci/modules/luci-base/root/etc/config/luci files/etc/config/luci
sed -i "s/option lang 'auto'/option lang 'zh_cn'/" files/etc/config/luci

# 6. 生成配置
echo "[6/7] make defconfig..."
make defconfig

# 7. 编译
echo "[7/7] 开始编译 make -j5 V=s ..."
echo "  日志: $SRC_DIR/../compile_rebuild.log"
make -j5 V=s 2>&1 | tee "$SRC_DIR/../compile_rebuild.log"

echo ""
echo "=========================================="
echo " 编译完成！固件在:"
echo " $SRC_DIR/bin/targets/qualcommax/ipq60xx/"
echo "=========================================="
ls -lh "$SRC_DIR"/bin/targets/qualcommax/ipq60xx/*factory.bin \
       "$SRC_DIR"/bin/targets/qualcommax/ipq60xx/*sysupgrade.bin \
       "$SRC_DIR"/bin/targets/qualcommax/ipq60xx/*initramfs-uImage.itb 2>/dev/null || true
echo ""
echo "校验: cd $SRC_DIR/bin/targets/qualcommax/ipq60xx && sha256sum -c sha256sums"
