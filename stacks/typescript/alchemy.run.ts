import alchemy from "alchemy";
import { Worker } from "alchemy/cloudflare";
import { CloudflareStateStore } from "alchemy/state";

// scripts/ci/stage.sh sets both.
const { STAGE: stage, SITE_ORIGIN: origin } = process.env;
if (stage === undefined || origin === undefined) {
  throw new Error("Set STAGE and SITE_ORIGIN");
}
if (!stage.startsWith("pr-") && process.argv.includes("--destroy")) {
  throw new Error("Only preview stages can be destroyed");
}

const app = await alchemy("__NAME__", {
  stage,
  stateStore: (scope) => new CloudflareStateStore(scope),
});

await Worker("site", {
  bindings: { COMMIT_SHA: process.env.COMMIT_SHA ?? "" },
  compatibilityDate: "2026-07-09",
  domains: [new URL(origin).host],
  entrypoint: "apps/site/dist/index.js",
  name: stage === "prod" ? "__NAME__" : `__NAME__-${stage}`,
  previewSubdomains: false,
  url: false,
});

// Once a stage replaces a resource, Alchemy 0.94 records it in the state of the app. Finalizing the
// app then deletes every recorded stage except this one, so finalize only this stage.
const scope = app.children.get(stage);
if (!scope) {
  throw new Error(`Alchemy has no scope for stage ${stage}`);
}
await scope.finalize();
