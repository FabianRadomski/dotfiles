import { View, div, svg } from "gpui-kit";
import { h_flex } from "gpui-base";
import { spaces, agents, theme, run, window, keys, shared, setShared, nextCommand } from "herdr";

export default class WorkspaceStatus extends View {
  // Ctrl+1..Ctrl+0 come here (keys.json "layout:my-main": "my-workspace-status.num-N"):
  // the status bar is always shown, unlike the sidebar. With the launcher (my-picker)
  // open they go to it; otherwise they do what the default keys do: show tab N,
  // Ctrl+0 resets zoom. Same as my-terminals-bar does in the my-terminals layout.
  init(_props, cx) {
    setShared("my-picker.open", null); // nothing is open when the bar starts
    cx.spawn(async (cx) => {
      for (;;) {
        const c = await nextCommand();
        const m = /^num-([0-9])$/.exec(c);
        if (!m) continue;
        const n = Number(m[1]);
        if (shared("my-picker.open")) setShared("my-picker.key", { c: `pick-${(n + 9) % 10}`, seq: Date.now() });
        else if (n === 0) run("app.zoom_reset");
        else run("tab.select", { index: n });
      }
    });
  }

  // The palette key as actually bound, not a hardcoded one; without a
  // binding the hint stays useful ("commands") instead of lying.
  hint(t) {
    const mac = window()?.platform === "macos";
    const mod = { cmd: mac ? "⌘" : "Ctrl+", ctrl: mac ? "⌃" : "Ctrl+", shift: mac ? "⇧" : "Shift+", alt: mac ? "⌥" : "Alt+", option: mac ? "⌥" : "Alt+" };
    const b = keys().find((k) => k.section === "global" && k.action === "app.palette");
    const parts = b && b.keys.endsWith("--") ? [...b.keys.slice(0, -2).split("-"), "-"] : b?.keys.split("-");
    const key = parts && parts.map((p) => mod[p.toLowerCase()] ?? p.toUpperCase()).join("");
    return key ? `${key}  commands` : "commands";
  }

  render() {
    const t = theme();
    const space = spaces().find(s => s.active);
    const list = agents();
    const needs = list.filter(a => a.status === "blocked").length;
    const label = (icon, text) => h_flex().gap(6).items_center().child(svg(`mods/workspace-chrome/${icon}.svg`).size(13)).child(text);
    return h_flex().size_full().px(14).gap(16).items_center().bg(t.chrome).border_t(1).border_color(t.border).text_size(11.8).text_color(t.muted)
      .child(label(space?.machine ? "server" : "monitor", space?.machine ?? "This computer"))
      .when(Boolean(space?.branch), el => el.child(label("branch", space.branch)))
      .child(h_flex().gap(6).items_center().child(div().size(6).rounded(3).bg(t.dim)).child(`${list.length} agents`)
        .when(needs > 0, el => el.child(div().text_color(t.blocked).child(`· ${needs} needs you`))))
      .child(div().flex_1())
      .child(div().id("palette").text_color(t.dim).on_click(() => run("app.palette")).child(this.hint(t)));
  }
}
