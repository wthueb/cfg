import { homedir } from "node:os";
import { isAbsolute, relative, sep } from "node:path";
import type { ExtensionAPI, ExtensionContext, SessionEntry, Theme, ThemeColor } from "@earendil-works/pi-coding-agent";
import { stripTerminalSequences, truncateToWidth, visibleWidth } from "@earendil-works/pi-tui";

const activityColors = [
  ["goal", "accent"],
  ["plan-mode", "borderAccent"],
  ["subagent-slash", "toolTitle"],
  ["subagent-slash-text", "toolTitle"],
  ["lsp", "syntaxOperator"],
  ["memory-index", "success"],
  ["mcp-auth", "warning"],
  ["mcp", "muted"],
] as const satisfies readonly (readonly [string, ThemeColor])[];
const idleMcp = /^(?:🔌\s*)?MCP(?: \d+\/\d+|: \d+ servers? enabled(?: \(\d+ (?:connected|disabled)\))*)$/u;

function singleLine(text: string): string {
  return stripTerminalSequences(text).replace(/[\p{Cc}\u2028\u2029]/gu, " ").trim();
}

function workspace(theme: Theme, cwd: string, branch?: string | null, name?: string): string {
  const local = relative(homedir(), cwd);
  const inHome = local !== ".." && !local.startsWith(`..${sep}`) && !isAbsolute(local);
  const path = inHome ? (local ? `~${sep}${local}` : "~") : cwd;
  const git = singleLine(branch ?? "");
  const session = singleLine(name ?? "");
  return theme.fg("mdLink", singleLine(path))
    + (git ? theme.fg("dim", " (") + theme.fg("success", git) + theme.fg("dim", ")") : "")
    + (session ? theme.fg("dim", " • ") + theme.fg("thinkingText", session) : "");
}

function aligned(left: string, right: string, width: number): string {
  if (!right) return truncateToWidth(left, width);
  const leftWidth = visibleWidth(left);
  const rightWidth = visibleWidth(right);
  if (!left || width < 3) {
    const text = truncateToWidth(right, width);
    return " ".repeat(width - visibleWidth(text)) + text;
  }
  const gap = 2;
  const rightLimit = Math.min(rightWidth, width - gap - Math.min(leftWidth, Math.floor((width - gap) / 2)));
  const rightText = truncateToWidth(right, rightLimit);
  const leftText = truncateToWidth(left, width - gap - visibleWidth(rightText));
  return leftText + " ".repeat(width - visibleWidth(leftText) - visibleWidth(rightText)) + rightText;
}

function tokens(count: number): string {
  if (count < 1_000) return String(count);
  if (count < 10_000) return `${(count / 1_000).toFixed(1)}k`;
  if (count < 1_000_000) return `${Math.round(count / 1_000)}k`;
  if (count < 10_000_000) return `${(count / 1_000_000).toFixed(1)}M`;
  return `${Math.round(count / 1_000_000)}M`;
}

function summarize(entries: readonly SessionEntry[]) {
  let input = 0, output = 0, cacheRead = 0, cacheWrite = 0, cost = 0;
  let lastHit: number | undefined;
  for (const entry of entries) {
    const message = entry.type === "message" ? entry.message : undefined;
    const usage = message?.role === "assistant" || message?.role === "toolResult"
      ? message.usage
      : entry.type === "usage" || entry.type === "compaction" || entry.type === "branch_summary"
        ? entry.usage
        : undefined;
    if (!usage) continue;
    input += usage.input;
    output += usage.output;
    cacheRead += usage.cacheRead;
    cacheWrite += usage.cacheWrite;
    cost += usage.cost.total;
    if (message?.role === "assistant") {
      const prompt = usage.input + usage.cacheRead + usage.cacheWrite;
      lastHit = prompt > 0 ? 100 * usage.cacheRead / prompt : undefined;
    }
  }
  return { input, output, cacheRead, cacheWrite, lastHit, cost };
}

function activities(theme: Theme, statuses: ReadonlyMap<string, string>): string {
  return activityColors.flatMap(([key, color]) => {
    const text = singleLine(statuses.get(key) ?? "");
    return !text || (key === "mcp" && idleMcp.test(text)) ? [] : [theme.fg(color, text)];
  }).join(theme.fg("dim", " · "));
}

function quota(theme: Theme, raw: string): string {
  const text = singleLine(raw);
  if (!text) return "";
  if (text.startsWith("usage err:")) return theme.fg("error", text);
  return text.split(/(\d+(?:\.\d+)?%| · )/u).map((part, index) =>
    part ? theme.fg(index % 2 === 0 ? "muted" : part === " · " ? "dim" : "borderAccent", part) : "",
  ).join("");
}

