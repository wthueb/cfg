import type { ExtensionAPI, ExtensionCommandContext } from "@earendil-works/pi-coding-agent";
import { getAgentDir } from "@earendil-works/pi-coding-agent";
import { readdir, readFile, stat, writeFile } from "node:fs/promises";
import { join } from "node:path";
import { isDeepStrictEqual } from "node:util";

type PackageEntry = string | { source: string; [key: string]: unknown };
type Settings = Record<string, unknown>;
type SettingsChange = { filename: string; settings: Settings; keys: string[] };

const syncSuffix = ".sync.json";
const piSettingsFilename = "settings.json";

function isObject(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function sourceOf(entry: PackageEntry): string {
  return typeof entry === "string" ? entry : entry.source;
}

function parseSettings(content: string, filename: string): Settings {
  let settings: unknown;
  try {
    settings = JSON.parse(content);
  } catch (error) {
    throw new Error(`${filename} contains invalid JSON`, { cause: error });
  }

  if (!isObject(settings)) {
    throw new Error(`${filename} must contain a JSON object`);
  }
  return settings;
}

function packagesOf(settings: Settings, filename: string): PackageEntry[] | undefined {
  const { packages } = settings;
  if (packages === undefined) return undefined;
  if (!Array.isArray(packages) || !packages.every((entry: unknown): entry is PackageEntry => {
    const source = typeof entry === "string" ? entry : isObject(entry) ? entry.source : undefined;
    return typeof source === "string" && !!source.trim();
  })) {
    throw new Error(`${filename} contains an invalid packages value`);
  }
  return packages;
}

function mergeObjects(
  settings: Record<string, unknown>,
  shared: Record<string, unknown>,
): Record<string, unknown> {
  return Object.fromEntries(
    Object.entries({ ...settings, ...shared }).map(([key, value]) => [
      key,
      isObject(settings[key]) && isObject(shared[key])
        ? mergeObjects(settings[key], shared[key])
        : value,
    ]),
  );
}

function mergePiSettings(local: Settings, shared: Settings, manifest: string): Settings {
  const packages = [...(packagesOf(local, piSettingsFilename) ?? [])];
  const sharedPackages = packagesOf(shared, manifest);
  const merged = mergeObjects(local, shared);
  if (sharedPackages === undefined) return merged;

  const existing = new Set(packages.map(sourceOf));
  for (const entry of sharedPackages) {
    const source = sourceOf(entry);
    if (existing.has(source)) continue;
    packages.push(entry);
    existing.add(source);
  }
  return { ...merged, packages };
}

async function readLocalSettings(agentDir: string, filename: string): Promise<Settings | undefined> {
  try {
    return parseSettings(await readFile(join(agentDir, filename), "utf8"), filename);
  } catch (error) {
    if (!isObject(error) || error.code !== "ENOENT") throw error;
    return undefined;
  }
}

async function readConfiguration(agentDir: string): Promise<SettingsChange[]> {
  const entries = await readdir(agentDir, { withFileTypes: true });
  const changes: SettingsChange[] = [];

  for (const entry of entries.sort((a, b) => a.name.localeCompare(b.name))) {
    if (!entry.name.endsWith(syncSuffix)) continue;
    const manifestPath = join(agentDir, entry.name);
    if (!entry.isFile() && !(entry.isSymbolicLink() && (await stat(manifestPath)).isFile())) continue;

    const filename = `${entry.name.slice(0, -syncSuffix.length)}.json`;
    const shared = parseSettings(await readFile(manifestPath, "utf8"), entry.name);
    const local = await readLocalSettings(agentDir, filename);
    const settings = filename === piSettingsFilename
      ? mergePiSettings(local ?? {}, shared, entry.name)
      : mergeObjects(local ?? {}, shared);
    const keys = Object.keys(shared).filter((key) => !isDeepStrictEqual(local?.[key], settings[key]));
    if (local === undefined || keys.length > 0) changes.push({ filename, settings, keys });
  }
  return changes;
}

async function synchronizeSettings(agentDir: string): Promise<SettingsChange[]> {
  const changes = await readConfiguration(agentDir);
  for (const { filename, settings } of changes) {
    await writeFile(join(agentDir, filename), `${JSON.stringify(settings, null, 2)}\n`, { mode: 0o600 });
  }
  return changes;
}

function summarizeChanges(changes: SettingsChange[]): string {
  return changes.map(({ filename, keys }) => keys.length ? `${filename} (${keys.join(", ")})` : filename).join("; ");
}

export default function (pi: ExtensionAPI) {
  let syncQueued = false;
  let syncRunning = false;

  const command = {
    description: "Merge shared settings from *.sync.json files",
    handler: async (_args: string, ctx: ExtensionCommandContext) => {
      if (syncRunning) return;
      syncRunning = true;

      let changes: SettingsChange[];

      try {
        changes = await synchronizeSettings(getAgentDir());
      } catch (error) {
        syncRunning = false;
        ctx.ui.notify(
          `Could not synchronize shared settings: ${error instanceof Error ? error.message : String(error)}`,
          "error",
        );
        return;
      }

      if (changes.length === 0) {
        syncRunning = false;
        ctx.ui.notify("Shared settings are already configured", "info");
        return;
      }

      ctx.ui.notify(`Synchronized shared settings: ${summarizeChanges(changes)}`, "info");
      if (changes.some(({ filename, keys }) => filename === piSettingsFilename && keys.includes("tuiMode"))) {
        ctx.ui.notify("Restart Pi to apply the new tuiMode", "info");
      }

      try {
        await ctx.reload();
      } catch (error) {
        syncRunning = false;
        ctx.ui.notify(
          `Settings were synchronized, but reload failed: ${error instanceof Error ? error.message : String(error)}`,
          "error",
        );
      }
    },
  };

  pi.registerCommand("settings-sync", command);

  pi.on("session_start", async (event, ctx) => {
    if (event.reason !== "startup" || syncQueued) return;

    try {
      const changes = await readConfiguration(getAgentDir());
      if (changes.length === 0) return;

      syncQueued = true;
      ctx.ui.notify(`Synchronizing shared settings: ${summarizeChanges(changes)}`, "info");
      pi.sendUserMessage("/settings-sync", { expandPromptTemplates: true });
    } catch (error) {
      ctx.ui.notify(
        `Could not read shared settings: ${error instanceof Error ? error.message : String(error)}`,
        "error",
      );
    }
  });
}
