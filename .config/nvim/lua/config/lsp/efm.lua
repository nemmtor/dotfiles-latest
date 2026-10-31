local stylua = require("efmls-configs.formatters.stylua")
local fish_indent = require("efmls-configs.formatters.fish_indent")
local prettier = require("efmls-configs.formatters.prettier")
local fixjson = require("efmls-configs.formatters.fixjson")
local shellcheck = require("efmls-configs.linters.shellcheck")
local shfmt = require("efmls-configs.formatters.shfmt")
-- Lint on open too, not only after edits; the yaml.github filetype scopes it to workflows.
local actionlint = vim.tbl_extend("force", require("efmls-configs.linters.actionlint"), { lintAfterOpen = true })
local hadolint = require("efmls-configs.linters.hadolint")

local languages = {
  css = { prettier },
  dockerfile = { hadolint },
  fish = { fish_indent },
  html = { prettier },
  javascript = { prettier },
  javascriptreact = { prettier },
  json = { fixjson },
  jsonc = { fixjson },
  lua = { stylua },
  markdown = { prettier },
  sh = { shellcheck, shfmt },
  typescript = { prettier },
  typescriptreact = { prettier },
  yaml = { prettier },
  ["yaml.docker-compose"] = { prettier },
  ["yaml.github"] = { prettier, actionlint },
}

vim.lsp.config("efm", {
  filetypes = vim.tbl_keys(languages),
  init_options = { documentFormatting = true },
  settings = { languages = languages },
})
