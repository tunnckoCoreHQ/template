# The app

The folder `app` is the app that people use, a Cloudflare Worker at https://app.__NAME__.wgw.lol. It is a project of its own, with its own `package.json` and lockfile.

Alchemy deploys each stage from [[app/alchemy.run.ts]], and [[app/ci/stage.sh]] gives the address of a stage: `app.` before the address of the site.

| Stage | When | Address |
| --- | --- | --- |
| `pr-<number>` | A pull request that changes `app`, `docs`, or `site` | `app.pr-<number>.__NAME__.wgw.lol` |
| `nightly` | A normal merge to `master` | `app.nightly.__NAME__.wgw.lol` |
| `prod` | The merge of the release PR | `app.__NAME__.wgw.lol` |

A deploy that stops halfway leaves resources that Alchemy does not know. So a run of [[.depot/workflows/preview.yml]] waits for the run before it, and does not cancel it.

## version.json

The app serves `/version.json` as the site does, see [[website#Deploys#version.json]]. The action `build-app` writes it into `app/dist/client`.

Cloudflare serves the files of that folder itself, and the Worker gets every other request. After a deploy, the job waits for the certificate of a new domain, then checks the commit.

## The live verification

The file [[app/verify.ts]] proves over HTTP that a deployed stage works. It runs on the preview and on nightly, never on a release. A pull request that adds behavior adds its proof there.

The job `verify` of [[.depot/workflows/ci.yml]] is a required check, and the preview is not. A skipped job passes, so `verify` waits for the check `preview / preview` of its commit, and fails when the preview failed. The script [[.depot/preview-needed.sh]] reads the paths of [[.depot/workflows/preview.yml]], so both use one list. A pull request without a preview skips `verify`.

The workflow `ci` never gets the token of Cloudflare. So `verify` looks for the comment that the preview writes when it deploys the app. Without the comment, the repo has no secrets for a deploy, and `verify` passes with a warning.

## Turn the app on

The app and the site deploy when the repo has the secret `CLOUDFLARE_API_TOKEN`. A repo with an app needs a wider token than [[website#Deploys#Turn the deploys on]] describes, and two more secrets.

| Secret | What it is |
| --- | --- |
| `CLOUDFLARE_API_TOKEN` | A token that edits Workers, their domains, and the certificates of the zone `wgw.lol` |
| `CLOUDFLARE_ACCOUNT_ID` | The account of that zone |
| `ALCHEMY_STATE_TOKEN` | The token of the Worker that holds the state of Alchemy, one for the account |
| `ALCHEMY_PASSWORD` | The password that encrypts the secrets in that state |

This command asks for the value of one. Set `CLOUDFLARE_API_TOKEN` last, with the two commands for it in [[website#Deploys#Turn the deploys on]], because it turns the deploys on.

```sh
depot ci secrets set <secret> __NAME__ --repo tunnckoCoreHQ/__NAME__
```

A secret of the Worker itself goes into `bindings` in [[app/alchemy.run.ts]] with `alchemy.secret.env`, and into the `env` of each step that deploys.
