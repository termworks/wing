## The `work` module every config sees, written in Lua and compiled in.
##
## The whole namespace lives here rather than being grown one registrar at a time from Nim, so the
## shape of `work.*` is readable in one place. Settings are assigned onto the table, behaviour is
## registered by calling it, and a config file returns nothing -- the host reads these tables back
## after every chunk has run.

const WorkPrelude* = """
local work = {}

-- Templates are registered by name into a table the host reads once every config has run. Keyed
-- rather than appended, so registering a name twice replaces it: that is what lets a user config
-- override a bundled template instead of ending up with two of them.
work.templates = {}
work.__root = ""
work.__owner = ""

function work.template(name, spec)
  if type(name) ~= "string" or name == "" then
    error("work.template requires a template name", 2)
  end
  if type(spec) ~= "table" then
    error("work.template('" .. tostring(name) .. "') requires a table", 2)
  end
  spec.name = name
  -- Where this was declared, so the spec can find its own files later. Set by the host before each
  -- manifest; empty for a user config, whose templates name an absolute `dir` instead.
  spec.__root = work.__root or ""
  work.templates[name] = spec
end

-- Placeholder tokens, keyed by the token they replace. The value is a string, or a function of the
-- apply context returning one. Keyed for the same reason templates are: a config can replace what
-- a bundled manifest set up.
work.placeholders = {}

-- Behaviour, registered rather than assigned into a single hook field, so a config is as many
-- small named functions as it wants and one that raises does not cost the rest.
work.on = {}

work.on._apply = {}
function work.on.apply(handler)
  if type(handler) ~= "function" then
    error("work.on.apply requires a function", 2)
  end
  work.on._apply[#work.on._apply + 1] = handler
end

-- Logic a template brings with it, registered from its own init.lua. `work.__owner` is set by the
-- host to the template whose file is being read, so a hook lands on that template alone. Registered
-- from a user config there is no owner, and the hook applies to every template -- one rule, and it
-- reads the same in both places.
work.checks = {}
work.filters = {}

local function scope()
  return work.__owner or ""
end

local function append(into, handler, what)
  if type(handler) ~= "function" then
    error("work.on." .. what .. " requires a function", 3)
  end
  local key = scope()
  into[key] = into[key] or {}
  into[key][#into[key] + 1] = handler
end

-- Runs before a template writes anything. Return `{ refuse = "why" }` to stop the apply; return
-- nothing to let it continue. Warning and carrying on is the common case, which is why saying
-- nothing is what happens by default.
function work.on.check(handler)
  append(work.checks, handler, "check")
end

-- Runs for every file a template would write, with `{ rel = ..., template = ..., flavour = ... }`.
-- Return `{ skip = true }` to leave it out. Anything else writes the file as usual.
function work.on.file(handler)
  append(work.filters, handler, "file")
end

-- Reserved, and deliberately named now rather than later: the namespace is settled so that adding
-- machines or sync does not have to reshape what templates already occupy.
--   work.machine(name, spec)
--   work.sync(name, spec)
--   work.tui.keys[key] = handler

_G.work = work
package.loaded["work"] = work
return work
"""
