# Agent instructions

1. Start at [SKILL.md](SKILL.md) (router). Open one skill at a time.
2. Ground claims in sources. `audits/` and `tokens/` cite `file:line` at the commits in [reference/sources.md](reference/sources.md); anything not checked is marked "unverified". Keep that discipline when adding content.
3. Target platform: GTK3 + libxfce4ui-2 (Xfce 4.20 API). Do not propose GTK4, libadwaita, GSettings-first or CSD-first designs unless a skill documents it as opt-in.
4. Never duplicate content: the router routes, [INDEX.md](INDEX.md) lists, skills teach one pattern each, components describe APIs, tokens hold values. Link instead of copying.
5. New skill: `skills/<name>/SKILL.md` with frontmatter `name` and a `description` containing "Use when ...". New audit: copy `audits/TEMPLATE.md`, include a `**Commit**: \`hash\`` line and >= 5 `file:line` citations. Add every new file to INDEX.md.
6. Before committing: `python3 scripts/validate-repo.py && scripts/counts.sh --write && shellcheck scripts/*.sh tests/*.sh`, and `tests/check-fixtures.sh` when you touch `scripts/lint-app.sh`, `scripts/check-icons.sh` or `tests/fixtures/` (CI runs it in `lint-fixtures`). Do not type counts by hand; README's table is generated.
7. Verify code samples: `scripts/verify-templates.sh` (needs the Xfce 4.20 dev packages; a Fedora 45 container worked).
8. Commit trailer: `Co-Authored-By: Claude Sonnet 5.5 <noreply@anthropic.com>`.
