# Scarlet Linux

Configuration files and scripts for building a tiny Linux + Busybox
distribution. Intended for use as a recovery OS in BIOS chips on
[Coreboot](https://www.coreboot.org/) and [Libreboot](https://libreboot.org/)
devices.

Currently, the build script will create a kernel and initrd with the default
configurations for both Linux and Busybox. This runs, however it is around ~14MB
total. In order to store on the BIOS chip of most Coreboot-supported systems,
the total size must be anywhere between 2MB and 10MB. In order to achieve this,
certain unnecessary Busybox programs and Linux drivers must be disabled.

[This video](https://youtu.be/asnXWOUKhTA) has been very helpful in the initial
setup.

## Build Requirements

* cpio
* wget
* x86\_linux\_musl toolchain
* make

## Further Reading

* [Coreboot-supported mainboards](https://doc.coreboot.org/mainboard/index.html)
* [Libreboot U-Boot Docs](https://libreboot.org/docs/uboot/uboot-x86.html)

## License

Copyright (c) 2022-2026 Ben O'Neill <ben@oneill.sh>. This work is released under
the terms of the MIT License. See [LICENSE](LICENSE) for the license terms. It
covers the files in this repository, not Linux and Busybox, which have their own
licenses.
