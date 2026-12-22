# Usage: bash scripts/ci/stage.sh <prod|nightly|pr-N>
# Gives the next steps of the job the stage and its origin.
set -euo pipefail

case "$1" in
  prod) host=__NAME__.wgw.lol ;;
  nightly) host=nightly.__NAME__.wgw.lol ;;
  *)
    [[ $1 =~ ^pr-[1-9][0-9]*$ ]] || exit 1
    host="$1.nightly.__NAME__.wgw.lol"
    ;;
esac
{
  echo "STAGE=$1"
  echo "SITE_ORIGIN=https://$host"
} >> "$GITHUB_ENV"
