import std/[os, osproc]

const Binary* = "/tmp/work-nim-test-work"

proc run*(command: string): tuple[output: string, code: int] =
  let output = execCmdEx(command)
  (output.output, output.exitCode)

proc checked*(command: string): string =
  let res = run(command)
  doAssert res.code == 0, command & "\n" & res.output
  res.output

proc compileBinary*() =
  discard checked("nim c --out:" & quoteShell(Binary) & " src/work.nim")

proc freshEnv*(name: string): string =
  let dataHome = "/tmp/work-" & name & "-data"
  let home = "/tmp/work-" & name & "-home"
  removeDir(dataHome)
  removeDir(home)
  createDir(dataHome)
  createDir(home)
  "XDG_DATA_HOME=" & quoteShell(dataHome) & " HOME=" & quoteShell(home) & " "

proc work*(envPrefix: string): string =
  envPrefix & quoteShell(Binary) & " "

proc resetDir*(path: string) =
  removeDir(path)
  createDir(path)
