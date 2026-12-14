---
name: thunar-extension
description: Write a Thunar file-manager extension (thunarx-3) that adds context-menu items, property pages, or renamers. Use when asked to integrate with Thunar, add "right click > Do X" actions, or port a Nautilus/Dolphin extension to Xfce.
---

# Skill: Thunar extension

1. Copy `templates/thunarx-extension/` (compiles on 4.20.x; exports `thunar_extension_{initialize,shutdown,list_types}`).
2. Component reference: [thunarx-extension](../../components/thunarx-extension.md).
3. Simple cases need no code: Thunar **Custom Actions** (in-tree `thunar-uca/`, itself a thunarx module; user file `$XDG_CONFIG_HOME/Thunar/uca.xml`, thunar-uca/thunar-uca-model.c:253; editor thunar/thunar-uca-editor.c). Use an extension only for dynamic menus, property pages, or MIME logic.
4. Porting from Nautilus: `NautilusMenuProvider` -> `ThunarxMenuProvider`; `NautilusFileInfo` -> `ThunarxFileInfo` (`thunarx_file_info_get_uri`, `_has_mime_type`, `_get_parent_uri`); `NautilusMenuItem` -> `thunarx_menu_item_new (name, label, tooltip, icon)`. Python extension loaders do not exist in-tree.
5. Packaging: install to `$libdir/thunarx-3/`; distributions have a separate `thunar-<x>-plugin` package convention (not verified per distro).
6. Keep the module small: it is loaded into every Thunar window. No blocking IO in the menu callbacks; defer with `xfce_spawn`.
7. Reference plugins (gitlab group `thunar-plugins`, listed via the GitLab API 2026-12-14): `thunar-archive-plugin` (read for this spec), `thunar-media-tags-plugin`, `thunar-vcs-plugin`, `thunar-shares-plugin`, `thunar-disk-usage-plugin`.
