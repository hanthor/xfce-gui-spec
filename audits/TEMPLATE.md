# Audit: <App Name>

> **Repo**: gitlab.xfce.org/<namespace>/<project> · **Commit**: `<7+ hex>` (<date>) · **Language**: C/C++/Vala · **Version at commit**: <x.y.z-dev>
> **Audited**: YYYY-MM-DD · **UI**: <N .ui/.glade files | code-built>

Pattern-harvest audit: what the app does, which Xfce conventions it shows,
with `file:line` citations at the stated commit. (Compliance audits of *your*
app: `skills/hig-audit/SKILL.md`.) Shallow clones were used; line numbers are
valid at the commit above only.

## Window architecture

Top 3-4 levels of the main window / plugin:

```
GtkWindow ...
```

## Key patterns

3-8 patterns, each: **What** / **Where** (`file:line`, at least 5 citations
per audit overall) / **Copy it when**.

## Vitals

| Property | Value |
|----------|-------|
| Toolkit / min versions | |
| Settings store | |
| Chrome | menubar / toolbar / header bar |
| Default size | |
| Settings dialog base class | |
| Wayland / X11 | |
| Flatpak on Flathub | |

## Novel findings

Anything surprising or deviating from `reference/hig-wiki.md` /
`skills/xfce-native-ness/SKILL.md`; note whether it looks deliberate.

## Integration checklist

- [ ] New patterns merged into the relevant `components/` or `skills/` file
- [ ] Tokens (spacing/xfconf names) reflected in `tokens/`
- [ ] Listed in `INDEX.md` and `reference/sources.md`
