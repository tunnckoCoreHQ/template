# Usage: bash ci/stage.sh <prod|nightly|pr-N>
# Gives the next steps of the job the stage and the origin of the app, which is
# `app.` before the address of the site of that stage.
set -euo pipefail

case "$1" in
  prod) host=__NAME__.wgw.lol ;;
  *)
    [[ $1 =~ ^(nightly|pr-[1-9][0-9]*)$ ]] || exit 1
    host="$1.__NAME__.wgw.lol"
    ;;
esac
{
  echo "STAGE=$1"
  echo "APP_ORIGIN=https://app.$host"
} >> "$GITHUB_ENV"
