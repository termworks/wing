import std/[os, strutils]

import test_support

compileBinary()

proc packageVersion(): string =
  for line in readFile("work.nimble").splitLines:
    let value = line.strip()
    if value.startsWith("version"):
      let parts = value.split('"')
      if parts.len >= 3:
        return parts[1]
  raise newException(ValueError, "could not read package version")

let envPrefix = freshEnv("cli")
let work = work(envPrefix)

doAssert checked(work & "--version").strip() == packageVersion()
let help = checked(work & "--help")
doAssert help.contains("Projects:")
doAssert help.contains("Agents:")
doAssert help.contains("Machines:")
doAssert help.contains("System:")
doAssert help.contains("data")

# Per-command help works with both `<cmd> -h` and `help <cmd>`.
let skillHelp = checked(work & "skill -h")
doAssert skillHelp.contains("work skill") and skillHelp.contains(
    "install SOURCE"), skillHelp
let skillHelp2 = checked(work & "help skill")
doAssert skillHelp2.contains("work skill") and skillHelp2.contains(
    "update [NAME]"), skillHelp2
let agentHelp = checked(work & "agent --help")
doAssert agentHelp.contains("work agent"), agentHelp
let todoHelp = checked(work & "todo -h")
doAssert todoHelp.contains("work todo"), todoHelp
let rsyncHelp = checked(work & "rsync -h")
doAssert rsyncHelp.contains("Usage: work rsync"), rsyncHelp
let syncHelp = checked(work & "sync -h")
doAssert syncHelp.contains("work sync"), syncHelp
let tuiSnapshot = checked(work & "tui --snapshot")
doAssert tuiSnapshot.contains("work tui")
doAssert tuiSnapshot.contains("Projects:")
discard checked(work & "tui --command " & quoteShell("project add tui_demo --path /tmp/tui_demo --language go"))
doAssert checked(work & "project info tui_demo").contains("Project: tui_demo")
discard checked(work & "project remove tui_demo")

discard checked(work & "project add demo --path /tmp/demo --language go --tags cli")
let projects = checked(work & "project list --raw")
doAssert "demo\tdefault\t/tmp/demo\tgo" in projects
doAssert checked(work & "project info demo").contains("Project: demo")

discard checked(work & "machine add lab 127.0.0.1:22:local --username tester --key /tmp/key")
let machines = checked(work & "machine list --raw")
doAssert "lab\ttester\t127.0.0.1\t22\tlocal" in machines
doAssert checked(work & "machine info lab").contains("Machine: lab")

let templateRoot = "/tmp/work-nim-template"
let targetRoot = "/tmp/work-nim-target"
removeDir(templateRoot)
removeDir(targetRoot)
createDir(templateRoot)
writeFile(templateRoot / "README.md", "hello {{PROJECT_NAME}}")
discard checked(work & "template add base --description sample --path " &
    quoteShell(templateRoot) & " --language go")
discard checked(work & "template apply base " & quoteShell(targetRoot) & " --name sample_app")
doAssert readFile(targetRoot / "README.md") == "hello sample_app"

let populatedSnapshot = checked(work & "tui --snapshot")
doAssert populatedSnapshot.contains("Projects: 1")
doAssert populatedSnapshot.contains("Templates: 1")

discard checked(work & "project remove demo")
discard checked(work & "template remove base")
discard checked(work & "machine remove lab")

let missing = run(work & "project info missing")
doAssert missing.code != 0
