# Usage: bash ci/deploy.sh [alchemy options]
# Deploys the stage that stage.sh gave. A repo without the secrets of a deploy
# skips it, and the output `deployed` tells.
set -euo pipefail

if [[ -z ${CLOUDFLARE_API_TOKEN:-} ]]; then
  echo "::warning::Not deployed, because this repo has no secret CLOUDFLARE_API_TOKEN. See lat.md/app.md."
  exit 0
fi
pnpm exec alchemy deploy --stage "$STAGE" "$@"
echo "deployed=true" >> "$GITHUB_OUTPUT"
