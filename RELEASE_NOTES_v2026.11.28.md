# 京东云亚瑟 RE-SS-01 · ImmortalWrt 固件 · v2026.11.28

基于 `VIKINGYFY/immortalwrt` 的 `owrt` 分支自编译，面向**京东云亚瑟**（JDCloud RE-SS-01 / AX3000Pro，Qualcomm IPQ6000，eMMC，512MB RAM，USB 3.0）。

> 本仓库原托管在 Gitee，因 Gitee 不支持 Release 附件，固件此前只能放在仓库 `firmware/` 目录；迁到 GitHub 后正式以 Release 形式发布。内容与 Gitee 仓库 `firmware/` 下的同名文件完全一致，可直接用 `sha256sums` 校验。

## 固件特性

| 项目 | 内容 |
|---|---|
| 源码 | `VIKINGYFY/immortalwrt`，分支 `owrt` |
| 平台 | qualcommax / ipq60xx |
| 设备 | `jdcloud_re-ss-01` |
| 内核 | **Linux 6.18.60** |
| 文件系统 | SquashFS |
| 默认主题 | **Argon**（`luci-theme-argon 3.1.4-r20261113`） |
| 语言 | 简体中文（内嵌 15 个 zh-cn 语言包） |
| 加速 | NSS / PPE（`nss-firmware-ipq60xx`、`kmod-nss-wifi-drv`、`qca-ppe-qos`） |
| 包总数 | 289 |

## 内置插件

| 类别 | 插件 |
|---|---|
| 打印 | **CUPS** `2.3.3-r2` + `cups-client`，Web 界面 `http://路由器IP:631`（Raw Queue 方式，客户机端渲染） |
| DNS 分流 | `smartdns 48.4-r1` + `luci-app-smartdns` |
| 流量监控 | `nlbwmon 2025.06.02` + `luci-app-nlbwmon` |
| 限速 | `luci-app-eqos` |
| 定时重启 | `luci-app-autoreboot` |
| 文件管理 | `luci-app-filemanager` |
| IP-MAC 绑定 | `luci-app-arpbind` |
| 网页终端 | `ttyd 1.7.7-r1` + `luci-app-ttyd` |
| UPnP | `miniupnpd-nftables 2.3.11-r1` + `luci-app-upnp` |
| PPE QoS | `luci-app-qca-ppe-qos` |
| Fullcone NAT | `luci-app-fullconenat-sonic` |
| 路由器工具 | `luci-app-router-tool` |
| 软件包管理 | `luci-app-package-manager` |
| 防火墙 | `firewall4` + `luci-app-firewall` |

完整 289 包清单见仓库 `docs/插件清单.md`。

## 三个文件怎么选

| 文件 | 用途 |
|---|---|
| `...-squashfs-factory.bin`（23 MB） | **首次刷机**：原厂固件，或第三方 U-Boot 的 Web 直刷页面 |
| `...-squashfs-sysupgrade.bin`（22 MB） | **升级**：设备已在跑 ImmortalWrt/OpenWrt，网页 `系统 → 备份升级` 或 `sysupgrade` 命令 |
| `...-initramfs-uImage.itb`（23 MB） | **救砖 / TFTP 引导**：跑在内存里的临时系统，不写 flash，进去后再刷 sysupgrade |

## 校验

```
dc9c19697139c820a49e684a5f86aa6bfa20a784f9830e4489ad7191ea2a8851  ...-squashfs-factory.bin
6bf47f0341971741e6132eaae40f3dfffffad4271931fd74c8884c7578dbc367  ...-squashfs-sysupgrade.bin
723977da493d00bd59d471a83fdb8460fa8c6872408f3034e7077bfa91f138c7  ...-initramfs-uImage.itb
```

download 后 `sha256sum -c sha256sums` 即可。

## 复现构建

仓库里带完整复现材料：`config/.config`、`patches/`、`sha256sums`。步骤见 `README.md`，核心是：

```sh
git clone -b owrt https://github.com/VIKINGYFY/immortalwrt.git
cd immortalwrt && ./scripts/feeds update -a && ./scripts/feeds install -a
cp <本仓库>/config/.config ./
make defconfig && make -j$(nproc)
```

## 注意

- **只适用于亚瑟 RE-SS-01**，刷进太乙 ER1、雅典娜、红米 AX5 会变砖
- 默认 IP 按 ImmortalWrt 上游配置，首次进后台请确认地址
- CUPS 为 Raw Queue 模式，打印机驱动在客户机侧（Windows/macOS）安装，路由器只做转发
