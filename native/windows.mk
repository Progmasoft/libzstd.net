# SPDX-FileCopyrightText: 2026 Progmasoft <support@progmasoft.com>
# SPDX-License-Identifier: BSD-3-Clause
#
# libzstd.dll with clang-cl and lld-link, called by Makefile with SOURCE (zstd's lib/), OBJ, OUT and ARCH (x64, arm64).
# lib/libzstd.mk, which zstd publishes for Makefiles of others, gives the list of sources.

LIB_SRCDIR := $(SOURCE)
include $(SOURCE)/libzstd.mk

# What upstream's lib/Makefile builds by default: common, compression, decompression and the dictionary builder; the
# one assembly file is in GNU syntax, and upstream uses it on no Windows build.
SOURCES := $(filter %.c,$(ZSTD_COMMON_FILES) $(ZSTD_COMPRESS_FILES) $(ZSTD_DECOMPRESS_FILES) $(ZSTD_DICTBUILDER_FILES))
ifeq ($(strip $(SOURCES)),)
$(error no zstd sources under $(SOURCE))
endif
OBJECTS := $(patsubst $(SOURCE)/%.c,$(OBJ)/%.obj,$(SOURCES))

CFLAGS := /nologo /O2 /MT /W3 /DZSTD_DLL_EXPORT=1 /DZSTD_MULTITHREAD /DZSTD_DISABLE_ASM /DZSTD_LEGACY_SUPPORT=0 \
	/I$(SOURCE) /I$(SOURCE)/common
# /MT puts the VC runtime in the DLL; the UCRT comes from Windows (part of it since Windows 10).
LDFLAGS := /nologo /DLL /MACHINE:$(shell echo $(ARCH) | tr a-z A-Z) /NODEFAULTLIB:libucrt.lib ucrt.lib libcmt.lib libvcruntime.lib

$(OUT): $(OBJECTS)
	lld-link $(LDFLAGS) /OUT:$@ $^

$(OBJ)/%.obj: $(SOURCE)/%.c
	@mkdir -p $(dir $@)
	clang-cl $(CFLAGS) /c $< /Fo$@
