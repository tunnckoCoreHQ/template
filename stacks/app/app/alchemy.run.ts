import alchemy from "alchemy";
import { Assets, Worker } from "alchemy/cloudflare";
import { CloudflareStateStore } from "alchemy/state";

// ci/stage.sh sets both.
const { STAGE: stage, APP_ORIGIN: origin } = process.env;
if (stage === undefined || origin === undefined) {
  throw new Error("Set STAGE and APP_ORIGIN");
}
if (!stage.startsWith("pr-") && process.argv.includes("--destroy")) {
  throw new Error("Only preview stages can be destroyed");
}

const app = await alchemy("__NAME__-app", {
  stage,
  stateStore: (scope) => new CloudflareStateStore(scope),
});

await Worker("app", {
  // Cloudflare serves these files itself, and the Worker gets every other request.
  bindings: { ASSETS: await Assets({ path: "dist/client" }) },
  compatibilityDate: "2026-07-09",
  domains: [new URL(origin).host],
  entrypoint: "dist/index.js",
  name: stage === "prod" ? "__NAME__-app" : `__NAME__-app-${stage}`,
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
