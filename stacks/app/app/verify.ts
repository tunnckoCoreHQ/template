// Usage: node verify.ts <origin> <commit> <output folder>
// Proves over HTTP that a deployed stage works end to end. The proofs run at the same time.
// report.md tells what passed and what failed, and any failed proof fails the run.
import assert from "node:assert/strict";
import { mkdirSync, writeFileSync } from "node:fs";

interface Proof {
  claim: string;
  run: () => Promise<void>;
}

const [origin, commit, folder] = process.argv.slice(2);
if (!origin || !commit || !folder) {
  throw new Error("Usage: node verify.ts <origin> <commit> <output folder>");
}

const proofs: Proof[] = [
  {
    claim: "The home page loads.",
    run: async () => {
      const response = await fetch(origin);
      assert.equal(response.status, 200);
    },
  },
  {
    claim: "The stage runs this commit.",
    run: async () => {
      const response = await fetch(`${origin}/version.json`);
      assert.equal(response.headers.get("cache-control"), "no-store");
      assert.partialDeepStrictEqual(await response.json(), { commit });
    },
  },
];

const results = await Promise.all(
  proofs.map(async ({ claim, run }) => {
    try {
      await run();
      return { claim, error: "" };
    } catch (error) {
      return { claim, error: String(error) };
    }
  })
);

const failures = results.filter(({ error }) => error);
const link = `[${new URL(origin).host}](${origin})`;
const report = [
  failures.length
    ? `### ❌ Live verification failed on ${link}`
    : `### ✅ Live verification passed on ${link}`,
  "",
  "| | Proof |",
  "| --- | --- |",
  ...results.map(({ claim, error }) => `| ${error ? "❌" : "✅"} | ${claim} |`),
  ...failures.flatMap(({ claim, error }) => [
    "",
    `**${claim}**`,
    "",
    "```text",
    error,
    "```",
  ]),
  "",
].join("\n");

mkdirSync(folder, { recursive: true });
writeFileSync(`${folder}/report.md`, report);
process.stdout.write(report);
process.exitCode = failures.length ? 1 : 0;
