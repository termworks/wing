# Agents, skills, and rules

`work` manages one canonical set of coding-agent configuration and applies it across every
installed tool on your machine: Claude Code, Codex, OpenCode, Gemini CLI / Antigravity, and Muse.

## Skills

A skill is a folder containing a `SKILL.md` (plus optional `references/`, `scripts/`, `assets/`).

```sh
work skill install https://github.com/owner/repo   # inspects skills/, opens interactive tree picker
work skill install https://github.com/owner/repo --all
work skill update [NAME]                           # refresh git-installed skills from upstream
work skill pull                                    # mirror skills locally and symlink into agents
work skill list                                    # show symlink status per agent folder
```

Pulled skills live in `~/.local/share/work/server/skills/` and are symlinked into
`~/.claude/skills`, `~/.codex/skills`, and `~/.agents/skills` (override with `WORK_SKILL_TARGETS`).

## Agent profiles

An agent profile is an `AGENT.md` with YAML frontmatter (`name`, `description`, `model`, `skills`,
`tools.allow`, `tools.ask`, `tools.deny`, `default`) and a Markdown prompt body.

```sh
work agent new reviewer "Reviews diffs for bugs"
work agent edit reviewer
work agent pull --notes
```

`work agent pull` renders each profile into every installed tool's native format. Where a tool
cannot express a rule, the stricter reading wins and is reported with `--notes`.

## Rules

Standing instructions live in `AGENTS.md`:

- **Global rules** (`work rules edit`) are written into each installed tool's home directory
  (`~/.claude/CLAUDE.md`, `~/.gemini/GEMINI.md`, `~/.codex/AGENTS.md`, etc.).
- **Project rules** (`work rules edit --project NAME`) are written into that project's `AGENTS.md`
  — the only file `work` ever writes inside a project checkout.
