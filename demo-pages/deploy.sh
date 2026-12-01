#!/usr/bin/env bash
# Deploys the demo pages to the igongo-demo Worker using your existing Cloudflare login,
# then prints the two live links.
set -euo pipefail
cd "$(dirname "$0")"
npx --yes wrangler@4 deploy
echo "Portal: https://igongo-demo.victorbee.com/portal"
echo "Tap:    https://igongo-demo.victorbee.com/tap"
