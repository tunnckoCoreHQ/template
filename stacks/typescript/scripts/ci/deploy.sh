# Usage: bash scripts/ci/deploy.sh [alchemy options]
# Deploys the stage that stage.sh gave, and waits until it answers. A repo
# without the secrets of a deploy skips it, and the output `deployed` tells.
set -euo pipefail

if [[ -z ${CLOUDFLARE_API_TOKEN:-} ]]; then
  echo "::warning::Not deployed, because this repo has no secret CLOUDFLARE_API_TOKEN. See lat.md/development.md."
  exit 0
fi
pnpm exec alchemy deploy --stage "$STAGE" "$@"
# Cloudflare issues the certificate of a new domain a few minutes after the deploy.
curl -fsS -o /dev/null --retry 60 --retry-delay 10 --retry-all-errors "$SITE_ORIGIN"
echo "deployed=true" >> "$GITHUB_OUTPUT"
