import { defineConfig } from "cf/config";

export default defineConfig({
  worker: {
    name: "__NAME__-site",
    compatibilityDate: "2026-12-01",
    // A preview is served at `<name>.__NAME__.wgw.lol`: `pr-<number>` for a pull request, and `nightly` for `master`.
    domains: [{ hostname: "__NAME__.wgw.lol", production: true, previews: true }],
    workersDev: false,
    previewUrls: false,
    assets: {
      // Blume links pages without a trailing slash.
      htmlHandling: "drop-trailing-slash",
      notFoundHandling: "404-page",
    },
  },
});
