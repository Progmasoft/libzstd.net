#!/bin/sh
# SPDX-FileCopyrightText: 2026 Progmasoft <support@progmasoft.com>
# SPDX-License-Identifier: BSD-3-Clause
# Arcade's build: ./build.sh --restore --build --test --pack
exec "$(dirname "$0")/eng/common/build.sh" "$@"
