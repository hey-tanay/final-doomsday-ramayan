#!/usr/bin/env bash
# Optional: scripts 03, 05 and 11 already do this automatically.
set -euo pipefail
source "$(dirname "$0")/lib/tf-backend.sh"
ensure_tfstate_backend
echo "👉 Nothing to edit. terraform init will use terraform/backend.hcl automatically."
