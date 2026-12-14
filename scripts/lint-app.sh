#!/bin/bash
# lint-app.sh — automatable Xfce-conventions lint for a GTK3 app, panel plugin or
# Thunar extension (C, C++, Vala, Python, GtkBuilder/Glade). The rest of the audit
# needs skills/hig-audit/SKILL.md.
#
# Usage: scripts/lint-app.sh [--all] [--net] [path-to-app-source]      (default: .)
#   --all  print every hit (default: the first few per rule; the per-rule count is always exact)
#   --net  also HEAD-check metainfo project URLs (needs network; off by default)
# Exit : 0 = clean (notes allowed), 1 = findings
# A deliberate exception: put `lint-ignore: <rule>` in a comment on the same line
# (rules: colour spacing deprecated i18n).
# Notes (·) are advisory and never fail the run; findings (✗) do.
set -uo pipefail

NET=0; ALL=0; TARGET=.
while [ $# -gt 0 ]; do
  case "$1" in
    --net) NET=1 ;;
    --all) ALL=1 ;;
    -*) echo "unknown option: $1" >&2; exit 2 ;;
    *) TARGET="$1" ;;
  esac
  shift
done
SPEC_DIR="$(cd "$(dirname "$0")/.." && pwd)"
fail=0
finding() { fail=1; tally 1; printf '  ✗ %s\n' "$1"; }
note() { printf '  · %s\n' "$1"; }
CUR=""; SUMMARY=""
section() { CUR="$1"; printf '\n== %s ==\n' "$1"; }
sup() { grep -v "lint-ignore: *$1" || true; }   # drop lines carrying a lint-ignore for rule $1
tally() { SUMMARY="$SUMMARY
  $(printf '%5d' "$1")  $CUR"; }

cd "$TARGET" || { echo "cannot cd to $TARGET" >&2; exit 2; }

code=(--include='*.c' --include='*.cpp' --include='*.h' --include='*.vala' --include='*.py')
ui=(--include='*.ui' --include='*.glade' --include='*.xml' --include='*.css')
excl=(--exclude-dir=build --exclude-dir=_build --exclude-dir=.git --exclude-dir=po --exclude-dir=node_modules --exclude-dir=subprojects --exclude-dir=tests --exclude-dir=test)
g() { grep -rnE "$@" "${excl[@]}" . 2>/dev/null; }

has() { local out; out=$(g "$@"); [ -n "$out" ]; }   # no SIGPIPE with pipefail

report_hits() { # $1=hits $2=advice $3=max-lines
  if [ -n "$1" ]; then
    fail=1
    local cap="${3:-10}"; [ "$ALL" = 1 ] && cap=100000
    tally "$(printf '%s\n' "$1" | wc -l)"
    printf '%s\n' "$1" | head -"$cap" | sed 's/^/  ✗ /'
    [ "$(printf '%s\n' "$1" | wc -l)" -gt "${3:-10}" ] && echo "    … $(( $(printf '%s\n' "$1" | wc -l) - ${3:-10} )) more"
    echo "      → $2"
  else
    echo "  ok"
  fi
}

section "Build system and toolkit"
if [ -f meson.build ]; then echo "  ok (meson.build)"; else note "no meson.build at top level (Xfce repos are all meson now)"; fi
leftovers=$(find . -maxdepth 2 \( -name configure.ac -o -name configure.ac.in -o -name Makefile.am -o -name autogen.sh \) -not -path './build/*' -not -path './.git/*' 2>/dev/null)
[ -n "$leftovers" ] && finding "autotools files present: $(echo "$leftovers" | tr '\n' ' ') (Xfce moved to meson; keep only if you must support old releases)"
hits=$( { grep -rnE "dependency\( *'(gtk4|libadwaita-1)'|gtk4_dep|adwaita\.h|import Adw|gi\.require_version\( *.Adw." --include='meson.build' --include='*.c' --include='*.vala' --include='*.py' "${excl[@]}" . 2>/dev/null
         grep -rnE '<requires lib="gtk" version="4' --include='*.ui' "${excl[@]}" . 2>/dev/null; } | head -20)
report_hits "$hits" "Xfce apps target GTK 3.24 + libxfce4ui (see reference/version-status.md); GTK4/libadwaita is not an Xfce platform" 8
if [ -f meson.build ] && ! grep -qE "gtk\+-3\.0|gtk3" meson.build; then note "meson.build does not mention gtk+-3.0"; fi

section "Deprecated or removed API"
dep='xfce_titled_dialog_new_with_buttons|xfce_titled_dialog_create_action_area|XfceSMClient|xfce_sm_client|xfce_spawn_on_screen|xfce_spawn_command_line_on_screen|xfce_gtk_menu_append_seperator|xfconf_g_property_bind_gdk(color|rgba)|GtkStatusIcon|gtk_status_icon|GTK_STOCK|gtk_stock_|GtkHBox|GtkVBox|gtk_hbox_new|gtk_vbox_new|(^|[^_a-z])gtk_image_menu_item_new|GtkUIManager|gtk_ui_manager|GtkActionGroup|gtk_action_group|(^|[^A-Za-z])GtkActionEntry|(^|[^A-Za-z])GtkAction\b|gtk_dialog_get_action_area|xfce_gtk_dialog_get_action_area|gtk_widget_(override|modify)_[a-z_]+|[.](override|modify)_(color|background_color|font|cursor|symbolic_color|fg|bg|base|text) *[(]|gtk_style_context_get_(background_color|border_color|font)|[.]get_(background_color|border_color|font) *[(]|gtk_widget_(get_style|reset_rc_styles)|gtk_rc_[a-z_]+|Gtk[.]rc_[a-z_]+|gtk_style_(new|copy|attach)'
hits=$(g "$dep" "${code[@]}" "${ui[@]}" | grep -vE '^\./[^:]*:[0-9]+:\s*(//|/?\*|#)' | sup deprecated)
report_hits "$hits" "replace: XfceTitledDialog mixed_buttons, XfceSessionClient/GApplication, xfce_spawn, GtkStatusIcon -> StatusNotifier/panel plugin, GtkAction* -> XfceGtkActionEntry (components/action-entry.md); override_*/modify_* style calls (deprecated since GTK 3.16/3.0) -> a GtkCssProvider on the widget plus a style class" 15

section "Window chrome"
hits=$(g "GtkHeaderBar|gtk_header_bar_new|gtk_window_set_titlebar|use-header-bar" "${code[@]}" "${ui[@]}")
if [ -n "$hits" ]; then
  if has "gtk-dialogs-use-header|DialogsUseHeader|use-csd|use_csd|misc-use-csd|client-side-decorations" "${code[@]}" "${ui[@]}"; then
    echo "  ok (header bar present and gated by a preference)"
  else
    printf '%s\n' "$hits" | head -5 | sed 's/^/  ✗ /'; fail=1; tally 1
    echo "      → Xfce default is menubar+toolbar with server-side decorations; gate header bars behind a default-off pref (components/header-bar-csd.md)"
  fi
else
  echo "  ok (no GtkHeaderBar)"
fi
if has "gtk_application_window_new|GtkApplicationWindow|gtk_window_new|GtkWindow|Gtk.Window" "${code[@]}" "${ui[@]}" \
   && ! has "gtk_menu_bar_new|GtkMenuBar|Gtk.MenuBar|menubar|MenuBar" "${code[@]}" "${ui[@]}"; then
  note "no menubar found in a GtkWindow app (skip if this is a panel plugin, dialog tool or single-purpose utility)"
fi

section "Settings storage"
if has "g_settings_new|GSettings|gtk_application_set_app_menu" "${code[@]}" && ! has "g_keyfile_settings_backend_new" "${code[@]}"; then
  note "GSettings used without a keyfile backend: Xfce has no dconf dependency; prefer Xfconf (skills/settings-storage/SKILL.md)"
else
  echo "  ok"
fi
hits=$(g "xfconf_channel_(get|new)(_with_property_base)? *\(\s*\"[^\"]*[^A-Za-z0-9_\"<>-][^\"]*\"" "${code[@]}")
report_hits "$hits" "channel names may contain only A-Z a-z 0-9 - _ (tokens/xfconf-naming.md)" 8
hits=$(g "xfconf_(channel_(get|set)_[a-z_]+|g_property_bind) *\([^,]+, *\"[^\"/][^\"]*\"" "${code[@]}")
report_hits "$hits" "Xfconf property names must start with / (e.g. \"/show-toolbar\")" 8
if has "xfconf_channel_(get|new)" "${code[@]}" && ! has "xfconf_init|XFCE_PANEL_PLUGIN_REGISTER|thunar_extension_initialize|Xfconf\.init" "${code[@]}"; then
  finding "Xfconf used but xfconf_init() never called (panel plugins and Thunar extensions are initialised by the host)"
fi
hits=$(g "GTK_RESPONSE_APPLY|\"_?Apply\"|_\(\"_?Apply\"\)" "${code[@]}" "${ui[@]}")
if [ -n "$hits" ]; then printf '%s\n' "$hits" | head -4 | sed 's/^/  · /'; note "Apply button: Xfce settings dialogs apply instantly; only keep Apply for slow or atomic changes (wiki dev/hig/general)"; fi

section "Dialogs"
hits=$(g "gtk_dialog_new_with_buttons *\(\s*(_\()?\"[^\"]*(Preferences|Settings|Configuration)" "${code[@]}")
report_hits "$hits" "settings dialogs should be XfceTitledDialog with a subtitle (components/titled-dialog.md)" 6

section "Panel plugin / Thunar extension specifics"
if ! has "XFCE_PANEL_PLUGIN_REGISTER|thunar_extension_initialize" "${code[@]}"; then echo "  (not a panel plugin or Thunar extension)"; fi
if has "XFCE_PANEL_PLUGIN_REGISTER" "${code[@]}"; then
  echo "  panel plugin detected"
  has "xfce_panel_plugin_get_nrows" "${code[@]}" || finding "plugin never calls xfce_panel_plugin_get_nrows (multi-row panels, wiki HIG 'number of rows')"
  has "size-changed" "${code[@]}" || finding "no size-changed handler"
  has "xfce_panel_plugin_add_action_widget" "${code[@]}" || finding "no xfce_panel_plugin_add_action_widget (right-click menu must work on the whole plugin)"
  has "gtk_event_box_set_visible_window" "${code[@]}" || note "no invisible eventbox (needed for transparent panels if you use GtkEventBox)"
  dfiles=$(find . \( -name '*.desktop' -o -name '*.desktop.in' \) -not -path './build/*' -not -path './_build/*' -print0 2>/dev/null | xargs -0 grep -lE "X-XFCE-PanelPlugin" 2>/dev/null)
  if [ -z "$dfiles" ]; then finding "no plugin .desktop file with Type=X-XFCE-PanelPlugin"; else
    while IFS= read -r d; do
      for k in X-XFCE-Module X-XFCE-API; do grep -q "^$k=" "$d" || finding "$d lacks $k"; done
      grep -q "^X-XFCE-API=2.0" "$d" || finding "$d: X-XFCE-API should be 2.0"
    done <<< "$dfiles"
  fi
fi
if has "thunar_extension_initialize" "${code[@]}"; then
  echo "  thunar extension detected"
  for fn in thunar_extension_shutdown thunar_extension_list_types; do
    has "$fn" "${code[@]}" || finding "missing $fn"
  done
fi

section "Display server (X11/Wayland)"
x11files=$(grep -rlE "gdk_x11_|GDK_WINDOW_XID|GDK_WINDOW_XDISPLAY|GDK_DISPLAY_XDISPLAY|GtkPlug|GtkSocket|gtk_plug_|gtk_socket_" "${code[@]}" "${excl[@]}" . 2>/dev/null)
bad=""
x11opt=0; grep -qE "get_option\( *'x11'|enable_x11" meson.build 2>/dev/null && x11opt=1
for f in $x11files; do
  case "$f" in *x11*) continue;; esac   # files named *x11* are the X11 backend by convention
  grep -qE "GDK_IS_X11_DISPLAY|GDK_IS_X11_WINDOW|GDK_IS_X11|ENABLE_X11|HAVE_X11|GDK_BACKEND" "$f" && continue
  if [ "$x11opt" = 1 ]; then note "$f: raw X11 calls, project has an x11 build option (check they sit behind it)"; else bad="$bad$f:1: raw X11 call without display guard\n"; fi
