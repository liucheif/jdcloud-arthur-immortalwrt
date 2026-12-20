# 京东云亚瑟 RE-SS-01 · ImmortalWrt 自编译固件

基于 [VIKINGYFY/immortalwrt](https://github.com/VIKINGYFY/immortalwrt) `owrt` 分支自编译的固件，面向京东云亚瑟（JDCloud RE-SS-01，Qualcomm IPQ6000 / eMMC / 512MB / USB3.0）。完整简体中文、NSS/PPE 硬件加速，内置 CUPS 打印服务与 Nikki 透明代理（mihomo 内核）。

> 本仓库**不含 15GB 的编译中间产物**（build_dir/staging_dir），只提供「可复现这份固件」所需的最小配置集：`.config`、源配置、构建补丁和文档。固件二进制直接放在 `firmware/` 目录，方便各平台直接下载。

## 固件特性

| 项目 | 内容 |
|---|---|
| 源码 | VIKINGYFY/immortalwrt `owrt` 分支 |
| 目标平台 | qualcommax / ipq60xx |
| 设备 | jdcloud_re-ss-01 |
| 内核 | Linux 6.18.60 |
| 文件系统 | SquashFS |
| 主题 | Argon（默认） |
| 语言 | 简体中文（默认，内嵌 16 个 zh-cn 语言包） |
| 加速 | NSS / PPE（nss-firmware-ipq60xx、kmod-nss-wifi-drv、qca-ppe-qos） |
| 代理 | Nikki + mihomo-meta（内置中文界面） |

主要插件：

- **打印** CUPS + cups-client（Web 界面 `http://路由器IP:631`）
- **DNS** SmartDNS + LuCI
- **代理** Nikki（luci-app-nikki + nikki + mihomo-meta，含中文界面，透明代理）
- **监控/管理** nlbwmon、eqos 限速、autoreboot 定时重启、filemanager、arpbind、ttyd、UPnP、package-manager、router-tool
- **网络** fullconenat-sonic、firewall4、miniupnpd-nftables
- 完整插件与软件包清单见 [`docs/插件清单.md`](docs/插件清单.md)（共 306 个包）

> 固件体积约 46MB（加入 Nikki 后，主要来自 mihomo-meta 这个 Go 二进制，单文件约 54MB）。如需了解体积构成与编译踩坑，见 [`docs/Nikki-编译说明.md`](docs/Nikki-编译说明.md)。

## 下载固件

到本仓库 **`firmware/` 目录**下载三个镜像（也可用仓库右上 Release 页查看版本说明）：

| 文件 | 用途 |
|---|---|
| `...-squashfs-factory.bin` | 首次刷机 / 第三方 U-Boot Web 直刷 |
| `...-squashfs-sysupgrade.bin` | 已在 ImmortalWrt 上时增量升级 |
| `...-initramfs-uImage.itb` | 内存系统，救砖 / TFTP 引导 |

SHA256 校验值见 `sha256sums`，与编译产物 `profiles.json` 登记值一致。

## 从源码复现构建

### 1. 拉取上游源码

```bash
git clone -b owrt https://github.com/VIKINGYFY/immortalwrt.git
cd immortalwrt
```

### 2. 更新 feeds

```bash
./scripts/feeds update -a
./scripts/feeds install -a
```

### 3. 应用本仓库配置

```bash
# 编译配置
cp /path/to/this-repo/config/.config ./.config

# 加速源（解决部分包下载慢/超时）
cp /path/to/this-repo/config/localmirrors ./scripts/localmirrors

# 构建修复补丁（下载 fallback、源地址、hash 跳过）
git apply /path/to/this-repo/patches/01-build-fixes.patch
```

> 补丁说明：
> - `scripts/download.pl`：curl 增加低速超时 fallback，卡住时自动切换镜像
> - `tools/firmware-utils/Makefile`、`tools/mkimage/Makefile`：改用 GitHub 源并跳过 mirror hash（原官方源在国内不可达/校验失败）
> - `scripts/localmirrors`：追加 sources.openwrt.org / sources-cdn.immortalwrt.org 等镜像

### 4. CUPS Web 界面补丁

feeds 里的 CUPS 默认关闭 Web 管理，需要手动开启（feeds 不在主仓库 git 跟踪内，故未放进补丁）：

```bash
# 找到 cupsd.conf，把 WebInterface No 改为 Yes
sed -i 's/^WebInterface No/WebInterface Yes/' feeds/packages/utils/cups/files/etc/cups/cupsd.conf
```

### 5. 中文语言包

`.config` 里已勾选 16 个 `luci-i18n-*-zh-cn` 并打开 `CONFIG_LUCI_LANG_zh_Hans=y`。**这是关键**：这个 fork 的翻译是独立 i18n 包，只放 po 源文件不会编译进固件。

默认语言设置通过 `files/etc/config/luci` 覆盖（把 `lang` 设为 `zh_cn`）。如需复现，创建该文件：

```bash
mkdir -p files/etc/config
cp feeds/luci/modules/luci-base/root/etc/config/luci files/etc/config/luci
sed -i "s/option lang 'auto'/option lang 'zh_cn'/" files/etc/config/luci
```

### 6. 编译

```bash
make defconfig
make -j5 V=s
```

产物在 `bin/targets/qualcommax/ipq60xx/`。不要用 root 编译，建议普通用户。

## 刷机与配置

详见 [`docs/刷机与配置说明.md`](docs/刷机与配置说明.md)。要点：

1. 刷机前备份 eMMC 全盘 + GPT 前 34 扇区 + `0:ART` 分区
2. 首次刷机用 factory.bin，第三方 U-Boot Web 直刷
3. 原厂固件 ≥ 4.3.0.r4211 时 U-Boot 中断密码 `jdmt018R`
4. 别混刷雅典娜/太乙固件，别刷 1GB 魔改机版本

CUPS 打印（兄弟 2240D 等 GDI 机）：浏览器访问 `http://路由器IP:631` → Administration → Add Printer → 选 **Raw → Raw Queue**，电脑端装官方驱动指向该地址，关闭双向通信更稳。

## 目录结构

```
.
├── README.md                   # 本说明
├── config/
│   ├── .config                 # 完整编译配置（设备/插件/中文）
│   ├── feeds.conf.default      # feeds 源
│   └── localmirrors            # 下载加速镜像
├── patches/
│   └── 01-build-fixes.patch    # 构建修复补丁
├── docs/
│   ├── 刷机与配置说明.md
│   ├── 插件清单.md             # 306 个包完整清单
│   ├── Nikki-编译说明.md       # Nikki/mihomo 添加源、勾选包与踩坑
│   └── 恩山论坛分享帖.md
├── firmware/
│   ├── *-factory.bin           # 首次刷机
│   ├── *-sysupgrade.bin        # 增量升级
│   ├── *-initramfs-uImage.itb  # 救砖
│   └── sha256sums
└── sha256sums                  # 固件校验值（根目录副本）
```


## 下次重新编译（一键）

本仓库提供 `rebuild.sh`，把上面所有步骤打包成一条命令：

```bash
# 普通用户执行（OpenWrt 禁止 root 编译）
sudo -u builder bash rebuild.sh

# 或指定源码目录
sudo -u builder bash rebuild.sh /path/to/immortalwrt
```

脚本会自动完成：拉源码 → 更新 feeds → 应用 `.config` 和补丁 → 开启 CUPS Web + 默认中文 → `make defconfig` → `make -j5 V=s`，日志存到源码目录上层的 `compile_rebuild.log`。

如果源码已存在（如 `/workspace/build/immortalwrt`），脚本会走增量更新，只重编变化部分，快很多。

> 首次编译需安装依赖：build-essential libncurses5-dev gawk git gettext libssl-dev xsltproc wget unzip python3 等。

## 免责声明

- 固件在沙箱环境编译，**未做真机验证**，仅保证编译、文件完整性、机型、插件、中文层面正确，实际使用请自测
- 刷机有风险，请务必备份后再动手，出问题自行负责
- 源码版权归 VIKINGYFY/immortalwrt 及上游 OpenWrt/ImmortalWrt 社区所有，本仓库仅分享编译配置与经验
