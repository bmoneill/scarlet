.POSIX:

include config.mk

LINUX_MAJOR = $(shell echo $(LINUX_VER) | cut -d'.' -f1)
CROSS_COMPILE = $(ARCH)-linux-musl-
BUILD_DIR = build
ETC_DIR = etc
LINUX_DIR = $(BUILD_DIR)/linux-$(LINUX_VER)
BUSYBOX_DIR = $(BUILD_DIR)/busybox-$(BUSYBOX_VER)

export ARCH CROSS_COMPILE

all: bzImage initrd.img

$(LINUX_DIR).tar.xz:
	mkdir -p $(BUILD_DIR)
	wget -O $@.part https://cdn.kernel.org/pub/linux/kernel/v$(LINUX_MAJOR).x/linux-$(LINUX_VER).tar.xz
	mv $@.part $@

$(BUSYBOX_DIR).tar.bz2:
	mkdir -p $(BUILD_DIR)
	wget -O $@.part https://www.busybox.net/downloads/busybox-$(BUSYBOX_VER).tar.bz2
	mv $@.part $@

# tar restores old timestamps, so touch the Makefile once extraction is complete
$(LINUX_DIR)/Makefile: $(LINUX_DIR).tar.xz cfg/linux-$(LINUX_VER).sha256
	(cd $(BUILD_DIR) && sha256sum -c -) <cfg/linux-$(LINUX_VER).sha256 || { rm -f $<; exit 1; }
	tar -xf $< -C $(BUILD_DIR)
	touch $@

$(BUSYBOX_DIR)/Makefile: $(BUSYBOX_DIR).tar.bz2 cfg/busybox-$(BUSYBOX_VER).sha256
	(cd $(BUILD_DIR) && sha256sum -c -) <cfg/busybox-$(BUSYBOX_VER).sha256 || { rm -f $<; exit 1; }
	tar -xf $< -C $(BUILD_DIR)
	touch $@

bzImage: $(LINUX_DIR)/Makefile cfg/linux-$(LINUX_VER) config.mk
	cp cfg/linux-$(LINUX_VER) $(LINUX_DIR)/.config
	cd $(LINUX_DIR) && $(MAKE) olddefconfig
	cd $(LINUX_DIR) && $(MAKE)
	cp $(LINUX_DIR)/arch/$(ARCH)/boot/bzImage .

# The initrd has no shared libraries, so link statically whatever the config says
busybox: $(BUSYBOX_DIR)/Makefile cfg/busybox-$(BUSYBOX_VER) config.mk
	cp cfg/busybox-$(BUSYBOX_VER) $(BUSYBOX_DIR)/.config
	cd $(BUSYBOX_DIR) && $(MAKE) CONFIG_STATIC=y
	cp $(BUSYBOX_DIR)/busybox .

initrd.img: busybox $(ETC_DIR)/init
	rm -rf $(BUILD_DIR)/initrd
	mkdir -p $(BUILD_DIR)/initrd/dev $(BUILD_DIR)/initrd/proc $(BUILD_DIR)/initrd/sys
	cd $(BUSYBOX_DIR) && $(MAKE) CONFIG_STATIC=y CONFIG_PREFIX=../initrd install
	cp $(ETC_DIR)/init $(BUILD_DIR)/initrd
	chmod 755 $(BUILD_DIR)/initrd/init
	(cd $(BUILD_DIR)/initrd && find . | cpio -o -H newc -R 0:0) >$@

clean:
	rm -rf $(BUILD_DIR)
	rm -fv bzImage initrd.img busybox

run: bzImage initrd.img
	qemu-system-$(ARCH) -kernel bzImage -initrd initrd.img

.DELETE_ON_ERROR:

.PHONY: all clean run
