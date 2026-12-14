# Xfce version and toolkit status (verified 2026-12-14)

**Target: GTK 3.24 + libxfce4ui-2 / libxfce4util-1.0 / libxfconf-0 / libxfce4panel-2.0 / thunarx-3. Write C (or Vala/Python) against the 4.20 API; it also builds on 4.21.x master.**

| Fact | Value | Source (fetched 2026-12-14) |
|------|-------|----------------------------|
| Latest stable series | **Xfce 4.20**, released 2024-12-15 | xfce.org/about/news |
| Stable point releases seen | Thunar 4.20.11 (tag 2026-12-11), xfce4-panel 4.20.8 (2026-07-29) | gitlab.xfce.org tags API; Fedora 45 ships libxfce4ui 4.20.2 / xfce4-panel 4.20.8 / Thunar 4.20.10 |
| Development series | 4.21.x (Thunar 4.21.8, panel 4.21.3, libxfce4ui 4.21.10, xfconf 4.21.2-dev) leading to **Xfce 4.22** | repo `meson.build` versions; tags |
| 4.22 schedule | pre1 + feature/string freeze **2026-12-15**; pre2 + code freeze 2027-01-15; pre3 optional; final date unset | wiki.xfce.org/releng/4.22/roadmap |
| Toolkit in master | `gtk+-3.0 >= 3.24.41`, `glib >= 2.80` (Thunar meson.build:22-23); **all 11 audited repos and the 4.22 dependency list use GTK3** | audits; 4.22 roadmap lists "gtk3 >= 3.24.41" |
| GTK4 | **No GTK4 plan is published; nothing is decided.** Decided/stated by Xfce: GTK3 everywhere in 4.22 (`gtk3 >= 3.24.41` dependency list), X11 is kept (xfwl4 FAQ: "no plans currently to drop support"), the only new component is the Rust compositor xfwl4. Speculation only: any GTK4 migration (a 2021 xfdesktop request #120 and a 2025 xfce4-settings request #595 about listing GTK4 themes are user wishes; xfce4-settings syncs dark mode/colour scheme for GTK4 apps, theme-schedule.c:124,330). Mousepad carries comments about a future GTK+ 4 menubar API (mousepad-window.c:1084) but builds against GTK3.  4.22 roadmap and Wayland roadmap never mention GTK4; no `gtk4` branches in thunar, libxfce4ui, xfce4-panel, xfce4-settings, xfwm4; no relevant issues. A 2022 mailing-list post called GTK4 "a bigger question ... than Wayland" and floated co-maintaining GTK3 (opinion, not roadmap) | wiki roadmaps; GitLab API branch/issue search; mail.xfce.org/pipermail/xfce/2022-March/037541.html |
| Build system | meson everywhere (no autotools in master); 4.22 notes "port to meson in progress" is already reflected in the repos | repos; roadmap |
| exo | being removed: "dependency removed from all core components, final 4.22.0 release" | 4.22 roadmap |
| Wayland (4.20) | "experimental Wayland support for most components"; `startxfce4 --wayland`; xfwm4 does **not** run on Wayland; missing: workspaces, some systray icons, keyboard/mouse settings, area/active-window screenshots | xfce.org/about/tour420 |
| Wayland (4.22) | "stabilization work continues. Reaching X11 feature parity is not yet our target"; unclear which release completes the transition "or if such a transition will happen at all" | wiki.xfce.org/releng/wayland_roadmap (last modified 2026-11-01) |
| Compositor | `xfwl4`, new, "under heavy development, somewhat usable but not stable yet"; xfwm4 stays X11-only; roadmap says smithay rather than wlroots (panel/desktop were ported assuming wlroots) | same; gitlab.xfce.org/xfce/xfwl4 (activity 2026-12-13) |
| New library | **libxfce4windowing** (X11/Wayland window, monitor, workspace abstraction) and libxfce4windowingui; headers in `libxfce4windowing/` | docs.xfce.org; developer.xfce.org |

## What to target

1. New app / plugin / extension: GTK3, C, API floor `>= 4.16` for `XfceGtkActionEntry` and `xfce_titled_dialog_new_with_mixed_buttons`. If you need master-only features (`XfceClipboardManager`, GdkAppLaunchContext spawn), guard with `LIBXFCE4UI_CHECK_VERSION`.
2. Do not use libadwaita/GTK4. A GTK4 Xfce does not exist and, per the sources above, is not planned; Thunar extensions (`thunarx-3`) and panel plugins (API 2.0) would break on a port.
3. Write X11-first, Wayland-safe (`skills/wayland-x11/SKILL.md`).
4. Re-check this page when 4.22 final ships (expected Q1 2027 per press; not an Xfce statement).

## Not verified here

- Whether any private GTK4 experiments exist outside gitlab.xfce.org.
- Exact 4.22 final date: roadmap shows `??.??.??`; The Register's "first prerelease Dec 15, second Jan 15, third optional" repeats the wiki and adds no date.
- That 4.22pre1 was tagged on 2026-12-15: re-checked 2026-12-14 (host clock Mon Dec 14 03:39 UTC): no `4.22` tag in xfce4-panel, thunar or xfce4-dev-tools, the roadmap's `xfce_4.22pre1` coordination page does not exist yet, and the release TODO list is still unchecked. Cannot be confirmed before the date.