done
report_hits "$(printf '%b' "$bad" | sed '/^$/d')" "guard with GDK_IS_X11_DISPLAY (gdk_display_get_default ()) and degrade on Wayland (skills/wayland-x11/SKILL.md)" 8

section "Hardcoded colours"
# (1) literals in CSS/UI/code: #rrggbb, rgb()/rgba(). A cairo call whose first argument is a variable
#     (cr.set_source_rgba(fg.red, ...)) takes theme-derived channels: not a hardcode.
hits1=$(g "#[0-9a-fA-F]{6}\b|#[0-9a-fA-F]{3}\b[^0-9a-zA-Z]|rgba?\(" --include='*.css' --include='*.ui' --include='*.glade' --include='*.c' --include='*.vala' --include='*.py' | grep -vE '@|&#|\.c:[0-9]+:\s*(/\*|\*|//)|g_strdup|#include|#define|#if|#else|#endif|#pragma|\.svg' | grep -E '#[0-9a-fA-F]{6}|rgba?\(' | grep -vE 'xml version|<!--|rgba\(0, *0, *0, *0\)' \
  | grep -vE 'set_source_rgba?[[:space:]]*\([[:space:]]*[A-Za-z_*(]' \
  | awk -F: '$1 ~ /\.(c|cpp|vala|py|h)$/ { if (tolower($0) !~ /color|background|css|style|rgba/) next } { print }')
