import assert from "node:assert/strict";
import { test } from "node:test";

import worker from "../src/index.ts";

const get = (path: string) => worker.fetch(new Request(`https://site.test${path}`));

await test("serves the home page", async () => {
  const response = get("/");

  assert.equal(response.status, 200);
  assert.equal(await response.text(), "__NAME__\n");
});

await test("answers 404 for an unknown path", () => {
  assert.equal(get("/nothing").status, 404);
});
