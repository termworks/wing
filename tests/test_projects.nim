import std/strutils

import test_support

compileBinary()

let envPrefix = freshEnv("projects")
let work = work(envPrefix)

discard checked(work & "project add demo --path /tmp/demo --language go --framework cobra --tags cli")

let raw = checked(work & "project list --raw")
doAssert "demo\tdefault\t/tmp/demo\tgo" in raw

let info = checked(work & "project info demo")
doAssert info.contains("Project: demo")
doAssert info.contains("Framework: cobra")
doAssert info.contains("Tags: cli")

discard checked(work & "project set demo --path /tmp/demo2 --language nim " &
    "--framework bobabrew --description updated")
let updated = checked(work & "project info demo")
doAssert updated.contains("Path: /tmp/demo2")
doAssert updated.contains("Language: nim")
doAssert updated.contains("Framework: bobabrew")
doAssert updated.contains("Description: updated")

discard checked(work & "project tag add demo tui")
discard checked(work & "project tag add demo tui")
let tagged = checked(work & "project info demo")
doAssert tagged.contains("Tags: cli, tui")
discard checked(work & "project tag remove demo cli")
let untagged = checked(work & "project info demo")
doAssert untagged.contains("Tags: tui")

discard checked(work & "project rename demo renamed")
let renamed = checked(work & "project info renamed")
doAssert renamed.contains("Project: renamed")

let duplicate = run(work & "project add demo --path /tmp/other")
doAssert duplicate.code == 0
let duplicateRename = run(work & "project rename renamed demo")
doAssert duplicateRename.code != 0
doAssert duplicateRename.output.contains("already exists")

discard checked(work & "project --namespace other add renamed --path /tmp/other")
discard checked(work & "project --namespace other set renamed --language zig")
let defaultInfo = checked(work & "project info renamed")
doAssert defaultInfo.contains("Language: nim")
let otherInfo = checked(work & "project --namespace other info renamed")
doAssert otherInfo.contains("Language: zig")

discard checked(work & "project remove renamed")

let missing = run(work & "project info renamed")
doAssert missing.code != 0