# (2) Python/Vala constants: quoted "#rrggbb", (0x2E / 255, ...) tuples, (0.18, 0.36, 0.89) float tuples on a
#     constant or colour-named line, Gdk.RGBA(1, 0, 0, 1) and set_source_rgb(0.1, ...) with numeric literals.
numf='[0-9]*\.?[0-9]+'
ch="(0[xX][0-9a-fA-F]{1,2}([[:space:]]*/[[:space:]]*255(\.0*)?)?|[0-9]+(\.[0-9]+)?[[:space:]]*/[[:space:]]*255(\.0*)?)"
fl="(0|1|0?\.[0-9]+|1\.0*)"
hits2=$( { grep -rnE "[\"']#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?[\"']" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
           grep -rnE "\([[:space:]]*${ch}[[:space:]]*,[[:space:]]*${ch}[[:space:]]*,[[:space:]]*${ch}" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
           grep -rnE "(^|[^A-Za-z_])([A-Z][A-Z0-9_]*|[a-z_]*(colou?r|rgba?|fg|bg)[a-z_]*)[[:space:]]*(:[^=]+)?=[[:space:]]*\([[:space:]]*${fl}[[:space:]]*,[[:space:]]*${fl}[[:space:]]*,[[:space:]]*${fl}[[:space:]]*(,[[:space:]]*${numf})?[[:space:]]*\)" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
           grep -rnE "Gdk\.RGBA[[:space:]]*\([[:space:]]*(${numf}[[:space:]]*,|\)[[:space:]]*\{)|set_source_rgba?[[:space:]]*\([[:space:]]*[0-9.]" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
         } | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(#|//)')
hits=$(printf '%s\n%s\n' "$hits1" "$hits2" | sed '/^$/d' | sort -t: -k1,1 -k2,2n -u | sup colour)
report_hits "$hits" "use theme colours (GtkStyleContext lookups / named colours like @theme_fg_color); never hard-code (tokens/icons.md palette is for icon art only). Channels read from a GdkRGBA or style context are fine; a deliberate fixed colour (e.g. a data-plot hue) needs a 'lint-ignore: colour' comment" 8

section "Spacing off the 3/6/12/18 scale"
# Allowed: 0 1 2 3 6 12 18 (1/2 = panel-plugin borders, 3 tolerated; tokens/spacing.md, reference/core-app-conventions.md).
# C: gtk_box_new, gtk_grid_set_*_spacing, set_border_width, set_margin_*. Python and Vala: kwargs/properties
# (spacing=8, margin_top: 10), set_*(n) calls, Box(orientation, n), pack_start(.., n). GtkBuilder: spacing/margin properties.
spc=$( { grep -rnoE "(gtk_box_new|gtk_grid_set_(row|column)_spacing|gtk_box_set_spacing|gtk_container_set_border_width|gtk_widget_set_margin_[a-z]+)[[:space:]]*\([^,]+,[[:space:]]*[0-9]+[[:space:]]*\)" --include='*.c' --include='*.cpp' --include='*.h' "${excl[@]}" . 2>/dev/null
         grep -rnoE "set_(spacing|row_spacing|column_spacing|border_width|margin(_[a-z]+)?)[[:space:]]*\([[:space:]]*[0-9]+[[:space:]]*\)" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
         grep -rnoE "\b(spacing|row_spacing|column_spacing|border_width|margin|margin_(top|bottom|start|end|left|right))[[:space:]]*[=:][[:space:]]*[0-9]+\b" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
         grep -rnoE "name=\"(spacing|row_spacing|column_spacing|border_width|margin(_[a-z]+)?)\">[0-9]+<" --include='*.ui' --include='*.glade' "${excl[@]}" . 2>/dev/null
         grep -rnoE "Box(\.new)?[[:space:]]*\([[:space:]]*[A-Za-z_.]+,[[:space:]]*[0-9]+[[:space:]]*\)" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
         grep -rnoE "pack_(start|end)[[:space:]]*\(.*,[[:space:]]*[0-9]+[[:space:]]*\)" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null
       } | sort -t: -k1,1 -k2,2n -u \
         | awk -F: '{ t=$0; sub(/^[^:]*:[^:]*:/, "", t); n=t; gsub(/[^0-9]+/, " ", n); m=split(n, a, " "); v=a[m]; if (v !~ /^(0|1|2|3|6|12|18)$/) print $0 }')
# lint-ignore needs the whole source line: re-read it
spc=$(printf '%s\n' "$spc" | sed '/^$/d' | while IFS=: read -r f l rest; do
        src=$(sed -n "${l}p" "$f"); case "$src" in *"lint-ignore: spacing"*) ;; *) printf '%s:%s:%s\n' "$f" "$l" "$rest" ;; esac
      done)
