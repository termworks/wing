# Introduction

`work` is a language-neutral development workflow CLI. It tracks projects,
machines, reusable templates, and the local metadata needed to move
between them quickly.

The tool is implemented in Nim, but the product is not Nim-specific: projects
can be Go, Rust, Nim, Python, Node, Zig, or anything else with a filesystem
path.

Core commands:

- `work project ...`
- `work machine ...`
- `work template ...`
- `work data ...`
- `work tui`

Running `work` with no arguments opens the TUI.
