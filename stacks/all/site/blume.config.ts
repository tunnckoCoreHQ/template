import { defineConfig } from "blume";
import { cloudflare } from "blume/deploy";

export default defineConfig({
  title: "__NAME__",
  description: "__DESCRIPTION__",
  // Blume also takes the favicon from this file.
  logo: "/icon.svg",
  basePath: "/docs",
  content: {
    root: "../docs",
  },
  github: {
    owner: "tunnckoCoreHQ",
    repo: "__NAME__",
    branch: "master",
    dir: "site",
  },
  theme: {
    accent: "#22d3ee",
    background: "#050b1a",
    mode: "dark",
    toggle: false,
  },
  navigation: {
    actions: [{ href: "/", label: "Docs" }],
  },
  footer: {
    copyright: "Released under the Apache-2.0 License.",
    links: [{ label: "GitHub", href: "https://github.com/tunnckoCoreHQ/__NAME__" }],
  },
  agents: {
    llmsTxt: {
      details: "__DESCRIPTION__",
    },
  },
  deployment: cloudflare({
    output: "static",
    site: "https://__NAME__.wgw.lol",
  }),
});
