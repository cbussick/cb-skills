#!/usr/bin/env bash
set -euo pipefail

if (($#)); then
  echo "Usage: scripts/update.sh" >&2
  exit 2
fi

repoRoot=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
cd "$repoRoot"

# An interrupted update may already have replaced some downloaded files.
# Restore our policy even if the CLI reports a failure.
updateStatus=0
npx --yes skills@1.10.1 update -p || updateStatus=$?
if ((updateStatus)); then
  node "$repoRoot/scripts/apply-skill-policy.mjs" || true
  exit "$updateStatus"
fi

bash "$repoRoot/scripts/install.sh"
