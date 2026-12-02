import std/[json, os, strutils]

import test_support

compileBinary()

let envPrefix = freshEnv("exports")
let work = work(envPrefix)
let templateRoot = "/tmp/work-exports-template"
let exportPath = "/tmp/work-exports-copy"
resetDir(templateRoot)
removeDir(exportPath)

discard checked(work & "project add demo --path /tmp/demo --language Nim")
discard checked(work & "machine add lab 127.0.0.1:22:local --username tester")
discard checked(work & "template add base --description desc --path " &
    quoteShell(templateRoot))

let projectsJson = parseJson(checked(work & "project list --json"))
doAssert projectsJson[0]["name"].getStr() == "demo"
doAssert projectsJson[0]["language"].getStr() == "Nim"

let machinesJson = parseJson(checked(work & "machine list --json"))
doAssert machinesJson[0]["hosts"][0]["ip"].getStr() == "127.0.0.1"

let templatesJson = parseJson(checked(work & "template list --json"))
doAssert templatesJson[0]["name"].getStr() == "base"

let allJson = parseJson(checked(work & "data export --format json"))
doAssert allJson["projects"][0]["name"].getStr() == "demo"

discard checked(work & "data export --format toml --path " & quoteShell(exportPath))
doAssert fileExists(exportPath / "manifest.toml")

let refused = run(work & "data import " & quoteShell(exportPath))
doAssert refused.code != 0
doAssert refused.output.contains("Refusing to overwrite")

let importEnv = freshEnv("exports-import")
let workImport = work(importEnv)
discard checked(workImport & "data import " & quoteShell(exportPath))
let importedProject = checked(workImport & "project info demo")
doAssert importedProject.contains("Project: demo")

discard checked(workImport & "data import " & quoteShell(exportPath) & " --merge")

let completions = checked(work & "completions bash")
doAssert completions.contains("project")
doAssert completions.contains("machine")
doAssert completions.contains("rsync")
doAssert not completions.contains("workspace")
doAssert completions.contains("data")

let markdown = checked(work & "help --markdown")
doAssert markdown.contains("work command reference")
