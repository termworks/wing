import std/[algorithm, base64, json, os, strutils]

import ../src/work/server
import ../src/work/skill_install
import ../src/work/tui/skill_picker
import test_support

let scratch = "/tmp/work-skill-install-test"
resetDir(scratch)

block sourceParsing:
  let gh = parseSkillSource("https://github.com/cathrynlavery/diagram-design")
  doAssert gh.kind == sskGit
  doAssert gh.url == "https://github.com/cathrynlavery/diagram-design"
  doAssert gh.gitRef == ""
  doAssert gh.subpath == ""
  doAssert gh.repoName == "diagram-design"

  let ghTree = parseSkillSource(
      "https://github.com/acme/skills-pack/tree/main/skills/review")
  doAssert ghTree.kind == sskGit
  doAssert ghTree.url == "https://github.com/acme/skills-pack"
  doAssert ghTree.gitRef == "main"
  doAssert ghTree.subpath == "skills/review"

  let glTree = parseSkillSource(
      "https://gitlab.com/acme/pack/-/tree/dev/extra/one")
  doAssert glTree.url == "https://gitlab.com/acme/pack"
  doAssert glTree.gitRef == "dev"
  doAssert glTree.subpath == "extra/one"

  let giteaTree = parseSkillSource(
      "https://git.bresilla.com/termworks/skills/src/branch/main/my-skill")
  doAssert giteaTree.url == "https://git.bresilla.com/termworks/skills"
  doAssert giteaTree.gitRef == "main"
  doAssert giteaTree.subpath == "my-skill"

  let short = parseSkillSource("cathrynlavery/diagram-design")
  doAssert short.kind == sskGit
  doAssert short.url == "https://github.com/cathrynlavery/diagram-design"

  let ghPrefix = parseSkillSource("github:acme/tools@v1.2.3")
  doAssert ghPrefix.url == "https://github.com/acme/tools"
  doAssert ghPrefix.gitRef == "v1.2.3"

  let sshNoRef = parseSkillSource("git@github.com:acme/private.git")
  doAssert sshNoRef.url == "git@github.com:acme/private.git"
  doAssert sshNoRef.gitRef == ""
  doAssert sshNoRef.repoName == "private"

  let sshRef = parseSkillSource("git@github.com:acme/private.git@release")
  doAssert sshRef.url == "git@github.com:acme/private.git"
  doAssert sshRef.gitRef == "release"

  let localDir = scratch / "local-dir"
  createDir(localDir)
  let loc = parseSkillSource(localDir)
  doAssert loc.kind == sskPath
  doAssert loc.path == localDir
  doAssert loc.repoName == "local-dir"

block discoverStandardSkillsFolder:
  let repo = scratch / "repo-standard"
  createDir(repo / "skills" / "diagram-design" / "references")
  createDir(repo / "skills" / "diagram-design" / "scripts")
  createDir(repo / "commands")
  writeFile(repo / "README.md", "# Repo\n")
  writeFile(repo / "commands" / "doctor.md", "# Doctor\n")
  writeFile(repo / "skills" / "diagram-design" / "SKILL.md",
      "---\nname: diagram-design\ndescription: >\n  Draw crisp diagrams\n  with clean layout.\n---\n# Diagram\n")
  writeFile(repo / "skills" / "diagram-design" / "references" / "style.md", "style")
  writeFile(repo / "skills" / "diagram-design" / "scripts" / "render.py", "#!/usr/bin/env python3\n")

  let found = discoverSkills(repo, "diagram-design")
  doAssert found.len == 1
  doAssert found[0].name == "diagram-design"
  doAssert found[0].relDir == "skills/diagram-design"
  doAssert found[0].description == "Draw crisp diagrams with clean layout."
  doAssert found[0].files.len == 3

block discoverFallbacks:
  let agentRepo = scratch / "repo-agents"
  createDir(agentRepo / ".agents" / "skills" / "helper")
  writeFile(agentRepo / ".agents" / "skills" / "helper" / "SKILL.md",
      "---\nname: helper\ndescription: Helps out\n---\n")
  let foundAgents = discoverSkills(agentRepo, "repo-agents")
  doAssert foundAgents.len == 1 and foundAgents[0].name == "helper"

  let rootRepo = scratch / "repo-root"
  createDir(rootRepo)
  writeFile(rootRepo / "SKILL.md", "---\nname: solo-skill\ndescription: Solo\n---\n")
  writeFile(rootRepo / "notes.md", "extra")
  let foundRoot = discoverSkills(rootRepo, "fallback-name")
  doAssert foundRoot.len == 1
  doAssert foundRoot[0].name == "solo-skill"
  doAssert foundRoot[0].relDir == ""
  doAssert foundRoot[0].files.len == 2

