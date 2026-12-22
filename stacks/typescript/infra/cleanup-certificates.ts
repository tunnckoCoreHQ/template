// Usage: node infra/cleanup-certificates.ts
// Deletes the certificate that Cloudflare made for the domain of a destroyed preview.
import { env } from "node:process";

const { CLOUDFLARE_ACCOUNT_ID, CLOUDFLARE_API_TOKEN, SITE_ORIGIN, STAGE } = env;
if (STAGE?.startsWith("pr-") !== true || SITE_ORIGIN === undefined) {
  throw new Error("Expected a preview stage pr-N");
}

interface Page<Item> {
  result: Item[];
  result_info?: { total_count?: number };
  success: boolean;
}
interface Pack {
  hosts: string[];
  id: string;
  status: string;
  type: string;
}

const cloudflare = async <Item>(path: string, method = "GET"): Promise<Page<Item>> => {
  const response = await fetch(`https://api.cloudflare.com/client/v4/${path}`, {
    headers: { Authorization: `Bearer ${CLOUDFLARE_API_TOKEN}` },
    method,
  });
  // SAFETY: the Cloudflare API wraps each answer in this shape.
  // oxlint-disable-next-line typescript/no-unsafe-type-assertion
  const body = (await response.json()) as Page<Item>;
  if (!response.ok || !body.success) {
    throw new Error(`Cloudflare ${method} failed (HTTP ${response.status})`);
  }

  return body;
};

const list = async <Item>(path: string, page = 1): Promise<Item[]> => {
  const { result, result_info: info } = await cloudflare<Item>(
    `${path}${path.includes("?") ? "&" : "?"}per_page=50&page=${page}`
  );
  if (!result.length || page * 50 >= (info?.total_count ?? 0)) {
    return result;
  }

  return [...result, ...(await list<Item>(path, page + 1))];
};

const { host } = new URL(SITE_ORIGIN);
const zoneName = host.split(".").slice(-2).join(".");
const zones = await list<{ id: string }>(
  `zones?name=${zoneName}&account.id=${CLOUDFLARE_ACCOUNT_ID}`
);
if (zones.length !== 1) {
  throw new Error(`Expected exactly one zone ${zoneName}`);
}

const domains = await list<{ hostname: string }>(
  `accounts/${CLOUDFLARE_ACCOUNT_ID}/workers/domains?zone_id=${zones[0].id}`
);
if (domains.some(({ hostname }) => hostname === host)) {
  throw new Error("Preview domain still attached after teardown");
}

const path = `zones/${zones[0].id}/ssl/certificate_packs`;
const packs = await list<Pack>(`${path}?status=all`);
const stale = packs.filter(
  ({ hosts, status, type }) =>
    type === "advanced" &&
    // Detaching the domain already schedules the deletion of its certificate.
    !["pending_deletion", "deleted"].includes(status) &&
    hosts.includes(host) &&
    hosts.every((name) => name === host || name === zoneName)
);
await Promise.all(stale.map(async ({ id }) => await cloudflare(`${path}/${id}`, "DELETE")));
process.stdout.write(`Deleted ${stale.length} certificates of ${host}\n`);
