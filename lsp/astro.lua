---@brief
---
--- https://github.com/withastro/language-tools/tree/main/packages/language-server
---
--- `astro-ls` can be installed via `npm`:
--- ```sh
--- npm install -g @astrojs/language-server
--- ```
---
--- If typescript is installed globally, you might get the `\`typescript.tsdk\` init option is required` error.
--- You will need to manually pass the typescript SDK path. Here is an example of a Nix configuration where typescript is installed via Nix's Home-manager:
---
--- ```nix
--- { config, pkgs, ... }:
---
--- {
---   home.packages = with pkgs; [
---     typescript
---   ];
---
---   programs.neovim = {
---     plugins = with pkgs.vimPlugins; [
---       nvim-lspconfig
---     ];
---     extraPackages = with pkgs; [
---       astro-language-server
---     ];
---     initLua = ''
---       vim.lsp.config['astro'] = {
---         init_options = {
---           typescript = {
---             tsdk = ${pkgs.typescript}/lib/node_modules/typescript/lib,
---           },
---         },
---       }
---
---       vim.lsp.enable('astro')
---
---       -- ...
---     '';
---   };
--- }
--- ```
--- The path can also be passed via a variable, like `vim.g.tsdk = "${pkgs.typescript}/lib/node_modules/typescript/lib"` and then used in the Lua Neovim config.

local util = require 'lspconfig.util'

local function is_typescript_lib(path)
  if not path or path == '' then
    return false
  end

  return vim.uv.fs_stat(vim.fs.joinpath(path, 'typescript.js'))
    or vim.uv.fs_stat(vim.fs.joinpath(path, 'tsserverlibrary.js'))
end

local function get_global_typescript_lib_path()
  local npm_root = vim.trim(vim.fn.system({ 'npm', 'root', '-g' }))

  if vim.v.shell_error ~= 0 or npm_root == '' then
    return ''
  end

  local tsdk = vim.fs.joinpath(npm_root, 'typescript', 'lib')
  return is_typescript_lib(tsdk) and tsdk or ''
end

local function get_typescript_lib_from_bin(bin)
  local bin_path = vim.fn.exepath(bin)
  if bin_path == '' then
    return ''
  end

  for _, line in ipairs(vim.fn.readfile(bin_path)) do
    local absolute = line:match('"([^"]-/node_modules/typescript)/bin/tsc"')
      or line:match('"([^"]-/node_modules/typescript)/bin/tsserver"')
    if absolute then
      local tsdk = vim.fs.joinpath(absolute, 'lib')
      if absolute:sub(1, 9) == '$basedir/' then
        tsdk = vim.fs.joinpath(vim.fs.dirname(bin_path), absolute:sub(10), 'lib')
      end
      return is_typescript_lib(tsdk) and tsdk or ''
    end
  end

  return ''
end

local function get_typescript_lib_path(root_dir)
  local local_tsdk = util.get_typescript_server_path(root_dir)
  if is_typescript_lib(local_tsdk) then
    return local_tsdk
  end

  if is_typescript_lib(vim.g.tsdk) then
    return vim.g.tsdk
  end

  local global_tsdk = get_global_typescript_lib_path()
  if is_typescript_lib(global_tsdk) then
    return global_tsdk
  end

  local tsc_tsdk = get_typescript_lib_from_bin('tsc')
  if is_typescript_lib(tsc_tsdk) then
    return tsc_tsdk
  end

  return get_typescript_lib_from_bin('tsserver')
end

---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local cmd = 'astro-ls'
    if (config or {}).root_dir then
      local local_cmd = vim.fs.joinpath(config.root_dir, 'node_modules/.bin', cmd)
      if vim.fn.executable(local_cmd) == 1 then
        cmd = local_cmd
      end
    end
    return vim.lsp.rpc.start({ cmd, '--stdio' }, dispatchers)
  end,
  filetypes = { 'astro' },
  root_markers = { 'package.json', 'tsconfig.json', 'jsconfig.json', '.git' },
  init_options = {
    typescript = {
      tsdk = is_typescript_lib(vim.g.tsdk) and vim.g.tsdk or get_typescript_lib_path(vim.uv.cwd()),
    },
  },
  before_init = function(_, config)
    if config.init_options and config.init_options.typescript then
      config.init_options.typescript.tsdk = get_typescript_lib_path(config.root_dir)
    end
  end,
}
