# Sources and snapshot

All repos: `git clone --depth 1 https://gitlab.xfce.org/<namespace>/<project>.git` on 2026-12-14
(shallow: no tags; versions from `meson.build`). Line numbers in `audits/` and `tokens/` refer to these commits.

| Project | Namespace | Commit | Version at commit |
|---------|-----------|--------|-------------------|
| thunar | xfce | `a7451b0` | 4.21.8-dev |
| libxfce4ui | xfce | `cf31155` | 4.21.10-dev |
| libxfce4util | xfce | `7ee1f8a` | 4.21.1-dev |
| xfconf | xfce | `9e7a946` | 4.21.2-dev |
| xfce4-panel | xfce | `4f09a00` | 4.21.3-dev |
| xfce4-settings | xfce | `ae53dc7` | 4.21.3-dev |
| xfce4-appfinder | xfce | `17a49c1` | 4.21.2-dev (counts only) |
| garcon / exo / libxfce4windowing / xfce4-dev-tools | xfce | `70264e0` / `c2e7721` / `372d04f` / `63b333f` | 4.21.0-dev / (not read) / 4.20.7-dev / 4.21.3-dev |
| xfce4-terminal | apps | `99e6491` | 1.2.0-dev |
| mousepad | apps | `d435076` | 0.7.0-dev |
| ristretto | apps | `27196bf` | 0.14.0-dev |
| xfce4-screenshooter | apps | `c314228` | 1.11.4-dev |
| xfce4-taskmanager | apps | `67dc1fd` | 1.6.0-dev |
| parole | apps | `4f7404e` | 4.20.0-dev |
| xfce4-whiskermenu-plugin | panel-plugins | `932bda9` | 2.10.0-dev |
| xfce4-pulseaudio-plugin | panel-plugins | `460dc31` | 0.5.1-dev |
| xfce4-sample-plugin | panel-plugins | `da3fd30` | 0.0.4-dev |
| thunar-archive-plugin | thunar-plugins | `4a27ed5` | 0.6.0-dev |

## Documents read

- https://docs.xfce.org/ (index: no HIG; links to developer.xfce.org API refs for libxfce4util, xfconf, libxfce4ui, libxfce4windowing(ui), exo, garcon, xfce4-panel, thunar, tumbler)
- https://wiki.xfce.org/dev/hig/general, `/dev/hig/panel-plugins`, `/style/strings`, `/design/start`
- https://wiki.xfce.org/releng/4.22/roadmap, `/releng/wayland_roadmap`
- https://www.xfce.org/about/news, `/about/tour420`
- https://docs.xfce.org/contribute/translate/start (Transifex)
- https://specifications.freedesktop.org/icon-naming-spec/latest/ (288 names -> `reference/freedesktop-icon-names.txt`)
- developer.xfce.org API pages: 175 pages of libxfce4ui, libxfce4util, xfconf, xfce4-panel, thunar, libxfce4windowing(ui), garcon crawled 2026-12-14 and compared with the headers (`reference/open-questions.md` #11).
- https://wiki.xfce.org/style/dialog-spacing, `/xfwl4_faq`, `/releng/wayland_roadmap`, `/releng/4.22/roadmap` (2026-12-14, `?do=export_raw`); gitlab.xfce.org REST API (tags, branches, issue search); package indexes archive.ubuntu.com (noble, noble-updates, resolute) and deb.debian.org (trixie, sid); github.com/actions/runner-images README.
- Added clones: xfwm4 `271ad9a` (4.20.0-dev), xfdesktop `3333b3d` (4.21.1-dev), shimmerproject/elementary-xfce `ce92f51`, PapirusDevelopmentTeam/papirus-icon-theme `e37bfc31` (tree listing only).
- Flathub manifests: github.com/flathub/org.xfce.mousepad, org.xfce.ristretto (`master`, 2026-12-14)

## Build verification environment

Fedora 45 container (podman): meson 1.12.1, gtk3 3.24.52, libxfce4ui/xfconf/xfce4-panel/Thunar 4.20.x, vala 0.56.19, PyGObject. `scripts/verify-templates.sh --smoke` built all templates and ran the C app under Xvfb + dbus.
Also built in an ubuntu:24.04 podman container (Xfce 4.18.4, GTK 3.24.41, meson 1.3.2): C, panel-plugin, thunarx, Python lanes and the C smoke run pass; Vala lane cannot (no `.vapi` packaged). Not verified: Arch builds, Xfce < 4.18 runtime behaviour, panel plugin loading inside a live panel, Thunar loading the extension, Orca/AT-SPI behaviour.

## Icon coverage (`reference/icons-adwaita-only.txt`)

Measured 2026-12-14 on Ubuntu 24.04 packages `adwaita-icon-theme 46.0-1`, `elementary-xfce-icon-theme 0.19-1` (plus its bundled Humanity tree): file names of all icons in Adwaita, minus the union of file names in elementary-xfce and Humanity, `-symbolic`/size/extension suffixes stripped (`find`, `sed`, `comm -23`). Papirus, Tela and Adwaita-xfce were not installed (unverified for them).