report_hits "$spc" "allowed: 0 1 2 3 6 12 18 (6 related controls, 12 column/indent/dialog border, 18 between groups; tokens/spacing.md). Panel plugins that need 4 (XFCE_PANEL_PLUGIN_ICON_PADDING): add a 'lint-ignore: spacing' comment" 8

section "Strings and i18n"
hits_c=$(g "(gtk_label_new|gtk_button_new_with_label|gtk_button_new_with_mnemonic|gtk_check_button_new_with_(label|mnemonic)|gtk_window_set_title|gtk_widget_set_tooltip_text|gtk_menu_item_new_with_(label|mnemonic)) *\(\s*[a-z_>()-]*,? *\"[^\"]*[A-Za-z]{3}[^\"]*\"" --include='*.c' --include='*.cpp' --include='*.h' | grep -vE '_\(|N_\(|C_\(|Q_\(' | grep -vE '\("[a-z0-9_.:-]+"\)')
# Python and Vala: label=/title=/text=/tooltip_text= kwargs and properties, set_label/set_text/set_title/set_markup/
# set_tooltip_text/set_placeholder_text calls, Gtk.Label.new / Button.new_with_*, with a literal that is not wrapped
# in _()/N_()/C_()/gettext(). Identifier-like literals (icon names, css classes) are skipped.
i18n_call="((set_(label|text|title|subtitle|markup|tooltip_text|tooltip_markup|placeholder_text|secondary_text)|Label\.new|[A-Za-z]*(Button|MenuItem)\.(new_)?with_(label|mnemonic)|Gtk\.Label)[[:space:]]*\(|\b(label|title|subtitle|text|tooltip_text|tooltip_markup|placeholder_text|secondary_text)[[:space:]]*[=:][[:space:]]*)[[:space:]]*[a-z]?[\"'][^\"']*[A-Za-z]{3}[^\"']*[\"']"
hits_s=$(grep -rnE "$i18n_call" --include='*.py' --include='*.vala' "${excl[@]}" . 2>/dev/null \
  | grep -vE '^[^:]+:[0-9]+:[[:space:]]*(#|//)' \
  | grep -vE "(\b_|N_|C_|Q_|gettext|ngettext|pgettext|dgettext)[[:space:]]*\(" \
  | grep -vE "[=:(][[:space:]]*[a-z]?[\"'][a-z0-9_.:/-]+[\"']")
