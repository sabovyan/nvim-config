local M = {}

--- @param packages table
M.install_LSP = function(packages)
	local registry = require("mason-registry")
	require("mason").setup()

	for i = 1, #packages do
		local installed = registry.is_installed(packages[i])
		if installed == false then
			print(string.format("%s is installing ......", packages[i]))
			registry.get_package(packages[i]):install()
			-- else
			-- 	print(string.format("%s is already installed!", packages[i]))
		end
	end
end

---@param path string
---@return string
function M.get_path_last_part(path)
	-- get last part of path
	return path:match("^.+/(.+)$")
end

--- True when the project pins a local TypeScript below 7 (no `--lsp` support),
--- so vtsls should handle it instead of the native `tsc` LSP.
---@param root string
---@return boolean
function M.uses_legacy_ts(root)
	if vim.fn.executable(vim.fs.joinpath(root, "node_modules/.bin/tsgo")) == 1 then
		return false
	end

	local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(root, "node_modules/typescript/package.json"))
	if not ok then
		return false
	end

	local decoded, pkg = pcall(vim.json.decode, table.concat(lines, "\n"))
	local version = decoded and vim.version.parse(pkg.version or "") or nil

	return version ~= nil and version.major < 7
end

return M
