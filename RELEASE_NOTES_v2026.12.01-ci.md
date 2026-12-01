# 亚瑟 RE-SS-01 ImmortalWrt · GitHub Actions 实测构建（v2026.12.01-ci）

这一版不是从 Gitee 搬过来的现成固件，而是**用本仓库里的 `config/.config` + `patches/` 在本仓库 CI 上从头编出来的**——用来证明这套复现材料在今天的上游上依然有效。

- CI Run：[`actions/runs/46592922073`](https://github.com/liucheif/jdcloud-arthur-immortalwrt/actions/runs/46592922073)（`success`，4 vCPU / 16 GB，约 50 分钟）
- 上游：`VIKINGYFY/immortalwrt`，分支 `owrt`，内核 **6.18.60**
- 设备：`jdcloud_re-ss-01`（京东云亚瑟 / AX3000Pro，IPQ6000）

## 与 v2026.11.28 的关系

**功能完全等价，只是重新编了一次。**

| 对比项 | v2026.11.28（原作者编） | 本版（CI 实测编） |
|---|---|---|
| 包总数 | 289 | **289** |
| `cups` | 2.3.3-r2 | 2.3.3-r2 |
| `smartdns` | 48.4-r1 | 48.4-r1 |
| `luci-theme-argon` | 3.1.4-r20261113 | 3.1.4-r20261113 |
| `luci-app-smartdns` | 1.2025.47.2-r1 | 1.2025.47.2-r1 |
| `luci-app-router-tool` | 20261127-r6 | 20261127-r6 |
| `nss-firmware-ipq60xx` | 2025.05.01-r1 | 2025.05.01-r1 |
| 二进制 SHA256 | 不同 | 不同（正常） |

**哈希不同不代表编错**：OpenWrt 会把构建时间写进 `version.buildinfo` / `config.buildinfo`，同一份配置两次编译必然得到不同二进制。判断是否编对，看包数量和版本号——这两项 100% 吻合。

## 三个文件怎么用

| 文件 | 大小 | 用途 |
|---|---|---|
| `...-squashfs-factory.bin` | 22.1 MB | 首次刷机 / 第三方 U-Boot Web 直刷 |
| `...-squashfs-sysupgrade.bin` | 21.9 MB | 已在 ImmortalWrt 上的增量升级（保留配置） |
| `...-initramfs-uImage.itb` | 22.3 MB | 内存系统，救砖 / TFTP 引导，不写 flash |

`squashfs-factory.bin` 与 `squashfs-sysupgrade.bin` 是两个不同的镜像，别混用：已经在跑 OpenWrt 就刷 sysupgrade，原厂系统才用 factory。

## 固件特性（与原版一致）

- 默认 **Argon** 主题，简体中文（15 个 zh-cn 语言包）
- **NSS / PPE 硬件加速**（nss-firmware-ipq60xx、kmod-nss-wifi-drv、qca-ppe-qos）
- **CUPS** 2.3.3 + cups-client，Web 界面已开（`http://路由器IP:631`），Raw Queue 方式，驱动装在客户机
- **SmartDNS** 48.4 + LuCI
- nlbwmon 流量监控、eqos 限速、autoreboot 定时重启、filemanager、arpbind、ttyd、UPnP（miniupnpd-nftables）、fullconenat-sonic、router-tool、package-manager、firewall4

完整 289 包清单见本资产里的 `...-jdcloud_re-ss-01.manifest`。

## 校验

```
f7d255f5759ec608fcaf176440362fed3b55f8def6ec516fd7cda2e52b47575e  ...-squashfs-factory.bin
561be55e3c88046dd565b2d985527ce9f2471cf2a2bfa42bdf254a546ffa932a  ...-squashfs-sysupgrade.bin
c0bf084a92811259432ed2cca73b334a69cc8b25a53016da7d4171aea45df0bf  ...-initramfs-uImage.itb
```

```sh
sha256sum -c sha256sums
```

## 自己复现

仓库已带 CI（`.github/workflows/build.yml`），改 `config/` 或 `patches/` 后 push 即自动重编，产物上传为 artifact（保留 14 天）。

本地手工复现（需要 ≥8 GB 内存）：

```sh
git clone -b owrt https://github.com/VIKINGYFY/immortalwrt.git && cd immortalwrt
./scripts/feeds update -a && ./scripts/feeds install -a
cp <本仓库>/config/.config ./ && cp <本仓库>/config/localmirrors scripts/localmirrors
git apply <本仓库>/patches/01-build-fixes.patch
sed -i 's/^WebInterface No/WebInterface Yes/' feeds/packages/utils/cups/files/etc/cups/cupsd.conf
mkdir -p files/etc/config && cp feeds/luci/modules/luci-base/root/etc/config/luci files/etc/config/luci
sed -i "s/option lang 'auto'/option lang 'zh_cn'/" files/etc/config/luci
make defconfig && make -j$(( $(nproc) + 1 ))
```

⚠️ **`feeds install -a` 不能省**。只跑 `update` 不跑 `install`，kconfig 里所有 `luci-*`、`cups` 类包会静默消失（实测从 318 个掉到 233 个），编出来的固件会没有 LuCI。

## 注意

- **只适用于亚瑟 RE-SS-01**，刷进太乙 ER1、雅典娜、红米 AX5 会变砖
- 作者原话「固件在沙箱环境编译，未做真机验证」同样适用本版——CI 只证明能编、包齐全，实际稳定性需自行测试
- 刷机前备份 eMMC 与 `0:ART` 分区
