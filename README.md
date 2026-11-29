<img align="right" width="32%" src="./misc/pilot.png">

work
===

`work` is a local development workflow CLI. The binary is `work`.

## Features

- Manage named projects with namespace, path, language, framework, template, and tag metadata.
- Discover/import projects from existing source trees.
- Manage reusable file/directory templates and apply them to new target directories with dry-run, conflict, symlink, and flavour controls.
- Templates declare themselves in Lua (`template.lua`) and live on disk, not inside the binary; a `~/.config/work/init.lua` can add, override, and extend them. See [Configuration](book/src/config.md).
- Install templates from a path or a git repository at a pinned revision, with a hash gate on their code, and give them logic of their own with an `init.lua`. See [Templates as plugins](book/src/plugins.md).
- Manage SSH machine entries with ProxyJump/agent-forwarding, shared ControlMaster sockets, SSH config generation, TCP/SSH health checks, and connection through stored host/interface metadata.
- Load project-scoped environment variables from `.envrc` files with a direnv-compatible loader and shell hooks (`work env`).
- Sync a registered project to a remote machine over SSH with rsync (`work sync`).
- Browse all stored development data through a `bobabrew`-backed terminal dashboard.
- Store user data as versioned TOML files under the platform data directory (`$XDG_DATA_HOME/work` on Linux when set), with backup/import/export commands.

## Development

This repo uses `flake.nix` for the development environment. The implementation is written in Nim, but `work` itself is language-neutral.

```sh
direnv allow
```

or directly:

```sh
nix develop --impure
```

Build:

```sh
make build
```

Test:

```sh
make test
```

Full local gate:

```sh
make verify
```

Run:

```sh
make run --args="--help"
```

After `make build`, the binary is available at:

```sh
./work --help
```

## Nix package and binary cache

Linux packages are available for x86-64 and ARM64:

```sh
nix build --accept-flake-config github:termworks/work/v0.7.4
nix run --accept-flake-config github:termworks/work/v0.7.4 -- --help
```

The flake declares the public `https://cache.bresilla.com/bresilla` cache and
signing key. To configure the cache globally instead, add these settings to
`/etc/nix/nix.conf` once:

```ini
extra-substituters = https://cache.bresilla.com/bresilla
extra-trusted-public-keys = bresilla:zsecaZYIrjCJQS4AuGPmEVU5PRkiMmB/Mds3KaCzTvE=
```

Only `v*` tags publish binaries; ordinary branch pushes do not.

Each package and architecture uses one stable pin, such as
`work-x86_64-linux`, listed at <https://cache.bresilla.com/-/pins>. The pinned
build is protected from cache cleanup; each binary retains its actual package
version. Builds that are no longer pinned are removed and may need rebuilding.

From another flake, set `inputs.work.url = "github:termworks/work/v0.7.4"` and
use `inputs.work.packages.${system}.default`. Configure the cache in the
consuming flake or globally as above. The package includes the template tree
under `share/work/templates`, discovered automatically by the binary.

Local package gates: `make nix-build` and `make nix-check`.

## Usage

```sh
work --help
work init
work project add my-app --path ~/code/my-app --language go --tags cli
work project list --json
work project discover ~/code --depth 2
work template add basic --description "Basic app" --path ./template --language go
work template apply basic /tmp/my-app --name my_app --dry-run
work template apply nim /tmp/my-nim-tool --name my_nim_tool
work template apply rust /tmp/my-rust-lib --name my_rust_lib
work template apply cpp /tmp/my-cpp-lib --name my_cpp_lib
work template apply c /tmp/my-c-lib --name my_c_lib --flavour cmake
work template apply v /tmp/my-v-tool --name my_v_tool
work template apply d /tmp/my-d-tool --name my_d_tool
work template apply haskell /tmp/my-hs-tool --name my_hs_tool
work template apply odin /tmp/my-odin-tool --name my_odin_tool
work template apply crystal /tmp/my-cr-tool --name my_cr_tool
work template apply c3 /tmp/my-c3-tool --name my_c3_tool
work template apply ocaml /tmp/my-ml-tool --name my_ml_tool
work template apply vala /tmp/my-vala-tool --name my_vala_tool
work template apply carbon /tmp/my-carbon-tool --name my_carbon_tool
work template apply mojo /tmp/my-mojo-tool --name my_mojo_tool
work template apply python /tmp/my-python-tool --name my_python_tool
work template apply python /tmp/my-uv-tool --name my_uv_tool --flavour uv
work template apply python /tmp/my-pixi-tool --name my_pixi_tool --flavour pixi
work template apply python /tmp/my-mamba-tool --name my_mamba_tool --flavour micromamba
work machine add lab 127.0.0.1:22:local --username "$USER"
work machine ssh-config lab
work env hook bash        # add to ~/.bashrc: eval "$(work env hook bash)"
work env allow            # authorize the .envrc in the current project
work sync add app-lab --project my-app --machine lab --remote /srv/app
work sync run app-lab --dry-run
work data backup create --path ./work-backup
work tui
```

When applying a template without `--name`, a missing target directory is
created and its final path component becomes the project name:

```sh
work template apply python /tmp/my-python-tool
```

If the target already exists—including `.`—the project name is ambiguous and
must be explicit:

```sh
work template apply python . --name my_python_tool
```

## TUI

The full-screen TUI uses [`bobabrew`](https://github.com/bresilla/bobabrew) as its Bubble Tea-style terminal backend.

```sh
work tui
```

Running `work` with no arguments opens the TUI.

Keys: `Left`/`Right` or `h`/`l` switch sections, `Up`/`Down` or `j`/`k` move the selection, `r` reloads data, and `q`/`Esc` quits.

Management keys:

- `Enter` shows details for the selected project, machine, or template.
- `/` filters the current section.
- `:` opens a command palette that runs any non-interactive `work` command and reloads the dashboard.
- `a` opens a field-based add form for the current section.
- `d` deletes the selected row after typing `yes`.
- `?` shows the in-app key reference.

For CI or scripting, the TUI also has non-fullscreen modes:

```sh
work tui --snapshot
work tui --command "project add sample --path /tmp/sample --language go"
```

## License

This project is licensed under the MIT License. See [LICENSE.md](LICENSE.md).