# markup-only literals ("<big><b>{title}</b></big>") carry no words: re-test with tags and {placeholders} stripped
hits_s=$(printf '%s\n' "$hits_s" | sed '/^$/d' | while IFS= read -r l; do
           t=$(printf '%s' "$l" | sed -E 's/<[^>]*>//g; s/\{[^}]*\}//g')
           printf '%s' "$t" | grep -qE "$i18n_call" && printf '%s\n' "$l"
         done)
hits=$(printf '%s\n%s\n' "$hits_c" "$hits_s" | sed '/^$/d' | sup i18n)
report_hits "$hits" 'wrap user-visible strings: C/Vala _("…") / N_("…"); Python _("…") from gettext.gettext, with gettext.bindtextdomain/textdomain set up (skills/i18n/SKILL.md)' 10
if has "(^|[^A-Za-z0-9_])_\(" "${code[@]}" && ! has "xfce_textdomain|bindtextdomain|textdomain\(|GETTEXT_PACKAGE|gettext\.install|Intl\." "${code[@]}" --include=meson.build; then
  finding "strings are translatable but no xfce_textdomain/bindtextdomain call"
fi
if has '\.\.\.' --include='*.ui' --include='*.glade' && has "…" --include='*.ui' --include='*.glade' "${code[@]}"; then
  note "mixes '...' and '…' (Xfce itself uses '...'; pick one per app)"
