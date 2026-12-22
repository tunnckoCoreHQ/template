# Overview

__DESCRIPTION__

## The parts

One Worker serves the site. The other parts deploy it and prove that it works.

| Part | What it is |
| --- | --- |
| `apps/site` | The Worker. Its `package.json` holds the version of a release. |
| `packages/verify` | The live verification that CI runs over HTTP against a deployed stage. |
| `alchemy.run.ts` | The Cloudflare resources of each stage. |
| `infra` | What Alchemy leaves behind when a preview goes. |
