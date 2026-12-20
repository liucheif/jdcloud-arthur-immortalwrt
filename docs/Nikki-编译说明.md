# Nikki 透明代理编译说明

本次在 VIKINGYFY/immortalwrt `owrt` 分支基础上新增 Nikki。

## 添加的源
```
src-git nikki https://github.com/nikkinikki-org/OpenWrt-nikki.git;main
```
只更新该 feed：`./scripts/feeds update nikki && ./scripts/feeds install -a -p nikki`

## 勾选的包
- `CONFIG_PACKAGE_nikki=y`
- `CONFIG_PACKAGE_luci-app-nikki=y`
- `CONFIG_PACKAGE_luci-i18n-nikki-zh-cn=y`
- `CONFIG_PACKAGE_mihomo-meta=y`（mihomo 默认 provider）

依赖（make defconfig 自动带入）：yq、ip-full、kmod-inet-diag、kmod-nft-socket、kmod-nft-tproxy、kmod-tun、kmod-dummy、ca-bundle、curl。

## 编译注意（踩坑）
mihomo 是 Go 项目，需完整 Go 引导链（go1.4-bootstrap → 1.17.13 → 1.20.14 → 1.22.12 → 1.24.13 → 1.27.4），加上 gettext/libidn2/gnutls，这些大包从官方慢源下载会触发超时。已从阿里云 GNU/Golang 镜像与 sources-cdn 手工预下载并校验 SHA256 后放入 `dl/`，编译顺利完成。

## 版本
- luci-app-nikki 1.27.0-r1
- nikki 2026.12.12-r1
- mihomo-meta 1.19.35
