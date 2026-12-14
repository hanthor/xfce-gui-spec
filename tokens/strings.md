# UI string tokens

Condensed from the official "Strings Style Guide" (`wiki.xfce.org/style/strings`,
unfinished by its own admission) plus what the audited apps really do.

| Element | Rule | Notes |
|---------|------|-------|
| Window / dialog title | Title Case ("Thunar Preferences") | wiki; thunar-preferences-dialog.c:268 |
| Frame / group header | Title Case | wiki "Text Involved in Layout" |
| Checkbox / radio / label / tooltip | Sentence case; no trailing period; tooltips one sentence | wiki |
| Label before a control | end with `:` with no space before it ("Icon size:") | wiki |
| Checkbox wording | do not start with "Enable"; use "Use ..."/"Show ..."; never "sense-reversing" ("Disable ...") | wiki |
| Menu items | Title Case with mnemonic underscore: `_File`, `Pr_eferences...` | thunar-window.c:670+ |
| Voice | passive, no first person, avoid addressing the user ("Unable to connect...") | wiki |
| `XfceTitledDialog` subtitle | describes what the dialog does, never an instruction | wiki |
| Translator-friendly | `g_strdup_printf` with whole sentences, never `g_strconcat` fragments; translator comments above string | wiki |
| Ellipsis | **Xfce source uses ASCII `...`** (`"Pr_eferences..."` thunar-window.c, `_Open...` parole.ui:73). The U+2026 `…` is accepted by gettext and is typographically better; either is fine, be consistent inside one app | observed, not mandated |
| Menu entry (.desktop `Name`) | "Application Name" or "Name FunctionalDescription"; no "Xfce"/"GTK" in the name; imperative tooltip | wiki `dev/hig/general` |
