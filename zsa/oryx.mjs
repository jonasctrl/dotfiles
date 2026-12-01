// Edit Oryx layouts from layout JSON files. See README.md.
import { readFileSync, writeFileSync, mkdtempSync } from "node:fs";
import { spawn } from "node:child_process";
import { tmpdir } from "node:os";
import { join } from "node:path";

const PORT = 9333;
const DIR = new URL(".", import.meta.url).pathname;
const GEOMETRY = "moonlander";
const sleep = ms => new Promise(r => setTimeout(r, ms));

// Reads the Oryx login token from the browser opened by `browser`.
async function token() {
  if (process.env.ORYX_TOKEN) return process.env.ORYX_TOKEN;
  const tabs = await (await fetch(`http://127.0.0.1:${PORT}/json`).catch(() => { throw new Error("run `browser` and sign in first"); })).json();
  const tab = tabs.find(t => t.url.startsWith("https://configure.zsa.io"));
  if (!tab) throw new Error("no configure.zsa.io tab open");
  const ws = new WebSocket(tab.webSocketDebuggerUrl);
  await new Promise(r => ws.addEventListener("open", r));
  ws.send(JSON.stringify({ id: 1, method: "Runtime.evaluate", params: { expression: "localStorage.jwtToken" } }));
  const msg = await new Promise(r => ws.addEventListener("message", e => r(JSON.parse(e.data))));
  ws.close();
  const t = msg.result?.result?.value;
  if (!t) throw new Error("not signed in to Oryx");
  return t;
}

let auth;
async function gql(query, variables = {}) {
  auth ??= `Bearer ${await token()}`;
  for (let attempt = 0; ; attempt++) {
    const r = await fetch("https://oryx.zsa.io/graphql", { method: "POST", headers: { "Content-Type": "application/json", Authorization: auth }, body: JSON.stringify({ query, variables }) });
    const text = await r.text();
    await sleep(250); // Oryx returns "Server Error" under bursts of mutations.
    try {
      const body = JSON.parse(text);
      if (body.errors) throw new Error(JSON.stringify(body.errors));
      return body.data;
    } catch (e) {
      if (e instanceof SyntaxError && attempt < 4) { await sleep(2000 * (attempt + 1)); continue; }
      throw e;
    }
  }
}

const revision = async (layout, rev) => (await gql(
  `query ($layout: String!, $rev: String!, $geometry: String) { layout(hashId: $layout, geometry: $geometry, revisionId: $rev) { title privacy revision { hashId title createdAt hexUrl config layers { hashId title position keys } } } }`,
  { layout, rev, geometry: GEOMETRY })).layout;

// Compares keys ignoring null fields and field order.
const same = (a, b) => {
  const norm = k => JSON.stringify(k, (_, v) => v && typeof v === "object" && !Array.isArray(v) ? Object.fromEntries(Object.entries(v).filter(([, x]) => x !== null).sort()) : v);
  return norm(a) === norm(b);
};

