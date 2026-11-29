import std/os

import work/app
import work/tui/app as tui

when isMainModule:
  var args = commandLineParams()
  if args.len == 0 or args[0] in ["tui", "ui", "dashboard"]:
    if args.len > 0:
      args.delete(0)
    tui.runTui(args)
  else:
    app.main()
