import std/[os, strutils]

import test_support

compileBinary()

let envPrefix = freshEnv("backup")
let work = work(envPrefix)
let dataRoot = "/tmp/work-backup-data" / "work"
let backupPath = "/tmp/work-backup-copy"
removeDir(backupPath)

discard checked(work & "project add persisted --path /tmp/persisted")
doAssert readFile(dataRoot / "projects.toml").contains("schema_version = 1")

let created = checked(work & "data backup create --path " & quoteShell(backupPath))
doAssert created.contains("Backup created:")
doAssert fileExists(backupPath / "manifest.toml")
doAssert fileExists(backupPath / "projects.toml")
doAssert fileExists(backupPath / "machines.toml")
doAssert fileExists(backupPath / "templates.toml")

removeDir(dataRoot)
discard checked(work & "data backup restore " & quoteShell(backupPath))
let restoredInfo = checked(work & "project info persisted")
doAssert restoredInfo.contains("Project: persisted")

let refused = run(work & "data backup restore " & quoteShell(backupPath))
doAssert refused.code != 0
doAssert refused.output.contains("Refusing to overwrite")

discard checked(work & "data backup restore " & quoteShell(backupPath) & " --force")

writeFile(dataRoot / "projects.toml",
    "[[projects]]\nname = \"legacy\"\npath = \"/tmp/legacy\"\n")
let legacyInfo = checked(work & "project info legacy")
doAssert legacyInfo.contains("Project: legacy")
discard checked(work & "project add migrated --path /tmp/migrated")
doAssert readFile(dataRoot / "projects.toml").contains("schema_version = 1")

writeFile(dataRoot / "projects.toml", "schema_version = 999\n\nprojects = []\n")
let future = run(work & "project list")
doAssert future.code != 0
doAssert future.output.contains("Unsupported schema version 999")
