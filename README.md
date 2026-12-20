# 京东云亚瑟 RE-SS-01 · ImmortalWrt 自编译固件库

基于 [VIKINGYFY/immortalwrt](https://github.com/VIKINGYFY/immortalwrt) `owrt` 分支自编译，面向京东云亚瑟（JDCloud RE-SS-01 / AX3000Pro，Qualcomm IPQ6000 / eMMC / 512MB / USB3.0）。完整简体中文、NSS/PPE 硬件加速、CUPS 打印服务。

> **本仓库按日期收录全部历史固件版本**，每个版本一个目录，含三个镜像 + 校验值 + 版本说明。源码不入库（完整源码约 21GB），只提供「可复现这份固件」所需的最小配置集：`.config`、feeds 源、构建补丁、一键脚本和文档。

## 固件版本时间线

| 版本 | 日期 | 包数 | 体积 | 主要变化 | 状态 |
|---|---|---|---|---|---|
| [v2026.11.28](firmware/v2026.11.28/) | 2026-11-28 | 289 | 约 22MB | 首发：Argon 默认、完整中文、CUPS/SmartDNS、NSS/PPE | 历史留存 |
| [v2026.12.01-ci](firmware/v2026.12.01-ci/) | 2026-12-01 | 289 | 约 22MB | CI 从头重编，验证复现材料；功能与首发版等价 | 历史留存 |
| [**v2026.12.20-nikki**](firmware/v2026.12.20-nikki/) | 2026-12-20 | 306 | 约 46MB | **新增 Nikki 透明代理 + mihomo-meta，中文包 15→16** | **当前推荐** |

下载最新版：[GitHub Release v2026.12.20-nikki](https://github.com/liucheif/jdcloud-arthur-immortalwrt/releases/tag/v2026.12.20-nikki)

## 三个镜像怎么用（每个版本目录都有）

| 文件后缀 | 用途 |
|---|---|
| `...-squashfs-factory.bin` | 首次刷机 / 第三方 U-Boot Web 直刷 |
| `...-squashfs-sysupgrade.bin` | 已在 ImmortalWrt 上增量升级（保留配置） |
| `...-initramfs-uImage.itb` | 内存系统，救砖 / TFTP 引导，不写 flash |

`factory` 与 `sysupgrade` 是两个不同的镜像，别混用：已在跑 OpenWrt 就刷 sysupgrade，原厂系统才用 factory。

每个版本目录的 `sha256sums` 可校验：`cd firmware/<版本> && sha256sum -c sha256sums`。

## 固件特性（最新版 v2026.12.20-nikki）

| 项目 | 内容 |
|---|---|
| 源码 | VIKINGYFY/immortalwrt `owrt` 分支 |
| 目标 | qualcommax / ipq60xx，设备 `jdcloud_re-ss-01` |
| 内核 | Linux 6.18.60 |
| 文件系统 | SquashFS |
| 主题 | Argon（默认） |
| 语言 | 简体中文（默认，16 个 zh-cn 语言包） |
| 加速 | NSS / PPE（nss-firmware-ipq60xx、kmod-nss-wifi-drv、qca-ppe-qos） |
| 包总数 | 306 |

主要插件：

- **代理（新增）** Nikki + mihomo-meta 1.19.35 + 中文界面（服务 → Nikki，需自行订阅节点）
- **打印** CUPS 2.3.3 + cups-client（Web 界面 `http://路由器IP:631`，Raw Queue 方式）
- **DNS** SmartDNS 48.4 + LuCI
- **监控/管理** nlbwmon、eqos 限速、autoreboot、filemanager、arpbind、ttyd、UPnP、package-manager、router-tool
- **网络** fullconenat-sonic、firewall4、miniupnpd-nftables

完整 306 包清单见 [`docs/插件清单.md`](docs/插件清单.md) 和最新版目录的 `.manifest`。

## 刷机要点

1. **备份**：eMMC 全盘 + GPT 前 34 扇区 + `0:ART` 分区
2. 首次刷机用 `factory.bin`（第三方 U-Boot Web 直刷）；已有 ImmortalWrt 用 `sysupgrade.bin`
3. 原厂固件 ≥ 4.3.0.r4211 时，U-Boot 中断密码 `jdmt018R`
4. 别混刷雅典娜/太乙固件，别刷 1GB 魔改机版本
5. 46MB 固件原厂 GPT 的 rootfs（约 60MB）仍能装下

CUPS 打印（兄弟 2240D 等 GDI 机）：浏览器访问 `http://路由器IP:631` → Administration → Add Printer → 选 **Raw → Raw Queue**，电脑端装官方驱动指向该地址，关闭双向通信更稳。

更多见 [`docs/刷机与配置说明.md`](docs/刷机与配置说明.md)。

## 从源码复现构建

本仓库提供一键脚本 `rebuild.sh`，把拉取源码 → 更新 feeds → 应用配置和补丁 → 开启 CUPS Web + 默认中文 → `make defconfig` → `make -j5 V=s` 打包成一条命令：

```bash
# 普通用户执行（OpenWrt 禁止 root 编译）
sudo -u builder bash rebuild.sh
```

脚本会自动更新 Nikki feed（`config/feeds.conf.default`），编译产物在 `bin/targets/qualcommax/ipq60xx/`。更细的手动步骤与 Nikki 踩坑见：

- [`docs/Nikki-编译说明.md`](docs/Nikki-编译说明.md) — Nikki 添加源、勾选包、Go 引导链踩坑
- [`docs/插件清单.md`](docs/插件清单.md) — 完整 306 包清单

> 首次编译需安装依赖：build-essential libncurses-dev gawk git gettext libssl-dev xsltproc wget unzip python3 等。

## 目录结构

```
.
├── README.md                   # 本说明（版本时间线）
├── firmware/                   # 全部历史固件，按日期分版本
│   ├── v2026.11.28/            # 首发版（289 包 / 22MB）
│   │   ├── *-factory.bin
│   │   ├── *-sysupgrade.bin
│   │   ├── *-initramfs-uImage.itb
│   │   ├── sha256sums
│   │   └── 版本说明.md
│   ├── v2026.12.01-ci/         # CI 重编版（289 包 / 22MB）
│   └── v2026.12.20-nikki/      # 最新版（306 包 / 46MB，含 manifest）
├── config/                     # .config / feeds.conf.default / localmirrors
├── patches/                    # 01-build-fixes.patch
├── docs/                       # 刷机说明 / 插件清单 / Nikki 编译说明 / 恩山分享帖
├── rebuild.sh                  # 一键重编脚本
└── .gitignore
```

## 相关链接

- GitHub：<https://github.com/liucheif/jdcloud-arthur-immortalwrt>
- Gitee：<https://gitee.com/liusiyuimp/jdcloud-arthur-immortalwrt>
- 最新版 Release：<https://github.com/liucheif/jdcloud-arthur-immortalwrt/releases/tag/v2026.12.20-nikki>

## 免责声明

- 固件在沙箱环境编译，**未做真机验证**，仅保证编译、文件完整性、机型、插件、中文层面正确，实际使用请自测
- 刷机有风险，请务必备份后再动手，出问题自行负责
- 源码版权归 VIKINGYFY/immortalwrt 及上游 OpenWrt/ImmortalWrt 社区所有，本仓库仅分享编译配置、固件与经验
