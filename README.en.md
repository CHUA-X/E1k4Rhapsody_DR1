# Intel E1000 (8254x) Driver — Rhapsody DR1 (x86)

[中文](README.md) · English

> ✅ Verified on a real Apple Rhapsody DR1 (x86): the VMware virtual Intel 82545EM gigabit NIC
> is detected, the link comes up, and `ping` runs at 0% packet loss. The deliverable is ready to install.

This repository provides a complete driver for using an **Intel 8254x (E1000) gigabit NIC** in
VMware under **Rhapsody DR1**: an installable `.config` bundle, unmodified upstream source,
a DR1-native build script, a floppy image, and evidence proving "the source needs no changes".

## Layout

```
Pro1000.config/          Installable driver bundle (deliverable)
  Pro1000_reloc          kernel loadable module  sum 18224 50
  Pro1000                bundle executable
  Default.table / Instance0.table
  English.lproj/Localizable.strings
src/                     Build source (upstream original + standard instance stub)
build.sh                 One-shot build script
build/kld_dr1.sh         Patched kl_ld
DR1_E1000.img            1.44MB floppy image containing Pro1000.config/
proof/                   Evidence: pure-upstream rebuild (see below)
tools/                   Tools to talk to / transfer files with DR1
```

## Install

Attach `DR1_E1000.img` to the virtual floppy, or copy `Pro1000.config/` into the driver directory:

```sh
cd /private/Devices            # real path /private/Drivers/i386
cp -r <floppy>/Pro1000.config .
sync
reboot
```

After boot (interface is `en0`):

```sh
ifconfig en0 192.168.200.15 netmask 0xffffff00 up
route add default 192.168.200.2
ping 192.168.200.2
```

> If you see `Server is not responding. Continue without network?` at boot, answer `y` and run
> the `ifconfig` above manually — that is a startup network-config timeout, unrelated to the driver.

Hardware setup: VMware NAT `192.168.200.0/24`, NIC `8086:100f` (82545EM),
`Instance0.table` uses `Location=Dev:1 Func:0 Bus:2`, `IRQ Levels=11`.

## Build from source

You need a **Rhapsody DR1 installation CD** (it provides the native toolchain and the
correct-ABI headers):

```
/Rhapsody_Dev/bin/{cc, ld, strip, otool, ...}
/Rhapsody_Dev/lib/i386/{cc1obj, cpp-precomp, specs}
/Rhapsody_Dev/NextLibrary/Frameworks/System.framework/Versions/B/Headers/
```

On a machine with the DR1 CD mounted (DR1/DR2, or OPENSTEP 4.x):

```sh
csh build.sh      # produces a complete Pro1000.config/ and prints its sum
```

`build.sh` handles `NEXT_ROOT` and the `/lib/i386/specs` path automatically.

## Why it failed early on (root cause)

Early builds used **OPENSTEP 4.2 headers** and panicked on network config under DR1
(`Failed instruction exception (2, d.0)`). The two ABIs differ:

| | OPENSTEP 4.2 | Rhapsody DR1 |
|---|---|---|
| end of `IOEthernet` ivars | `_IOEthernet_reserved[4]` | plus `struct arpcom en_arpcom` |

Subclass field offsets depend on the superclass size. A 4.2-built driver places its fields
wrongly; when the DR1 kernel accesses them with the new layout, the vtable is corrupted and an
indirect call jumps to garbage. **"0 irq / need polling" was only a side effect of this** — once
the ABI is fixed, the driver reports `1 irq` + `interrupts flowing` and polling is never used.

The toolchain was on the DR1 CD all along; the early "no Developer Tools, cannot rebuild"
judgement was wrong.

## Proof: the source needs no changes

`proof/original-src/` is the untouched upstream `Pro1000.m` (not even line endings changed).
Built directly with the DR1 CD toolchain:

```
original source → sum 34172 50  → verified working on DR1
```

The reloc in the final `Pro1000.config/` is `sum 18224 50` (a reproducible build with normalized
load-command comments); functionally identical. **Conclusion: the problem was never the driver
code — it was the toolchain/header ABI.**

## Build environment

Theoretically buildable on NEXTSTEP 3.3+ x86 NeXTSTEP / OPENSTEP / Rhapsody;
recommended: OPENSTEP 4.2, Rhapsody DR1/DR2. You must use the DR1 CD headers, not the host's
`/NextDeveloper/Headers` (4.2 layout → ABI mismatch).

## License

The driver source `Pro1000.m` comes from upstream **openstep-intel1000** and is licensed under
the **BSD 2-Clause License**, © 2026 Peter Yoo — see [LICENSE](LICENSE) for the full terms and
[NOTICE](NOTICE) for the upstream acknowledgements and third-party notices. The upstream NOTICE
states that the driver is original work, written with BSD-licensed FreeBSD / Minix e1000 drivers
as reading references only (no code copied), and no GPL sources were used.

The build scripts (`build.sh`, `kld_dr1.sh`), DR1 adaptation notes, and documentation added in
this repository are © repository contributors, GPL v3; the tools in `tools/` likewise.
The driver source itself remains under its upstream BSD license.
