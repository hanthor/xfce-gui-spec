# What official Xfce UI guidance exists

**Xfce has no complete Human Interface Guidelines.** The official material is five wiki pages, all incomplete (verified 2026-12-14; `?do=export_raw` copies read):

| Page | Covers | Status |
|------|--------|--------|
| `wiki.xfce.org/dev/hig/general` | defers to **GNOME HIG 2.0** (developer.gnome.org/hig-book/2.32) plus a checklist by Jannis Pohlmann: Applications menu, notification area, windows, primary/utility windows | "meant as an inspiration and a place to start" |
| `wiki.xfce.org/dev/hig/panel-plugins` (+ `/proposed`) | panel plugin UI: button/input/monitor archetypes, orientation, sizing, padding, tooltips, context menu, properties dialog | "for reference and most probably for new plugins"; Gtk+ 2-era wording |
| `wiki.xfce.org/style/strings` | capitalisation, punctuation, voice, settings-dialog text, `XfceTitledDialog` subtitle, checkbox/label/tooltip rules | "of course not yet complete" |
| `wiki.xfce.org/style/dialog-spacing` | informal dialog spacing: border 6, notebook page 12, vbox 6, hbox 12, table 12/6, indent 12 (4.6 GTK2 settings dialogs) | "informal mini-HIG"; see `tokens/spacing.md` |
| `wiki.xfce.org/design/start` | colour palette, application icon sizes/margins/borders/corners, rDNS naming | current for icons |

Everything else in this repository that looks like a rule (18 group spacing, ctrl+shift in terminals, default-off CSD; 6/12 spacing is backed by `style/dialog-spacing`) is **derived** from real code in `audits/`, from libxfce4ui/xfce4-panel headers, and from `docs.xfce.org` API docs. Treat derived rules as strong conventions, not specifications. Where an app contradicts a rule the audit says so.

## Condensed checklist from `dev/hig/general`

Applications menu: one category per app; one entry per sub-app of a suite; name = "Application Name" (or "Name FunctionalDescription"); no "Xfce"/"GTK+" or technical detail; imperative tooltip with the most important tasks.
Notification area: one icon; no animation (except error blink); default action on double-click/Space; menu on right-click or Shift+F10; Alt+Enter opens Properties.
Windows: titled uniquely, no version numbers; no own borders; modal only when needed with a way out; never system-modal; click-to-focus, point-to-focus and keyboard focus (Alt+Tab); show early, load after; hide promptly on close.
Primary windows: appear in the window list; title = document basename (path in statusbar if important); "Unsaved <type>" before first save; `*` prefix when modified; app name for non-document apps; prefer SDI.
Utility windows: not in the window list unless the only window; raised with the primary window; **apply settings instantly** (no OK/Apply, except slow or simultaneous changes).

## Where the other rules live

| Topic | File |
|-------|------|
| strings | `tokens/strings.md` |
| panel plugin | `components/panel-plugin.md`, `tokens/spacing.md` |
| icons | `tokens/icons.md` |
| spacing | `tokens/spacing.md` (derived) |
