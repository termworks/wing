import std/[os, strutils]

import test_support

compileBinary()

# A template tree that exists only on disk: nothing here is compiled into the binary.
let tplRoot = "/tmp/work-lua-templates"
let cfgHome = "/tmp/work-lua-config"
let outRoot = "/tmp/work-lua-out"
resetDir(tplRoot)
resetDir(cfgHome)
removeDir(outRoot)
createDir(tplRoot / "common")
createDir(tplRoot / "mine")
createDir(cfgHome / "work")

writeFile(tplRoot / "mine" / "template.lua", """
local work = require("work")
work.template("mine", {
  description = "declared on disk",
  language = "text",
  framework = "cli",
  tags = { "local", "text" },
})
""")
writeFile(tplRoot / "mine" / "README.md",
    "hello {{project_name}} built {{stamp}} by {{author}}")

let envPrefix = freshEnv("lua") & "XDG_CONFIG_HOME=" & quoteShell(cfgHome) &
    " WORK_TEMPLATE_DIR=" & quoteShell(tplRoot) & " "
let work = work(envPrefix)

# --- a template declared in Lua is found, with no user config yet ---------------
let declared = checked(work & "template builtins list --raw")
doAssert declared.contains("mine\ttext\t"), declared
doAssert not declared.contains("python\t"),
    "only the on-disk tree should be visible: " & declared

let describedByManifest = checked(work & "template builtins list")
doAssert describedByManifest.contains("declared on disk"), describedByManifest

# --- the user config is loaded after the manifests, so the same name replaces ---
writeFile(cfgHome / "work" / "init.lua", """
local work = require("work")

work.template("mine", {
  description = "replaced by the user config",
  language = "text",
  tags = { "mine" },
})

work.placeholders["{{author}}"] = "someone"
work.placeholders["{{stamp}}"] = function(ctx)
  return ctx.template .. "/" .. ctx.name .. "/" .. ctx.flavour
end

work.on.apply(function(ctx) print("HOOK1 " .. ctx.template) end)
work.on.apply(function(ctx) error("this handler is broken") end)
work.on.apply(function(ctx) print("HOOK3 " .. ctx.path) end)
""")

let overridden = checked(work & "template builtins list")
doAssert overridden.contains("replaced by the user config"), overridden
doAssert not overridden.contains("declared on disk"),
    "re-registering a name should replace it, not add a second: " & overridden

# --- apply: placeholders resolve and every handler runs ------------------------
discard checked(work & "init")
let applied = checked(work & "template apply mine " & quoteShell(outRoot) &
    " --name demo_thing")

doAssert applied.contains("HOOK1 mine"), applied
doAssert applied.contains("HOOK3 " & outRoot), applied
# One that raises is reported and the rest still run, and the message names the file it came from.
doAssert applied.contains("this handler is broken"), applied
doAssert applied.contains("init.lua"), applied
doAssert applied.find("HOOK1") < applied.find("HOOK3"), "handlers run in registration order"

let rendered = readFile(outRoot / "README.md")
doAssert rendered.contains("hello demo_thing"), rendered
doAssert rendered.contains("by someone"),
    "a string placeholder should resolve: " & rendered
doAssert rendered.contains("built mine/demo_thing/"),
    "a computed placeholder should see the context: " & rendered

# The manifest describes the template; it must not land in what the template produces.
doAssert not fileExists(outRoot / "template.lua")

# --- a broken manifest names its own file rather than disappearing quietly -----
let brokenRoot = "/tmp/work-lua-broken"
resetDir(brokenRoot)
createDir(brokenRoot / "oops")
writeFile(brokenRoot / "oops" / "template.lua", "this is not lua at all(")
let brokenPrefix = freshEnv("luabroken") & "WORK_TEMPLATE_DIR=" &
    quoteShell(brokenRoot) & " "
let broken = run(brokenPrefix & quoteShell(Binary) & " template builtins list")
doAssert broken.code != 0, broken.output
doAssert broken.output.contains("template.lua"), broken.output