fi
hits=$(g "gtk_check_button_new_with_(label|mnemonic) *\( *_\(\"Enable |Gtk.CheckButton.with_mnemonic *\( *_\(\"Enable " "${code[@]}" | head -5)
[ -n "$hits" ] && { printf '%s\n' "$hits" | sed 's/^/  · /'; note "checkbox text starting with 'Enable' (wiki strings guide: prefer 'Use'/'Show')"; }

section "Desktop files"
dfiles=$(find . \( -name '*.desktop' -o -name '*.desktop.in' \) -not -path './build/*' -not -path './_build/*' -not -path './.git/*' 2>/dev/null)
if [ -n "$dfiles" ]; then
  while IFS= read -r d; do
    grep -q "^Type=X-XFCE-PanelPlugin" "$d" && continue
    grep -q '^\[Desktop Entry\]' "$d" || continue   # data files that merely share the extension (colour schemes...)
    for k in Name Exec Icon Categories; do grep -qE "^_?$k(\[[^]]+\])?=" "$d" || finding "$d lacks $k="; done
    grep -q "^StartupNotify=true" "$d" || note "$d: no StartupNotify=true"
    grep -q "^StartupWMClass=" "$d" || note "$d: no StartupWMClass= (panel and task list group windows by it; set it to the window's real class, find it with: xprop WM_CLASS, click the window; skills/wayland-x11/SKILL.md)"
    grep -qE "^Name=.*(Xfce|GTK)" "$d" && finding "$d: Name contains Xfce/GTK (wiki dev/hig/general)"
    if command -v desktop-file-validate >/dev/null 2>&1; then
      tmpd=$(mktemp -d); sed -E 's/^_(Name|Comment|GenericName|Keywords)/\1/' "$d" > "$tmpd/check.desktop"
      out=$(desktop-file-validate "$tmpd/check.desktop" 2>&1 | grep -v "hint:" | sed "s#$tmpd/check.desktop#$d#" | head -3); rm -rf "$tmpd"
      [ -n "$out" ] && finding "desktop-file-validate: $out"
    fi
  done <<< "$dfiles"