block cloneLocalGitRepo:
  let origin = scratch / "git-origin"
  createDir(origin / "skills" / "alpha")
  writeFile(origin / "skills" / "alpha" / "SKILL.md",
      "---\nname: alpha\ndescription: Alpha skill\n---\n")
  discard checked("git -C " & quoteShell(origin) & " init -q && " &
      "git -C " & quoteShell(origin) & " config user.email t@example.com && " &
      "git -C " & quoteShell(origin) & " config user.name Tester && " &
      "git -C " & quoteShell(origin) & " add -f . && " &
      "git -C " & quoteShell(origin) & " commit -qm init")

  let cloned = scratch / "git-cloned"
  let src = parseSkillSource("file://" & origin)
  cloneSkillRepo(src, cloned)
  let found = discoverSkills(cloned, src.repoName)
  doAssert found.len == 1 and found[0].name == "alpha"

block pickerTreeSelectionAndSubfolders:
  let repo = scratch / "repo-standard"
  let discovered = discoverSkills(repo, "diagram-design")
  let repoFiles = collectFiles(repo)
  let picker = buildPickerModel("diagram-design", repo, "diagram-design",
      discovered, repoFiles)

  doAssert picker.mode == pmSkills
  doAssert picker.visibleRows().len == 1
  doAssert picker.resolveSelections().len == 1
  doAssert picker.resolveSelections()[0].relFiles.len == 3

  # Expand skill, navigate to scripts/ subfolder, and uncheck it.
  picker.expandOrDescend()
  let rowsAfterExpand = picker.visibleRows()
  doAssert rowsAfterExpand.len == 4 # skill, references/, scripts/, SKILL.md
  var scriptsIdx = -1
  for i, r in rowsAfterExpand:
    if r.node.isDir and r.node.name == "scripts":
      scriptsIdx = i
  doAssert scriptsIdx > 0
  picker.cursor = scriptsIdx
  picker.toggleCurrent()
  doAssert rowsAfterExpand[0].node.checkState() == csPartial

  let partial = picker.resolveSelections()
  doAssert partial.len == 1
  doAssert partial[0].name == "diagram-design"
  doAssert partial[0].relFiles == @["SKILL.md", "references/style.md"]

  # Switch to Full repo mode and additionally check commands/ folder.
  picker.switchMode()
  doAssert picker.mode == pmRepo
  let repoRows = picker.visibleRows()
  var cmdIdx = -1
  for i, r in repoRows:
    if r.node.isDir and r.node.name == "commands":
      cmdIdx = i
  doAssert cmdIdx >= 0
  picker.cursor = cmdIdx
  picker.toggleCurrent()

  let combined = picker.resolveSelections()
  doAssert combined.len == 2
  doAssert combined[0].name == "diagram-design"
  doAssert combined[0].relFiles == @["SKILL.md", "references/style.md"]
  doAssert combined[1].name == "commands"
  doAssert combined[1].relFiles == @["doctor.md"]

  # Ensure rendering works without crashing.
  let viewText = picker.renderPickerBody()
  doAssert "skill install" in viewText
  doAssert "2 skills" in viewText

block bundlePayloadSubset:
  let dir = scratch / "repo-standard" / "skills" / "diagram-design"
  setFilePermissions(dir / "scripts" / "render.py",
      {fpUserRead, fpUserWrite, fpUserExec})
  let payload = bundlePayloadFiles(dir, @["SKILL.md", "scripts/render.py"])
  var paths: seq[string]
  for entry in payload["files"]:
    paths.add(entry["path"].getStr())
    if entry["path"].getStr() == "scripts/render.py":
      doAssert entry["mode"].getInt() == 0o755
      doAssert base64.decode(entry["data"].getStr()).startsWith("#!/usr/bin/env python3")
  paths.sort()
  doAssert paths == @["SKILL.md", "scripts/render.py"]

echo "skill install ok"
