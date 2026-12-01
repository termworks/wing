# Git vault and sync

`work` stores projects, tasks, plans, docs, skills, agents, rules, and templates in a plain
**Files + Git vault** — no database and no domain required.

## Initializing a vault

```sh
work init --vault                                  # local git vault at ~/.local/share/work/vault
work init --git git@github.com:you/my-work.git     # clone or attach a remote git repository
```

Override the vault path with `WORK_VAULT=/path/to/vault`.

## Vault layout

Every task, plan, machine, and per-machine checkout lives in its own file so concurrent edits
across machines merge cleanly with `git pull --rebase`:

```text
vault/
├── work-vault.toml
├── machines/<machine>.json
├── rsync/<name>.json
├── rules/global/AGENTS.md
├── agents/<name>/AGENT.md
├── skills/<name>/SKILL.md ...
├── templates/<name>/template.lua ...
└── projects/<name>/
    ├── project.json
    ├── checkouts/<machine>.json
    ├── rules/AGENTS.md
    ├── docs/...
    ├── plans/<n>.md
    └── tasks/<n>.md
```

## Syncing

Every write command commits locally right away. Run `work sync` (or `work pull`) to sync with the
git remote (or configured work server) and apply skills, agents, and rules locally:

```sh
work sync            # pull + push vault, mirror templates/skills, render agents & rules
work sync --pull     # pull and apply locally without pushing
work sync --push     # commit and push local changes only
```
