require("config.lsp.diagnostics")
require("config.lsp.hover")
require("config.lsp.attach")

-- Distinct filetypes route compose/workflow files to the right servers and linters;
-- Tree-sitter still resolves them to the yaml parser.
vim.filetype.add({
  pattern = {
    ["compose[%w.-]*%.ya?ml"] = "yaml.docker-compose",
    ["docker%-compose[%w.-]*%.ya?ml"] = "yaml.docker-compose",
    [".*/%.github/workflows/[^/]+%.ya?ml"] = "yaml.github",
  },
})

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      diagnostics = { globals = { "vim" } },
      hint = { enable = true },
      telemetry = { enable = false },
    },
  },
})
-- Hover/completion/validation from $schema; formatting stays with efm/fixjson.
vim.lsp.config("jsonls", {
  init_options = { provideFormatter = false },
})

-- Schemas (GitHub workflows, compose spec, ...) come from SchemaStore automatically; formatting stays with efm/prettier.
local yamlls = vim.lsp.config.yamlls
-- Compose gets its own validation-only client: docker_language_server owns hover/completion there.
-- One client can't toggle hover per buffer, and nvim shows every client's hover.
local yamlls_compose = vim.deepcopy(yamlls)
yamlls_compose.filetypes = { "yaml.docker-compose" }
yamlls_compose.settings.yaml.hover = false
yamlls_compose.settings.yaml.completion = false
vim.lsp.config("yamlls_compose", yamlls_compose)
vim.lsp.config("yamlls", {
  filetypes = vim.list_extend(
    { "yaml.github" },
    vim.tbl_filter(function(ft)
      return ft ~= "yaml.docker-compose"
    end, yamlls.filetypes)
  ),
})

-- Docker's server adds BuildKit checks and Scout hovers on top of dockerls; drop issues both report.
vim.lsp.config("docker_language_server", {
  init_options = {
    dockerfileExperimental = { removeOverlappingIssues = true },
    telemetry = "off",
  },
})

-- rust-analyzer is a rustup component (installed by mise), not a Mason package, so it matches the toolchain.
vim.lsp.config("rust_analyzer", {
  settings = {
    ["rust-analyzer"] = {
      check = { command = "clippy" },
    },
  },
})

require("config.lsp.typescript")
require("config.lsp.efm")

vim.lsp.enable({
  "lua_ls",
  "bashls",
  "jsonls",
  "tsc",
  "ts_ls",
  "eslint",
  -- oxlint/oxfmt require project config markers, coexisting with eslint/prettier elsewhere.
  "oxlint",
  "oxfmt",
  "rust_analyzer",
  "yamlls",
  "yamlls_compose",
  "dockerls",
  "docker_language_server",
  "efm",
})
