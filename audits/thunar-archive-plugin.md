# Audit: thunar-archive-plugin

> **Repo**: gitlab.xfce.org/thunar-plugins/thunar-archive-plugin · **Commit**: `4a27ed5` (2026-12-13) · **Language**: C · **Version at commit**: 0.6.0-dev
> **Audited**: 2026-12-14 · **UI**: none (context-menu items only)

## Window architecture

No window. Surface = items injected into Thunar's file context menu and DnD menu:

```
thunar-archive-plugin.so  (GTypeModule)
├── thunar_extension_initialize / _shutdown / _list_types   (thunar-archive-plugin.c:40,72,82)
└── TapProvider : GObject + ThunarxMenuProvider (tap-provider.c:134-161)
    ├── get_file_menu_items  -> "Extract Here", "Extract To...", "Create Archive..."
    └── get_dnd_menu_items   -> "Extract Here" on drop
```

## Key patterns

### Module entry points
- `thunar-archive-plugin.c:28-30` exports, `:40` version check (`thunarx_check_version`), gettext binding `:46-50`, type registration `tap_provider_register_type` and `type_list[0]`.

### Interface implementation macro
- `tap-provider.c:134-137` `THUNARX_DEFINE_TYPE_WITH_CODE (TapProvider, tap_provider, G_TYPE_OBJECT, THUNARX_IMPLEMENT_INTERFACE (THUNARX_TYPE_MENU_PROVIDER, ...))`; interface init `:158-161`.

### Menu item construction with data attached via quarks
- `thunarx_menu_item_new ("Tap::extract-here", _("Extract _Here"), dngettext (...), "tap-extract")` `tap-provider.c:419-426`; file list stored with `g_object_set_qdata_full` + `thunarx_file_info_list_copy` `:428`; `activate` closure `:433`.
- Item names are namespaced `Tap::...` to avoid collisions.

### MIME filtering and write checks
- `thunarx_file_info_has_mime_type` loop `tap-provider.c:187`; writability of the parent folder checked before offering "Extract Here" `:203`, `:405-410`.

### Meson install location
- `meson.build`: `shared_module(... name_prefix: '', install_dir: $libdir/thunarx-3)`; dependencies only `glib`, `gtk`, `libxfce4util`, `thunarx` (no libxfce4ui).

## Vitals

| Property | Value |
|----------|-------|
| Toolkit | gtk+-3.0, thunarx-3, libxfce4util |
| Settings | none; per-archive-manager helper scripts `scripts/{ark,engrampa,file-roller,peazip,...}.tap` |
| Chrome | n/a |
| Icons | own icons shipped (`icons/`), referenced by name `tap-extract` |

## Novel findings

- Archive handling is delegated to the user's archive manager: the backend picks a `GAppInfo` for the MIME type (`tap-backend.c:37-42`) and each manager has a `.tap` helper script in `scripts/`; the extension stays tiny.
- No Xfconf; behaviour follows the user's default archive application.

## Integration checklist

- [x] components/thunarx-extension.md, skills/thunar-extension