const commands = {
  // Opens a browser to sign in to Oryx with.
  browser() {
    const profile = mkdtempSync(join(tmpdir(), "oryx-"));
    spawn("/Applications/Brave Browser.app/Contents/MacOS/Brave Browser",
      [`--remote-debugging-port=${PORT}`, `--user-data-dir=${profile}`, "--no-first-run", "https://configure.zsa.io"],
      { detached: true, stdio: "ignore" }).unref();
  },

  async status(layout) {
    const { myLayouts } = await gql(`query { myLayouts { title hashId geometry revisions { hashId title createdAt } } }`);
    const ls = myLayouts.filter(l => !layout || l.hashId === layout);
    for (const l of ls) {
      console.log(`${l.hashId} ${l.title} (${l.geometry})`);
      for (const r of l.revisions) console.log(`  ${r.hashId}  ${r.createdAt}  ${r.title ?? "(not compiled)"}`);
    }
  },

  // Same as Oryx's "Modify layout": starts an editable revision from the latest one.
  async new(layout) {
    const l = await revision(layout, "latest");
    if (!l.revision.hexUrl) return console.log(`latest revision ${l.revision.hashId} is not compiled yet, edit it instead`);
    const { createLayout } = await gql(
      `mutation ($title: String!, $revisionHashId: String!, $geometry: String!, $parentHashId: String, $mcuAlternate: Boolean) { createLayout(title: $title, revisionHashId: $revisionHashId, parentHashId: $parentHashId, geometry: $geometry, mcuAlternate: $mcuAlternate) { hashId revision { hashId } } }`,
      { title: l.title, revisionHashId: l.revision.hashId, parentHashId: layout, geometry: GEOMETRY, mcuAlternate: false });
    console.log(createLayout.revision.hashId);
  },

  // Makes a revision's keys and config match a layout JSON file.
  async apply(layout, rev, file) {
    const target = JSON.parse(readFileSync(file, "utf8")).revision;
    const { revision: current } = await revision(layout, rev);
    const changes = [];
    for (const L of current.layers) L.keys.forEach((k, i) => { if (!same(k, target.layers[L.position].keys[i])) changes.push([L, i]); });
    const configChanged = !same(current.config, target.config);
    console.log(`${changes.length} keys${configChanged ? " and the config" : ""} differ`);
    if (!changes.length && !configChanged) return;
    if (current.hexUrl) return console.log(`${rev} is compiled and can't change: run \`new ${layout}\` first`);
    for (const [L, i] of changes) {
      await gql(`mutation ($hashId: String!, $key: Json!, $position: Int!) { updateKey(hashId: $hashId, keyData: $key, position: $position) { status } }`,
        { hashId: L.hashId, key: target.layers[L.position].keys[i], position: i });
      console.log(`  layer ${L.position} key ${i}`);
    }
    if (configChanged) await gql(`mutation ($hashId: String!, $config: Json!) { updateRevisionConfig(hashId: $hashId, config: $config) { hashId } }`, { hashId: rev, config: target.config });
  },

  // The title is the revision description; Oryx locks it once compiled.
  async compile(layout, rev, title) {
    await gql(`mutation ($hashId: String!, $title: String!) { updateRevisionTitle(hashId: $hashId, title: $title) { hashId } }`, { hashId: rev, title });
    const { compileRevision } = await gql(`mutation ($hashId: String!) { compileRevision(hashId: $hashId) { buildErrorLog } }`, { hashId: rev });
    if (compileRevision.buildErrorLog) return console.log(compileRevision.buildErrorLog);
    for (let i = 0; i < 60 && !(await revision(layout, rev)).revision.hexUrl; i++) await sleep(3000);
    console.log(`compiled ${rev}`);
  },

  // Saves a revision's layout JSON and firmware (both board revisions) next to this script.
  async pull(layout, rev, name) {
    const { title, privacy, revision: r } = await revision(layout, rev);
    if (!r.hexUrl) return console.log(`${rev} is not compiled`);
    const { hexUrl, ...data } = r;
    data.layers = data.layers.map(({ hashId, ...L }) => L);
    const base = join(DIR, `${GEOMETRY}_${layout}_${r.hashId}_${name}`);
    writeFileSync(`${base}.json`, JSON.stringify({ title, privacy, revision: data }, null, 2) + "\n");
    writeFileSync(`${base}.bin`, Buffer.from(await (await fetch(`https://oryx.zsa.io/firmware/${r.hashId}?collate=true`)).arrayBuffer()));
    console.log(`${base}.{json,bin}`);
  },
};

const [cmd, ...args] = process.argv.slice(2);
if (!commands[cmd]) {
  console.log("usage: node oryx.mjs browser | status [layout] | new <layout> | apply <layout> <rev> <file.json> | compile <layout> <rev> <title> | pull <layout> <rev> <name>");
  process.exit(1);
}
await commands[cmd](...args);