else
  echo "  (no .desktop files)"
fi

section "AppStream metainfo"
mfiles=$(find . \( -name '*.metainfo.xml' -o -name '*.appdata.xml' -o -name '*.metainfo.xml.in' -o -name '*.appdata.xml.in' \) -not -path './build/*' -not -path './_build/*' -not -path './.git/*' -not -path './po/*' 2>/dev/null)
if [ -z "$mfiles" ]; then
  note "no metainfo file: needed for software centres, Flatpak and distro packaging (skills/packaging/SKILL.md)"
else
  mhits=""
  while IFS= read -r m; do
    # screenshots served from the project's own repo (raw URLs) must name a file that is in the tree
    while IFS= read -r nu; do
      [ -n "$nu" ] || continue
      ln="${nu%%:*}"; u="${nu#*:}"
      base="${u##*/}"; base="${base%%\?*}"
      if [ -n "$(find . -name "$base" -not -path './.git/*' 2>/dev/null | head -1)" ]; then continue; fi
      case "$u" in
        */-/raw/*|*/raw/*|*raw.githubusercontent.com/*) mhits="$mhits$m:$ln: screenshot '$base' (from $u) is not in the source tree\n" ;;
        *) note "$m:$ln: screenshot '$base' not found in the tree (fine if hosted elsewhere; --net checks the URL)" ;;
      esac
    done < <(grep -noE '<image[^>]*>[[:space:]]*https?://[^<[:space:]]+' "$m" | sed -E 's/^([0-9]+):.*>[[:space:]]*/\1:/')
    if command -v appstreamcli >/dev/null 2>&1; then
      case "$m" in *.in) ;; *) out=$(appstreamcli validate --no-net "$m" 2>&1 | grep -E '^E:' | head -3)
                               [ -n "$out" ] && mhits="$mhits$m:1: appstreamcli validate: $(printf '%s' "$out" | tr '\n' ' ')\n" ;; esac
    fi
  done <<< "$mfiles"
  report_hits "$(printf '%b' "$mhits" | sed '/^$/d')" "screenshot file names must match files you ship; run appstreamcli validate (skills/packaging/SKILL.md)" 8
fi

section "AppStream URLs (--net)"
if [ "$NET" = 0 ]; then
  echo "  (skipped: pass --net to HEAD-check metainfo screenshot and project URLs)"
elif ! command -v curl >/dev/null 2>&1; then
  echo "  (curl not installed - skipped)"
else
  nhits=""
  while IFS= read -r m; do
    while IFS= read -r nu; do
      [ -n "$nu" ] || continue
      ln="${nu%%:*}"; u="${nu#*:}"
      http=$(curl -sIL --max-time 15 -o /dev/null -w '%{http_code}' -A 'xfce-gui-spec-lint' "$u" 2>/dev/null)
      case "$http" in 2*|3*) ;; *) nhits="$nhits$m:$ln: $u -> HTTP ${http:-000}\n" ;; esac
    done < <(grep -noE '<(image|url)[^>]*>[[:space:]]*https?://[^<[:space:]]+' "$m" | sed -E 's/^([0-9]+):.*>[[:space:]]*/\1:/')
  done <<< "$mfiles"
  report_hits "$(printf '%b' "$nhits" | sed '/^$/d')" "screenshots and project URLs must resolve (software centres show nothing otherwise); publish them before the release" 8
fi

section "Icon names"
icon_out=$(bash "$SPEC_DIR/scripts/check-icons.sh" .) || fail=1
printf '%s\n' "$icon_out" | sed 's/^/  /'

echo
echo "== Summary =="
if [ -n "$SUMMARY" ]; then echo "  hits per rule:$SUMMARY"; else echo "  no hits"; fi
if [ "$fail" = 0 ]; then
  echo "lint-app: clean. For the full audit read skills/hig-audit/SKILL.md"
else
  echo "lint-app: findings above. For the full audit read skills/hig-audit/SKILL.md"
fi
exit "$fail"
