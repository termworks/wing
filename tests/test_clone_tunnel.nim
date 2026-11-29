import std/[os, osproc, strutils]

import test_support

compileBinary()

let envPrefix = freshEnv("clonetunnel")
let work = work(envPrefix)
discard checked(work & "init")

let root = "/tmp/work-clonetunnel"
resetDir(root)
let codeRoot = root / "code"
let withRoot = "WORK_CODE_ROOT=" & quoteShell(codeRoot) & " "
let workCode = work(envPrefix & withRoot)

# --- a URL already says where a project belongs -------------------------------
# The layout is what lets two machines agree about a path without either being told.
let sshForm = checked(workCode & "project clone git@github.com:owner/thing.git --dry-run")
doAssert sshForm.contains(codeRoot / "github.com" / "owner" / "thing"), sshForm
let httpsForm = checked(workCode & "project clone https://gitlab.com/group/sub/app --dry-run")
doAssert httpsForm.contains(codeRoot / "gitlab.com" / "group" / "sub" / "app"), httpsForm
# `owner/name` is the form everybody types, and everybody means GitHub by it.
let shortForm = checked(workCode & "project clone owner/thing --dry-run")
doAssert shortForm.contains("github.com/owner/thing"), shortForm
doAssert shortForm.contains("https://github.com/owner/thing.git"), shortForm
# A repository on this filesystem has no host or owner to file it under.
let localForm = checked(workCode & "project clone file:///srv/git/repo.git --dry-run")
doAssert localForm.contains(codeRoot / "repo"), localForm
doAssert not localForm.contains("srv/git/repo/"), "a local path is not a directory tree"

# --- cloning for real, from a repository on this machine ----------------------
let origin = root / "origin.git"
doAssert execCmdEx("git init -q --bare " & quoteShell(origin)).exitCode == 0
let seed = root / "seed"
doAssert execCmdEx("git clone -q " & quoteShell(origin) & " " &
    quoteShell(seed)).exitCode == 0
writeFile(seed / "go.mod", "module thing\n")
for command in ["add -A", "-c user.email=t@t -c user.name=t commit -qm seed",
                "push -q origin HEAD"]:
  doAssert execCmdEx("git -C " & quoteShell(seed) & " " & command).exitCode ==
      0, command

let cloned = checked(workCode & "project clone " & quoteShell("file://" & origin))
doAssert dirExists(codeRoot / "origin"), cloned
# Registered by the clone, with the language read off what arrived.
let listed = checked(work & "project list --raw")
doAssert listed.contains("origin"), listed
doAssert listed.toLowerAscii().contains("go"), listed

# --- adopt registers a checkout that is already where it belongs --------------
let adopted = checked(workCode & "project adopt " & quoteShell(seed) & " --in-place")
doAssert adopted.contains("registered"), adopted
doAssert checked(work & "project list --raw").contains(seed)
# Twice is not an error: the same path on the same machine is the same project.
doAssert checked(workCode & "project adopt " & quoteShell(seed) &
    " --in-place").contains("already registered")

# A directory with no origin cannot be filed anywhere, and says so.
let orphan = root / "orphan"
createDir(orphan)
let refused = run(workCode & "project adopt " & quoteShell(orphan))
doAssert refused.code != 0
doAssert refused.output.contains("--in-place"), refused.output

# --- tunnels ------------------------------------------------------------------
discard checked(work & "machine add lab 10.0.0.1:22:local --username tester")
doAssert checked(work & "machine tunnel list").contains("No tunnels")

discard checked(work & "machine tunnel add db lab --local 5433:localhost:5432")
let tunnels = checked(work & "machine tunnel list")
doAssert tunnels.contains("5433:localhost:5432"), tunnels
doAssert tunnels.contains("down"), "a tunnel that was never started is down"

let duplicate = run(work & "machine tunnel add db lab --local 1:localhost:2")
doAssert duplicate.code != 0
let noSpec = run(work & "machine tunnel add other lab")
doAssert noSpec.code != 0
doAssert noSpec.output.contains("--local"), noSpec.output

doAssert run(work & "machine tunnel stop db").code != 0,
    "stopping a tunnel that is down fails"
discard checked(work & "machine tunnel remove db")
doAssert checked(work & "machine tunnel list").contains("No tunnels")

# --- the ssh config every other tool reads ------------------------------------
let config = checked(work & "machine ssh-config lab")
# The bare name is what makes `ssh lab`, `scp` and `git clone lab:...` work.
doAssert config.contains("Host lab\n"), config
doAssert config.contains("Host lab-local"), config
doAssert config.contains("HostName 10.0.0.1"), config
