# SPDX-FileCopyrightText: 2026 Progmasoft <support@progmasoft.com>
# SPDX-License-Identifier: BSD-3-Clause
#
# Builds libzstd for one runtime identifier with GNU Make and clang, from the pinned zstd release, checked against
# upstream's SHA-256. On Linux, macOS and FreeBSD upstream's own lib/Makefile builds it; on Windows clang-cl takes
# MSVC's flags, which upstream's Makefile does not speak, so the rules below compile upstream's own list of sources
# (lib/libzstd.mk) and link with lld-link, the VC runtime inside the DLL and the UCRT from Windows (the hybrid CRT).
#
#   make RID=linux-x64          writes build/linux-x64/libzstd.so
#   make RID=osx-arm64          writes build/osx-arm64/libzstd.dylib
#   make RID=win-x64            writes build/win-x64/libzstd.dll (from a Visual Studio developer shell)

ZSTD_VERSION := 1.6.0
ZSTD_SHA256 := 2ba599ae2a257976278e7e71e998433a387bfd18aa7b78678229fd5d84f5e9b8
ZSTD_URL := https://github.com/facebook/zstd/releases/download/v$(ZSTD_VERSION)/zstd-$(ZSTD_VERSION).tar.gz

RID ?= $(error RID is not set: make RID=linux-x64, linux-arm64, linux-musl-x64, linux-musl-arm64, osx-x64, osx-arm64, win-x64, win-arm64 or freebsd-x64)

DOWNLOAD := download
SOURCE := build/source/zstd-$(ZSTD_VERSION)
OUT := build/$(RID)
TARBALL := $(DOWNLOAD)/zstd-$(ZSTD_VERSION).tar.gz
# sha256sum on Linux, FreeBSD and Git Bash; shasum on macOS.
SHA256 := $(if $(shell command -v sha256sum),sha256sum,shasum -a 256)

# Decoders of the formats before zstd 1.0 are left out.
ZSTD_OPTIONS := ZSTD_LEGACY_SUPPORT=0

.PHONY: all clean
.DELETE_ON_ERROR:

ifneq (,$(filter win-%,$(RID)))
all: $(OUT)/libzstd.dll
else ifneq (,$(filter osx-%,$(RID)))
all: $(OUT)/libzstd.dylib
else
all: $(OUT)/libzstd.so
endif

$(TARBALL):
	mkdir -p $(DOWNLOAD)
	curl --fail --location --silent --show-error --output $@.part $(ZSTD_URL)
	test "$$($(SHA256) $@.part | cut -d ' ' -f 1)" = "$(ZSTD_SHA256)" || { echo "$(ZSTD_URL) is not the zstd $(ZSTD_VERSION) it should be" >&2; exit 1; }
	mv $@.part $@

# include/ keeps the headers the P/Invoke declarations are written from; they must be the release's own.
$(SOURCE)/lib/zstd.h: $(TARBALL)
	mkdir -p build/source
	# lib/ alone: the rest of the tarball holds symlinks Windows' tar cannot make.
	tar -xzf $< -C build/source zstd-$(ZSTD_VERSION)/lib
	for header in zstd.h zdict.h zstd_errors.h; do \
		cmp -s include/$$header $(SOURCE)/lib/$$header || { echo "include/$$header is not zstd $(ZSTD_VERSION)'s" >&2; exit 1; }; \
	done
	touch $@

# Each RID builds in a copy of its own, so two RIDs never share objects.
$(OUT)/src/lib/zstd.h: $(SOURCE)/lib/zstd.h
	rm -rf $(OUT)/src
	mkdir -p $(OUT)
	cp -R $(SOURCE) $(OUT)/src
	touch $@

$(OUT)/libzstd.so: $(OUT)/src/lib/zstd.h
	$(MAKE) -C $(OUT)/src/lib libzstd CC=clang $(ZSTD_OPTIONS)
	cp $(OUT)/src/lib/libzstd.so.$(ZSTD_VERSION) $@

# The oldest macOS the dylib loads on, whatever the build machine's macOS is.
MACOS_MINIMUM := 13.0

$(OUT)/libzstd.dylib: $(OUT)/src/lib/zstd.h
	MACOSX_DEPLOYMENT_TARGET=$(MACOS_MINIMUM) $(MAKE) -C $(OUT)/src/lib libzstd CC=clang $(ZSTD_OPTIONS)
	cp $(OUT)/src/lib/libzstd.$(ZSTD_VERSION).dylib $@
	# .NET loads it by path; its own name says where to find it beside the program.
	install_name_tool -id @rpath/libzstd.dylib $@

# Windows: upstream's list of sources, compiled by clang-cl.
WIN_ARCH := $(if $(filter win-arm64,$(RID)),arm64,x64)
WIN_OBJ := $(OUT)/obj

$(OUT)/libzstd.dll: $(OUT)/src/lib/zstd.h
	$(MAKE) -f windows.mk SOURCE=$(OUT)/src/lib OBJ=$(WIN_OBJ) OUT=$@ ARCH=$(WIN_ARCH) $(ZSTD_OPTIONS)

clean:
	rm -rf build
