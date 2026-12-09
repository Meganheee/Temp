#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if ! command -v xcodegen >/dev/null 2>&1; then
  echo "请先安装 XcodeGen: brew install xcodegen"
  exit 1
fi
xcodegen generate
echo "已生成 LeapPath.xcodeproj，正在打开…"
open LeapPath.xcodeproj
