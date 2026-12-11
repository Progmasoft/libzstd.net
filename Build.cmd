@echo off
rem SPDX-FileCopyrightText: 2026 Progmasoft <support@progmasoft.com>
rem SPDX-License-Identifier: BSD-3-Clause
powershell -ExecutionPolicy ByPass -NoProfile -command "& """%~dp0eng\common\Build.ps1""" %*"
exit /b %ErrorLevel%
