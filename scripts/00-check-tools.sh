#!/usr/bin/env bash
set -euo pipefail
for cmd in git docker node npm terraform aws jq curl; do
  if command -v "$cmd" >/dev/null 2>&1; then echo "✅ $cmd: $(command -v "$cmd")"; else echo "❌ Missing: $cmd"; fi
done
aws sts get-caller-identity || true
