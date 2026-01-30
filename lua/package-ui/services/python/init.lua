local M = {}

local function command_exists(cmd)
  local handle = io.popen(cmd .. " --version 2>/dev/null")
  if handle then
    local result = handle:read("*a")
    handle:close()
    return result and result ~= ""
  end
  return false
end

local function detect_python_tool()
  local cwd = vim.fn.getcwd()

  -- 1. uv.lock exists → "uv"
  if vim.fn.filereadable(cwd .. "/uv.lock") == 1 then
    return "uv"
  end

  -- 2. poetry.lock exists → "poetry"
  if vim.fn.filereadable(cwd .. "/poetry.lock") == 1 then
    return "poetry"
  end

  -- 3. Pipfile.lock or Pipfile exists → "pipenv"
  if vim.fn.filereadable(cwd .. "/Pipfile.lock") == 1 or vim.fn.filereadable(cwd .. "/Pipfile") == 1 then
    return "pipenv"
  end

  -- 4. pyproject.toml exists (no lockfile)
  if vim.fn.filereadable(cwd .. "/pyproject.toml") == 1 then
    -- a. Check config: opts.python_manager → use that
    local package_ui = require("package-ui")
    if package_ui.opts and package_ui.opts.python_manager then
      return package_ui.opts.python_manager
    end

    -- b. Check if `uv` command exists → "uv"
    if command_exists("uv") then
      return "uv"
    end

    -- c. Check if `poetry` command exists → "poetry"
    if command_exists("poetry") then
      return "poetry"
    end

    -- d. Fallback → "pip"
    return "pip"
  end

  -- 5. requirements.txt exists → "pip"
  if vim.fn.filereadable(cwd .. "/requirements.txt") == 1 then
    return "pip"
  end

  -- 6. fallback → "pip"
  return "pip"
end

function M.get_service()
  local tool = detect_python_tool()
  return require("package-ui.services.python." .. tool .. "_service")
end

M.detect_python_tool = detect_python_tool

return M
