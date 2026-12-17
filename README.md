# Intel E1000 (8254x) 驱动 — Rhapsody DR1 (x86)

[English](README.en.md) · 中文

> ✅ 已在真实 Apple Rhapsody DR1 (x86) 上验证：VMware 虚拟 Intel 82545EM 千兆网卡
> 识别、.link up、`ping` 0% 丢包。成品可直接安装。

本仓库提供让 **Rhapsody DR1** 在 VMware 下使用 **Intel 8254x (E1000) 千兆网卡**联网的
完整驱动：可安装的 `.config` bundle、未经改造的上游源码、DR1 原生构建脚本、软盘镜像，
以及证明"源码无需改动"的原始编译证据。

## 目录

```
Pro1000.config/          可直接安装的驱动 bundle（成品）
  Pro1000_reloc          内核可加载模块  sum 18224 50
  Pro1000                bundle 可执行文件
  Default.table / Instance0.table
  English.lproj/Localizable.strings
src/                     构建用源码（上游原版 + 标准 instance 桩）
build.sh                 一键构建脚本
build/kld_dr1.sh         修正版 kl_ld
DR1_E1000.img            1.44MB 软盘镜像，含 Pro1000.config/
proof/                   原汁原味上游源码直编的证据（见下）
tools/                   与 DR1 通信/传文件的工具
```

## 安装

把 `DR1_E1000.img` 挂到虚拟机软驱，或把 `Pro1000.config/` 拷进驱动目录：

```sh
cd /private/Devices            # 真实路径 /private/Drivers/i386
cp -r <软盘>/Pro1000.config .
sync
reboot
```

开机后（接口名 `en0`）：

```sh
ifconfig en0 192.168.200.15 netmask 0xffffff00 up
route add default 192.168.200.2
ping 192.168.200.2
```

> 若开机出现 `Server is not responding. Continue without network?`，输入 `y` 继续，
> 再手动执行上面的 `ifconfig` —— 这是启动网络配置脚本超时，与驱动无关。

硬件配置：VMware NAT `192.168.200.0/24`，网卡为 `8086:100f`（82545EM），
`Instance0.table` 使用 `Location=Dev:1 Func:0 Bus:2`、`IRQ Levels=11`。

## 从源码构建

需要一张 **Rhapsody DR1 安装光盘**（提供原生工具链和正确 ABI 的头文件）。工具链在光盘上：

```
/Rhapsody_Dev/bin/{cc, ld, strip, otool, ...}
/Rhapsody_Dev/lib/i386/{cc1obj, cpp-precomp, specs}
/Rhapsody_Dev/NextLibrary/Frameworks/System.framework/Versions/B/Headers/
```

在挂了 DR1 光盘的机器（DR1/DR2 或 OPENSTEP 4.x）上：

```sh
csh build.sh      # 产出完整 Pro1000.config/，并打印 sum
```

`build.sh` 会自动处理 `NEXT_ROOT` 和 `/lib/i386/specs` 路径。

## 为什么早期会失败（根因）

早期用 **OPENSTEP 4.2 的头文件**编译驱动，跑在 DR1 上时一配网络就 panic
（`Failed instruction exception (2, d.0)`）。原因是两版 ABI 不同：

| | OPENSTEP 4.2 | Rhapsody DR1 |
|---|---|---|
| `IOEthernet` 实例变量末尾 | `_IOEthernet_reserved[4]` | 多一个 `struct arpcom en_arpcom` |

子类字段偏移由父类大小决定。4.2 编译的驱动把字段放在错误位置，DR1 内核按新布局访问时
方法表被写坏，虚表调用跳到垃圾地址。**"0 irq / 需要轮询"只是这个错位的假象**——
ABI 修好后驱动直接报告 `1 irq` + `interrupts flowing`，轮询根本用不上。

工具链一直就在 DR1 安装光盘上；早期"缺 Developer Tools 无法重建"的判断是错的。

## 证明：源码无需改动

`proof/original-src/` 是未经任何修改的上游 `Pro1000.m`（连行尾都没动）。用 DR1 光盘工具链
直接编译：

```
原版源码 → sum 34172 50  → 在 DR1 上验证正常工作
```

成品 `Pro1000.config/` 中的 reloc 是 `sum 18224 50`（构建脚本把加载命令注释规范化后的可复现版本），
两者功能一致。**结论：问题从来不在驱动代码，而在编译用的工具链/头文件 ABI。**

## 构建环境

理论可编译平台：NEXTSTEP 3.3 及以上 x86 NeXTSTEP / OPENSTEP / Rhapsody 系列；
推荐 OPENSTEP 4.2、Rhapsody DR1/DR2。必须用 DR1 光盘的头文件，不能用宿主的
`/NextDeveloper/Headers`（4.2 布局，会导致 ABI 错位）。

## 许可

驱动源码 `Pro1000.m` 来自上游 **openstep-intel1000**，采用 **BSD 2-Clause**，
© 2026 Peter Yoo —— 完整条款见 [LICENSE](LICENSE)，上游致谢与第三方声明见 [NOTICE](NOTICE)。
上游 NOTICE 明确：驱动为原创实现，开发时只参考 BSD 许可的 FreeBSD / Minix e1000 驱动，
未复制其源码，也未使用 GPL 源码。

本仓库新增的构建脚本（`build.sh`、`kld_dr1.sh`）、DR1 适配说明与文档 © 本仓库贡献者，
采用 GPL v3。`tools/` 中的通信工具同理。源码本体保持上游 BSD 许可不变。
