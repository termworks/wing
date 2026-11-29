## `work completions` — bash, zsh, and fish completion scripts.

import std/strutils

import ../cliargs
import ../util

proc handleCompletions*(argsIn: seq[string]) =
  var args = argsIn
  rejectUnknownOptions(args)
  requireArgs(args, 1, "work completions bash|zsh|fish")
  let commands = "new todo plan doc search rules agent skill server project machine template env sync init data completions tui help"
  case args[0]
  of "bash":
    echo "complete -W '" & commands & "' work"
  of "zsh":
    echo "#compdef work"
    echo "_arguments '1:command:(" & commands & ")'"
  of "fish":
    for command in commands.splitWhitespace():
      echo "complete -c work -f -a " & command
  else:
    die("Unknown completion shell: " & args[0], 2)
