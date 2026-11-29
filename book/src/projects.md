# Projects

Projects are named paths with optional namespace, language, framework, tags,
and timestamps.

```sh
work project add api --path ~/code/api --language Go --tags service
work project list --json
work project info api
work project set api --framework cobra
work project discover ~/code --depth 2
work project import ~/code --dry-run
```

## Where a project lives

A project is registered with the machine it is on. Nothing changes for projects on this machine —
they simply have no machine recorded — but once a project is somewhere else, every question about it
has two halves, and the registry answers both.

```sh
work project add api --path /srv/api --machine lab
work project set api --machine local        # move it back to this machine
work project list                           # the Machine column
work project list --machine lab             # only what is on lab
work project list --local
work machine list                           # every machine, and how many projects are on it
```

```
 Name   Username  Addresses           Tags  Projects  OS
 lab    tester    10.0.0.1:22:local   gpu   8         Ubuntu 26.04
 build  tester    10.0.0.2:22:local   None  0         unknown
 local  -         -                   None  9         this machine
```

There is no separate "hosts" registry — a machine is the host, and the project count is a column on
it. This machine gets a `local` row even though it is not registered, because it holds projects too.
A machine with none still gets a row: "nothing here yet" and "no such machine" are different
answers, and only one of them means you have not run discovery.

### Names are qualified by machine

The same name on two machines is two projects — a `deploy` on the build server and a `deploy` here
are not the same thing, and on a laptop that talks to five servers there will be several such pairs.
So a project is addressed as `name`, or as `host:name` when the bare name is ambiguous:

```
$ work where api
'api' is on 2 machines: lab:api, local:api — name one of those instead
```

Both halves of that answer can be typed straight back in. `local:` names this machine.

## Finding the projects on a machine

```sh
work project discover ~/code --machine lab --depth 3        # look
work project discover ~/code --machine lab --register       # and keep
work project discover ~/code --all-machines --register
work project discover ~/code --register                     # this machine
```

One `find` per machine, run over ssh, all machines at once — a round trip per candidate directory
would take minutes. It looks for the markers that mean "a project is here" (`.git`, `Cargo.toml`,
`go.mod`, `*.nimble`, `pyproject.toml`, `v.mod`, `*.cabal`, `.make.lua` and the rest) and folds the
several markers a polyglot project has into one entry.

Without `--register` it prints what it found and keeps nothing, so a scan can be looked at before it
becomes registry entries. Registration merges rather than replaces: re-running discovery is how the
registry stays true, so it has to be safe to repeat, and a machine that is switched off does not
lose its projects.

## Getting into a project

```sh
work ssh api                 # a shell in the project, wherever it is
work ssh lab:api             # …on that machine specifically
work ssh lab                 # just the machine
work ssh lab:api -- 'git status'
work ssh api --cd src        # start somewhere else
work where api               # print the path (local) or the ssh command (remote)
```

`work ssh` takes a machine or a project. On a remote project it opens a login shell already inside
the directory — one lookup and one `cd`, and it is the same command whether the project turns out to
be here or three machines away. On a local project it is a shell in that directory.

A bare name is read as a machine first, since `work ssh lab` reads as a machine; `--project` says
otherwise and `host:name` is never ambiguous.

`work where` prints instead of entering, which is what a shell function wants:

```sh
cd "$(work where api)"       # for a local project
```

## What is uncommitted, everywhere

```sh
work status                  # only what needs attention
work status --all            # including the clean ones
work status --machine lab
work status --local
```

One probe per machine, not per project — ten projects on one machine is one connection's worth of
work. It reports dirty files, unpushed and behind commits, stashes, directories that are not
repositories, and paths that have gone away:

```
local
  work              8 dirty   develop
  hexe              8 dirty  1 unpushed   develop
lab
  drop              2 dirty   develop
```

Silence is the good outcome: a repository with nothing to say gets no line, so what is left on the
screen is the list of things to deal with. `--all` adds the clean ones, and the "no upstream" note —
kept out of the default because work generates projects with a repository and no remote, so it would
be true of every new project forever.

## Getting a project in

A repository URL already says where a project belongs, so being asked for a path as well is being
asked to repeat what you just typed.

```sh
work project clone termworks/work               # -> ~/code/github.com/termworks/work
work project clone git@gitlab.com:group/app.git
work project clone owner/repo --machine lab     # clone it on the server instead
work project clone owner/repo --root /srv --branch develop
work project adopt ~/old/checkout               # move it into the layout and register it
work project adopt . --in-place                 # register where it already is
```

The layout is `<root>/<host>/<owner>/<name>`, and `WORK_CODE_ROOT` sets the root (default
`~/code`). The point of a layout is that two machines end up agreeing about where a project is
without either being told — which is what makes a registry of projects across machines readable.

Cloning registers the project, with its language read off what arrived. `--machine` does the whole
thing on that machine instead: clone there, register it as living there.

`adopt` reads the origin remote to work out where a checkout belongs, moves it, and registers it.
A directory with no origin has nowhere to be filed, so it says so and `--in-place` is how you
register it where it is.
