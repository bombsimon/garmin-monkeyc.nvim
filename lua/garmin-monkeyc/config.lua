-- Resolved plugin options.
--
-- setup() populates this once; feature modules that run long after setup
-- (build/run commands) read from it instead of threading opts around.

local sdk = require("garmin-monkeyc.sdk")

local M = {}

-- Defaults live here so both the code and the README reference one list.
M.options = {
  on_attach = nil,
  capabilities = nil,
  -- one of require("garmin-monkeyc").type_check_levels
  type_check_level = "Default",
  -- compiler optimization level for builds/exports; one of
  -- require("garmin-monkeyc").optimization_levels. "Default" omits -O so the
  -- compiler uses its own default (matching VS Code's default setting).
  optimization_level = "Default",
  -- "snippet" (name() with cursor inside) | "strip" (just name)
  function_completion = "snippet",
  -- "Sdks" directory; defaults per-OS via sdk.default_sdk_path()
  sdk_path = nil,
  -- device id to type-check against; nil = none (like VS Code before a build)
  device = nil,
  -- absolute path to the developer key (.der) used to sign builds (-y);
  -- required by :MonkeyC build / build-for-device / run / test
  developer_key = nil,
  -- skip the server's prepareRename step for renames. prepareRename refuses to
  -- rename while the workspace has any errors; set this true to rename directly
  -- regardless (renames may be incomplete if the workspace does not resolve).
  rename_skip_prepare = false,
  -- root of the Java install to run the SDK's JVM tools with (its bin/java);
  -- nil = `java` on PATH
  java_path = nil,
  -- jungle files to build with, relative to the project directory, as a list
  -- or a ";"-separated string. nil = every *.jungle in the project directory.
  -- A barrels.jungle next to the manifest is always appended (like VS Code).
  jungle_files = nil,
  -- extra compiler arguments, as a list or a whitespace-separated string;
  -- appended to every build and passed to the language server
  compiler_options = nil,
  -- pass -w to the compiler and have the language server publish warnings
  compiler_warnings = true,
}

-- Accept a list or a string split on `separator_pattern`, returning a list or nil.
local function to_list(value, separator_pattern)
  if type(value) == "string" then
    local items = vim.split(value, separator_pattern, { trimempty = true })

    return #items > 0 and vim.tbl_map(vim.trim, items) or nil
  end

  return value
end

function M.setup(opts)
  M.options = vim.tbl_extend("force", M.options, opts or {})

  M.options.sdk_path = M.options.sdk_path or sdk.default_sdk_path()

  if M.options.developer_key then
    M.options.developer_key = vim.fn.expand(M.options.developer_key)
  end

  if M.options.java_path then
    M.options.java_path = vim.fn.expand(M.options.java_path)
  end

  M.options.jungle_files = to_list(M.options.jungle_files, ";")
  M.options.compiler_options = to_list(M.options.compiler_options, "%s+") or {}

  return M.options
end

return M
