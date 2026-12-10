# ZN M2 Official ImmortalWrt (qualcommax / ipq60xx + Linux 6.18.67 LTS)

兆能 **ZN M2** (`Qualcomm IPQ6000` 四核 Cortex-A53 + 512 MiB DDR3 + 128 MiB SPI-NAND + `QCA8075` 4x 千兆网口 + USB 3.0) 的**纯官方上游 ImmortalWrt (`master` + Linux 6.18.67 LTS)** 干净移植与可复现构建项目。

本项目直接基于官方 [immortalwrt/immortalwrt](https://github.com/immortalwrt/immortalwrt)，使用主线开源 `PPE` / `EDMA` / `DSA` 网络架构（**不含闭源 QCA NSS 微码与侵入式第三方内核补丁**），以极简 `overlay + patches` 方式提供完整的 `zn_m2` 板级支持与可复现构建脚本 / GitHub Actions CI。

---

## 硬件与功能支持状态

| 模块 | 状态 | 说明 |
| --- | --- | --- |
| CPU / 内存 / NAND | 正常 | IPQ6000 4x Cortex-A53, 512 MiB DDR3 (`ipq6018-512m.dtsi`), 128 MiB QPIC NAND (`qcom,smem-part`) |
| 有线网络 & 交换机 | 正常 | 1x WAN (`port@5` / PHY4) + 3x LAN (`lan1`=`port@4`, `lan2`=`port@2`, `lan3`=`port@1`)，主线开源 `PPE + EDMA + DSA`，自动从 `0:art` (`0x0` / `0x6`) 读取原厂 WAN/LAN MAC |
| USB 3.0 | 正常 | `usb3` Host 模式 (`qusb_phy_0` + `ssphy_0`)，支持 `automount` |
| 按键与指示灯 | 正常 | Reset (`GPIO 60`) / WPS (`GPIO 9`)；Power / WPS / LAN / WAN / WLAN 2.4G / WLAN 5G 蓝色 LED 全部映射 |
| Wi-Fi 6 (`ath11k`) | 板级已完整适配（默认配置关闭） | 完整包含 `board-zn_m2.ipq6018`、`qcom,calibration-variant = "ZN-M2"` 及 `11-ath11k-caldata` 热插拔校准与 MAC 修正；默认 `immortalwrt/defconfig` 按有线主路由场景关闭 Wi-Fi 节省资源 |
| U-Boot Env & `sysupgrade` | 正常 | 支持 `uboot-envtools` (`0:appsblenv`) 与 `nand_do_upgrade` 在线升级 |
| 预装实用组件 | 内置 | LuCI + Argon 简体中文、PPPoE、`irqbalance`、UPnP、`nlbwmon`、`vnstat2`、ZeroTier、WireGuard (`qrencode`)、ttyd、WoL、SFTP、Cloudflare DDNS、`zoneinfo-all` 及全套网络诊断工具 |

---

## 刷机与升级说明

从 [Releases](https://github.com/kgapyfwy08/zn-m2-immortalwrt/releases) 下载对应固件并核对 `SHA256SUMS`：

- `zn-m2-immortalwrt-squashfs-factory.ubi`：U-Boot 首次刷入用工厂镜像
- `zn-m2-immortalwrt-squashfs-sysupgrade.bin`：OpenWrt / ImmortalWrt 系统内升级镜像

### 从旧版第三方 NSS 固件切换到本官方主线固件

由于本固件从第三方 `qca-nss-dp` / `qca-ssdk` 切换至官方主线 `PPE + DSA` 架构，升级时**必须不保留配置 (`-n`)**：

```bash
sysupgrade -n /tmp/zn-m2-immortalwrt-squashfs-sysupgrade.bin
```

或在 LuCI `系统` -> `备份与升级` 中上传 `zn-m2-immortalwrt-squashfs-sysupgrade.bin` 并**取消勾选「保留配置」**。

---

## 如需重新开启板载 Wi-Fi 6

本仓库已完整移植 `ZN-M2` 的 `ath11k` 无线校准数据与 `ipq-wifi-zn_m2` 固件包；如需启用 Wi-Fi，只需删除或注释掉 `immortalwrt/defconfig` 中 `# DISABLE WIFI` 下方的所有 `# CONFIG_PACKAGE_... is not set` 行后重新编译即可。

---

## 从源码复现编译

在 Ubuntu 24.04 等 Linux 环境下运行：

```bash
chmod +x scripts/build.sh
./scripts/build.sh
```

脚本会自动拉取锁定的官方 `immortalwrt/immortalwrt` 提交（`3fa0682adfb7909da58c5e5431b56f884b7575a0`），应用 `immortalwrt/patches/`（含升至最新 LTS **Linux 6.18.67** 与 `zn_m2` 板级支持）和 `immortalwrt/overlay/`，编译并输出全部固件与 `SHA256SUMS` 到 `out/`。

---

## 仓库结构

```text
.
├── .github/workflows/build.yml        # GitHub Actions 自动编译与 Release 发布
├── immortalwrt/
│   ├── defconfig                      # ZN-M2 默认配置（有线路由，关闭 Wi-Fi）
│   ├── overlay/                       # 新增文件（ipq6000-m2.dts、board-zn_m2.ipq6018）
│   └── patches/                       # 官方上游补丁（Linux 6.18.67 + zn_m2 板级支持）
└── scripts/build.sh                   # 一键可复现编译脚本
```

---

## 致谢

- [ImmortalWrt](https://github.com/immortalwrt/immortalwrt) & [OpenWrt](https://github.com/openwrt/openwrt)