function gateway(theme: Theme, raw: string): string {
  const text = singleLine(raw);
  if (!text) return "";
  return text.split(/\s{2,}/u).map((part) => {
    if (part.startsWith("⚠") || /unavailable|last known/u.test(part)) return theme.fg("warning", part);
    return part.split(/(\$[\d,.]+|∞)/u).map((piece, index) =>
      piece ? theme.fg(index % 2 === 0 ? "muted" : "mdCode", piece) : "",
    ).join("");
  }).join(theme.fg("dim", " · "));
}

function usageStats(
  summary: ReturnType<typeof summarize>,
  context: ReturnType<ExtensionContext["getContextUsage"]>,
  model: ExtensionContext["model"],
  subscription: boolean,
  auto: boolean,
  theme: Theme,
): string {
  const { input, output, cacheRead, cacheWrite, lastHit, cost } = summary;
  const fields = [
    input ? theme.fg("toolTitle", `↑${tokens(input)}`) : "",
    output ? theme.fg("syntaxOperator", `↓${tokens(output)}`) : "",
    cacheRead ? theme.fg("muted", `R${tokens(cacheRead)}`) : "",
    cacheWrite ? theme.fg("muted", `W${tokens(cacheWrite)}`) : "",
    lastHit !== undefined && (cacheRead || cacheWrite) ? theme.fg("muted", `CH${lastHit.toFixed(1)}%`) : "",
  ].filter(Boolean);
  if (cost || subscription) {
    fields.push(theme.fg("mdCode", `$${cost.toFixed(3)}`) + (subscription ? theme.fg("dim", " (sub)") : ""));
  }
  const window = context?.contextWindow ?? model?.contextWindow;
  if (window) {
    const percent = context ? context.percent : 0;
    const value = `${percent === null ? "?" : `${percent.toFixed(1)}%`}/${tokens(window)}`;
    const color = (percent ?? 0) > 90 ? "error" : (percent ?? 0) > 70 ? "warning" : "text";
    fields.push(theme.fg(color, value) + (auto ? theme.fg("dim", " (auto)") : ""));
  }
  return fields.join(" ");
}

export default function (pi: ExtensionAPI) {
  let enabled = true;

  function install(ctx: ExtensionContext) {
    if (ctx.mode !== "tui" || !enabled) return;
    ctx.ui.setFooter((tui, theme, footerData) => {
      const unsubscribe = footerData.onBranchChange(() => tui.requestRender());
      const session = ctx.sessionManager;
      let stats: { leaf: ReturnType<typeof session.getLeafId>; summary: ReturnType<typeof summarize> } | undefined;
      let window: { leaf: ReturnType<typeof session.getLeafId>; model: typeof ctx.model; context: ReturnType<typeof ctx.getContextUsage> } | undefined;
      return {
        dispose: unsubscribe,
        invalidate() {},
        render(width) {
          if (width <= 0) return [];
          const leaf = session.getLeafId();
          const model = ctx.model;
          if (!stats || stats.leaf !== leaf) stats = { leaf, summary: summarize(session.getEntries()) };
          if (!window || window.leaf !== leaf || window.model !== model) window = { leaf, model, context: ctx.getContextUsage() };

          const name = model?.id ?? "no-model";
          const thinking = ctx.thinkingLevel ?? "off";
          const modelText = singleLine(model?.reasoning ? `${name} • ${thinking === "off" ? "thinking off" : thinking}` : name);
          const borderColor = ctx.ui.getEditorText().trimStart().startsWith("!")
            ? theme.getBashModeBorderColor()
            : theme.getThinkingBorderColor(thinking);
          const subscription = !!model && (model.provider === "kimi-coding" || (
            ctx.modelRegistry.isUsingOAuth(model) && ctx.modelRegistry.getProvider(model.provider)?.auth.oauth?.isSubscription === true
          ));
          const status = footerData.getExtensionStatuses();
          const place = workspace(theme, session.getCwd(), footerData.getGitBranch(), session.getSessionName());
          const counts = usageStats(stats.summary, window.context, model, subscription, pi.getSettings().compaction?.enabled ?? true, theme);
          const extra = activities(theme, status);
          return [
            aligned(place, borderColor(modelText), width),
            aligned(counts, model?.provider === "sf-llm-gateway"
              ? gateway(theme, status.get("sf-llm-gateway") ?? "")
              : quota(theme, status.get("usage") ?? ""), width),
            ...(extra ? [truncateToWidth(extra, width)] : []),
          ];
        },
      };
    });
  }

  pi.on("session_start", (_event, ctx) => install(ctx));
  pi.registerCommand("compact-footer", {
    description: "Turn the custom footer on or off",
    handler: async (args, ctx) => {
      if (ctx.mode !== "tui") return;
      switch (args.trim()) {
        case "on":
          enabled = true;
          install(ctx);
          break;
        case "off":
          enabled = false;
          ctx.ui.setFooter(undefined);
          break;
        default:
          ctx.ui.notify("Use /compact-footer on or off.", "info");
      }
    },
  });
}
