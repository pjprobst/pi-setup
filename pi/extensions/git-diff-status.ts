import type { ExtensionAPI, ExtensionContext } from "@earendil-works/pi-coding-agent";

export default function (pi: ExtensionAPI) {
  const countFormat = new Intl.NumberFormat();

  async function refresh(ctx: ExtensionContext) {
    if (ctx.mode !== "tui") return;
    const result = await pi.exec(
      "git", ["diff", "--no-ext-diff", "--no-textconv", "--no-relative", "--numstat", "HEAD", "--"],
      { cwd: ctx.cwd, timeout: 2000, maxBuffer: 2 * 1024 * 1024 },
    );
    if (result.code !== 0) {
      ctx.ui.setStatus("git-diff", undefined);
      return;
    }

    let added = 0;
    let deleted = 0;
    for (const row of result.stdout.split("\n")) {
      const [a, d] = row.split("\t", 2);
      added += Number(a) || 0;
      deleted += Number(d) || 0;
    }

    const theme = ctx.ui.theme;
    const label = theme.fg("muted", "diff") + theme.fg("dim", " · ");
    const total = added + deleted;
    if (total === 0) {
      ctx.ui.setStatus("git-diff", label + theme.fg("dim", "0 lines"));
      return;
    }

    const insertions = theme.style(`+${countFormat.format(added)}`, {
      fg: added > 0 ? "success" : "dim", bold: added > 0,
    });
    const deletions = theme.style(`−${countFormat.format(deleted)}`, {
      fg: deleted > 0 ? "error" : "dim", bold: deleted > 0,
    });
    const barWidth = 8;
    const addedWidth = Math.min(
      deleted > 0 ? barWidth - 1 : barWidth,
      Math.max(added > 0 ? 1 : 0, Math.round(barWidth * added / total)),
    );
    const bar = theme.fg("success", "━".repeat(addedWidth))
      + theme.fg("error", "━".repeat(barWidth - addedWidth));
    ctx.ui.setStatus("git-diff", `${label}${insertions} ${deletions} ${bar}`);
  }

  pi.on("session_start", (_, ctx) => refresh(ctx));
  pi.on("agent_settled", (_, ctx) => refresh(ctx));
}
