import { defineConfig } from "oxlint";
import antiSlop from "ultracite/oxlint/anti-slop";
import core from "ultracite/oxlint/core";

export default defineConfig({
  extends: [core, antiSlop],
  // The site and the app are projects of their own.
  ignorePatterns: [...(core.ignorePatterns ?? []), "app/**", "site/**"],
  options: { typeAware: true, typeCheck: true },
});
