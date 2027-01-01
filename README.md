# Scarlet Linux

Configuration files and scripts for building a tiny Linux + Busybox
distribution. Intended for use as a recovery OS in BIOS chips on
[Coreboot](https://www.coreboot.org/) and [Libreboot](https://libreboot.org/)
devices.

The kernel and Busybox are built with the trimmed configurations in `cfg/`, which
leave out networking. The kernel is around 2MB and the initrd around 0.7MB. In
order to store on the BIOS chip of most Coreboot-supported systems, the total
size must be anywhere between 2MB and 10MB.

[This video](https://youtu.be/asnXWOUKhTA) has been very helpful in the initial
setup.

## Size and Boot Time

Compared with [Tiny Core Linux](http://tinycorelinux.net/) 17.x, using the
x86\_64 `vmlinuz64` and `corepure64.gz`:

|                              | Scarlet | Tiny Core |
|------------------------------|--------:|----------:|
| Kernel                       | 2.03 MB |   7.50 MB |
| Initrd                       | 0.68 MB |  18.38 MB |
| Total                        | 2.71 MB |  25.87 MB |
| Boot time, median of 10 runs |   1.3 s |     6.6 s |

This isn't a like-for-like comparison: Tiny Core includes networking and more
tools.

Boot time runs from starting QEMU 10.0.0 until the system runs a command: typed
into Scarlet's serial shell, or added to Tiny Core's `/opt/bootlocal.sh`. Both
used `-m 256 -nic none` and `console=ttyS0 quiet`. QEMU emulated x86\_64 on an
arm64 Mac without hardware acceleration, so compare the two times with each
other rather than expecting them on real hardware. Firmware flash loading time
isn't included.

## Build Requirements

* GNU make
* gcc and libc headers, for the programs that run during the build
* x86\_64-linux-musl toolchain, with Linux headers
* flex, bison and bc
* libelf headers
* wget and sha256sum
* tar, xz and bzip2
* cpio
* qemu-system-x86\_64, for `make run`

The toolchain's programs must be in `PATH` and start with `x86_64-linux-musl-`,
such as `x86_64-linux-musl-gcc`. Set `CROSS_COMPILE` to use another prefix, or
leave it empty to use the native gcc of an x86\_64 musl distribution like Alpine:

```shell
make CROSS_COMPILE=
```

## Building

```shell
make
```

This downloads and verifies the Linux and Busybox sources, builds them in
`build/`, and creates these files:

* `bzImage`: the kernel
* `initrd.img`: the initrd, with Busybox and `etc/init`
* `busybox`: the static Busybox binary that is copied into the initrd

`make clean` removes them along with `build/`, including the downloaded sources.

## Running

`make run` boots the image in QEMU. To use a serial console in the terminal
instead of a window:

```shell
qemu-system-x86_64 -kernel bzImage -initrd initrd.img -nographic \
	-append "console=ttyS0"
```

`exit` or `poweroff -f` powers off, and `reboot -f` reboots. Without `-f`,
`poweroff` and `reboot` do nothing, since init is a shell script.

## Configuration

Versions are set in `config.mk`. Each one has a configuration and a SHA-256
checksum in `cfg/`. To change the Linux version:

1. Set `LINUX_VER` in `config.mk`.
2. Copy the old `cfg/linux-<version>` to the new version's name.
3. Create `cfg/linux-<version>.sha256` with the line for `linux-<version>.tar.xz`
   from kernel.org's `sha256sums.asc`.
4. Run `make`. Options that are new in this version get their default values.

Busybox works the same way with `BUSYBOX_VER`, except that `make` asks about new
options. Its checksums are on [busybox.net](https://www.busybox.net/downloads/).

## Installing

Flashing a bad image can leave a device unable to boot. Back up the current ROM
first, and read the flashing instructions for your board
([Coreboot](https://doc.coreboot.org/tutorial/flashing_firmware/index.html),
[Libreboot](https://libreboot.org/docs/install/)).

### Coreboot

In the `Payload` menu of Coreboot's `make menuconfig`:

1. Set `Payload to add` to `A Linux payload`.
2. Set `Linux path and filename` to the path of `bzImage`.
3. Set `Linux initrd` to the path of `initrd.img`.

To replace the payload of an existing ROM instead, use `cbfstool` from the same
Coreboot version:

```shell
cbfstool coreboot.rom print
cbfstool coreboot.rom remove -n fallback/payload
cbfstool coreboot.rom add-payload -f bzImage -I initrd.img \
	-n fallback/payload -c lzma
```

The kernel and initrd must fit in the ROM's CBFS region, which is smaller than
the chip on many boards. `print` lists the free space as `(empty)`.

### Libreboot

Libreboot's build system adds its own payload, unless one is set in the board's
Coreboot configuration. Set the options above in the menu that the first command
opens. The name of the ROM that the second one builds starts with `custom_`.

```shell
./mk -m coreboot <board>
./mk -b coreboot <board>
```

## Further Reading

* [Coreboot-supported mainboards](https://doc.coreboot.org/mainboard/index.html)
* [Coreboot payloads](https://doc.coreboot.org/payloads.html)
* [Libreboot U-Boot Docs](https://libreboot.org/docs/uboot/uboot-x86.html)

## License

Copyright (c) 2022-2026 Ben O'Neill <ben@oneill.sh>. This work is released under
the terms of the MIT License. See [LICENSE](LICENSE) for the license terms. It
covers the files in this repository, not Linux and Busybox, which have their own
licenses.
