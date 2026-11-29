#!/usr/bin/env bash
# Build the demo-shop fixture (HEAD b7fc963) in the empty eval workspace.
set -euo pipefail
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# Skip the Windows Store/install-manager aliases: with the eval's temporary HOME
# they try to install a new Python instead of running one.
py=""
while IFS= read -r cand; do
  case "$cand" in */WindowsApps/*) continue ;; esac
  if "$cand" -c "import sys; assert sys.version_info >= (3, 8)" >/dev/null 2>&1; then py="$cand"; break; fi
done < <(type -ap python3 python 2>/dev/null)
[ -n "$py" ] || { echo "no usable python 3.8+ on PATH" >&2; exit 1; }
# Keep the generator's last line ("HEAD: … | self-test: …") visible in the scaffold log.
"$py" "$here/../../examples/make_demo_shop.py" "$PWD" | tail -1 >&2
# The eval sandbox may refuse shell writes in the workspace; give the report folder a head start.
mkdir -p docs/agents
