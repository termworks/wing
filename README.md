<img align="right" width="32%" src="./misc/pilot.png">

work
====

`work` keeps track of your projects, their tasks, and the machines they live on.
On its own it manages local projects, templates, machines and environments; logged in to a
work server (such as work.bresilla.com) it also carries tasks, plans, docs, and everything your
coding agents read: skills, agent profiles and rules.

`work` alone opens the dashboard. The full guide is in [the book](book/src/SUMMARY.md).

## What it does

| Area | Commands | What for |
| --- | --- | --- |
| Projects | `new` `project` `status` `where` | make, register, clone and find projects; what is uncommitted or unpushed |
| Tasks | `todo` `plan` | per-project tasks and plans on the server, linked to git issues |
| Docs | `doc` `search` | each project's notes and designs; search everything on the server |
| Agents | `skill` `agent` `rules` | one set of skills, agent profiles and rules for every coding tool |
| Templates | `template` | project templates, edited on the server, written in Lua |
| Machines | `machine` `ssh` `sync` `env` | ssh hosts, a shell in any project anywhere, rsync, `.envrc` |
| Data | `data` `doctor` `init` | backup and restore, check the setup |

## Server

```sh
work server login https://work.bresilla.com --token work_…
work server sync                   # register every project this machine knows
work search zebrafish              # projects, tasks, plans and every file on the server
```

## Tasks and plans

Every task and plan belongs to one project: the one you are in, or `--project NAME`.

```sh
work todo add fix the release +1 !high
work todo start 3 && work todo done 3
work todo import                   # a task for every open issue on the git host
work plan add first release
work plan show 1
```

## Skills, agents and rules

Written once on the server, installed into every coding tool on the machine: Claude Code,
Codex, OpenCode, Gemini/Antigravity and Muse.

```sh
work skill pull                    # skills, linked into ~/.claude/skills, ~/.codex/skills, ~/.agents/skills
work agent pull --notes            # agent profiles in each tool's own format
work rules pull                    # global rules for each tool; a project's go into its AGENTS.md
```

An agent profile is one `AGENT.md` with a role, skills, a model and tool rules (`allow`, `ask`,
`deny`); where a tool cannot express a rule, the stricter reading wins. `AGENTS.md` is the only
file work ever writes into a project.

## Projects and machines

```sh
work new rust ~/code/thing --repo --owner termworks   # template, git repo, registry, server
work project discover ~/code --depth 2
work status                        # every project with uncommitted or unpushed work
work machine add lab 127.0.0.1:22:local --username "$USER"
work ssh thing                     # a shell in that project, on whichever machine has it
work sync add thing-lab --project thing --machine lab --remote /srv/thing
eval "$(work env hook bash)"       # load each project's .envrc
```

## Install

```sh
nix run --accept-flake-config github:termworks/work/v0.11.0 -- --help
```

Binaries for x86-64 and ARM64 come from `https://cache.bresilla.com/bresilla`
(key `bresilla:zsecaZYIrjCJQS4AuGPmEVU5PRkiMmB/Mds3KaCzTvE=`); only `v*` tags publish them.
From a flake: `inputs.work.url = "github:termworks/work/v0.11.0"`.

## Development

Nim, in a Nix dev shell:

```sh
nix develop --impure     # or: direnv allow
make build               # ./work
make test
make verify              # the full local gate
```

## License

MIT. See [LICENSE.md](LICENSE.md).
