# Data and backup

Data is stored under `$XDG_DATA_HOME/work` or
`~/.local/share/work`.

Files:

- `projects.toml`
- `machines.toml`
- `templates.toml`

Backup and restore:

```sh
work data backup create --path ./work-backup
work data backup restore ./work-backup --force
work data export --format json
work data import ./work-backup --merge
```
