# ASP.NET 4.5 WebForms Agent Skills

Production-grade **AI coding-agent skills**, **read-only reviewers**, and **automated PowerShell safety hooks** built specifically for legacy **.NET Framework 4.5 / C# 5.0 ASP.NET WebForms + SQL Server** applications.

Most public agent-skill packs target modern Node.js, React, or CI/CD workflows. This pack encodes the real-world guardrails needed to keep AI agents safe and effective inside classic WebForms codebases—catching C# 6+ syntax mistakes, broken `<%-- ... --%>` comments, `UpdatePanel` postback collisions, and unguarded SQL mutations before they cause damage.

## What's Included

### Skills (`skills/`)

| Skill | Purpose |
| --- | --- |
| [`webforms-build-and-sql-verify`](skills/webforms-build-and-sql-verify/SKILL.md) | `aspnet_compiler.exe` precompilation checks (fresh temp folder, `-u` vs. full markup compile), C# 5.0 / ASPX comment rules, and safe `sqlcmd -I` rollback testing (`BEGIN TRAN ... ROLLBACK TRAN`). |
| [`webforms-debug-and-deploy`](skills/webforms-debug-and-deploy/SKILL.md) | 5-step root-cause debugging loop (stop-the-line rule), anti-rationalization verification gate table, and IIS + SQL Server live deployment & rollback checklist. |
| [`webforms-ui-craft`](skills/webforms-ui-craft/SKILL.md) | Clean UI/UX guidelines for WebForms, Bootstrap, `GridView`, `UpdatePanel` JS re-binding, WCAG AA contrast, print-friendly views, and cross-browser ES5 safety. |

### Read-Only Reviewer Agents (`agents/`)

| Agent | Purpose |
| --- | --- |
| [`webforms-auditor`](agents/webforms-auditor.md) | Read-only senior reviewer checking C# 5.0 compatibility, ASPX markup safety, SQL injection & XSS (`HtmlEncode`), role precedence, IDOR/ownership checks, file-upload hardening, `UpdatePanel` pitfalls, and high-risk workflow transactions. |
| [`sql-inspector`](agents/sql-inspector.md) | Strictly read-only SQL Server inspector for schemas (`INFORMATION_SCHEMA.COLUMNS`), indexes, views, stored procedures (`sp_helptext` / `OBJECT_DEFINITION`), and bounded `SELECT TOP` checks. |

### Automated PowerShell Safety Hooks (`hooks/`)

| File | Trigger | What It Does |
| --- | --- | --- |
| [`hooks/hooks.json`](hooks/hooks.json) | — | Sample hook wiring for tool-use guards. |
| [`hooks/scripts/pretool-sql-guard.ps1`](hooks/scripts/pretool-sql-guard.ps1) | `PreToolUse` (`run_command`) | Flags SQL mutations (`UPDATE`, `DELETE`, `DROP`, `TRUNCATE`, `ALTER`, `INSERT`, `MERGE`), external `sqlcmd -i` scripts, and non-metadata `EXEC`/`EXECUTE` calls unless guarded by `ROLLBACK` or `SET NOEXEC ON`. |
| [`hooks/scripts/posttool-webforms-check.ps1`](hooks/scripts/posttool-webforms-check.ps1) | `PostToolUse` (`edit_file\|write_file`) | Checks edited `.aspx`/`.master`/`.ascx` files for invalid `<%-- --%>` comments (inside `<asp:...>` tags, stray spaces, nested/unmatched closers) and `.cs` files for C# 6+ syntax (`$""`, `??=`, `nameof()`, `?.`, inline `out` excluding C# 5.0 method signatures), accidental C# `//` comments inside verbatim `@"..."` SQL strings, and string/comment-aware curly-brace mismatches. |

### Starter Project Rules

- [`AGENTS.example.md`](AGENTS.example.md) — Drop-in `AGENTS.md` template you can copy into your project root and customize with your local site path, SQL Server instance, and database name.

## Quick Start

### Option 1: Install with the Skills CLI
```bash
# Install all skills
npx skills add omgo101/aspnet-webforms-agent-skills

# Or install a single skill
npx skills add omgo101/aspnet-webforms-agent-skills --skill webforms-build-and-sql-verify
```

### Option 2: Manual Setup (Antigravity, Cursor, Claude Code, Codex, Copilot)
1. Copy the folders you want into your project's `.agents/` directory:
   - `skills/*` → `.agents/skills/`
   - `agents/*` → `.agents/agents/`
   - `hooks/hooks.json` & `hooks/scripts/*` → `.agents/hooks.json` & `.agents/scripts/`
2. Copy `AGENTS.example.md` to `AGENTS.md` in your project root and replace placeholders:
   - `<PATH_TO_YOUR_WEBFORMS_SITE>`
   - `<YOUR_SQL_SERVER>`
   - `<YOUR_DATABASE>`
3. Keep agent definitions and skills lean—treat them as reference helpers, and always trust live code and live database schemas over static notes.
4. **Avoid duplicate hook runs:** If you configure hooks both globally (`~/.gemini/config/hooks.json`) and inside a project (`.agents/hooks.json`), keep them in one place or have the global scripts exit with `{}` when the active workspace already declares the same hook name in `.agents/hooks.json`.

## Contributing

Contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.

## License

Released under the [MIT License](LICENSE).
