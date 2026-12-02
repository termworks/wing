<img align="right" width="32%" src="./misc/pilot.png">

work
====

`work` keeps track of your projects, their tasks and docs, your coding agents, and the machines
they live on. Everything lives in a plain **Files + Git vault** (no database, no domain needed),
or behind a `work` web server (such as `work.bresilla.com`) backed by the same Git vault.

`work` alone opens the dashboard. Run `work <cmd> -h` or `work help <cmd>` for any command.
The full guide is in [the book](book/src/SUMMARY.md).

## Hierarchy

| Pillar | Commands | What for |
| --- | --- | --- |
| **Projects** | `new` `project` `template` `todo` `plan` `doc` `search` `status` `where` | create, register, track tasks/plans/docs, search, and check git status everywhere |
| **Agents** | `agent` `skill` `rules` | one set of skills, agent profiles, and rules for Claude, Codex, OpenCode, Gemini/Antigravity, and Muse |
| **Machines** | `machine` `ssh` `rsync` `env` | SSH hosts, a shell in any project anywhere, SSH file copy, `.envrc` hook |
| **System** | `sync` `server` `tui` `doctor` `init` `data` `completions` | sync the Git vault or server, apply agent files, dashboard, diagnostics |

## Quick start (Git vault — no server required)

```sh
work init --git git@github.com:you/my-work.git   # or: work init --vault (local only)
work todo add fix the release +v1 !high
work skill install https://github.com/cathrynlavery/diagram-design
work sync                                        # git pull/push + link skills + render agents & rules
```

## Using a work server (optional)

```sh
work server login https://work.bresilla.com --token work_…
work sync                                        # register projects + pull templates, skills, agents, rules
work search zebrafish                            # projects, tasks, plans, docs, skills, agents
```

## Projects, tasks, and plans

Every task, plan, and doc belongs to one project: the one you are in, or `--project NAME`.

```sh
work new rust ~/code/thing --repo --owner termworks
work project discover ~/code --depth 2
work status
work plan add first-release
work todo add ship binary +first-release !high
work todo start 1 && work todo done 1
work doc edit design.md
```

## Agents, skills, and rules

Written once in the vault (or on the server), applied into every installed coding tool:
Claude Code, Codex, OpenCode, Gemini/Antigravity, and Muse.

```sh
work skill install https://github.com/owner/repo # checks skills/, interactive folder/subfolder tree picker
work skill update                                # refresh git-installed skills from upstream
work agent new reviewer Reviews diffs safely     # AGENT.md -> native format per tool
work rules edit                                  # global rules; project rules go into AGENTS.md
work sync                                        # sync and apply everything locally
```

`AGENTS.md` is the only file `work` ever writes into a project repository.

## Machines

```sh
work machine add lab 127.0.0.1:22:local --username "$USER"
work ssh thing                                   # shell in that project, on whichever machine has it
work rsync add thing-lab --project thing --machine lab --remote /srv/thing
eval "$(work env hook bash)"                     # load each project's .envrc
```

## Install

```sh
nix run --accept-flake-config github:termworks/work/v0.11.0 -- --help
```

Binaries for x86-64 and ARM64 come from `https://cache.bresilla.com/bresilla`
(key `bresilla:zsecaZYIrjCJQS4AuGPmEVU5PRkiMmB/Mds3KaCzTvE=`); only `v*` tags publish them.
From a flake: `inputs.work.url = "github:termworks/work/v0.11.0"`.

## Development

```sh
nix develop --impure     # or: direnv allow
oslo make build          # static musl ./work
oslo make test
oslo make verify         # fmt-check + check + test
```

## License

MIT. See [LICENSE.md](LICENSE.md).
