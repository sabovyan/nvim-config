CWD = {}

local function get_buffer_path()
	local buf_name = vim.api.nvim_buf_get_name(0)
	return vim.loop.fs_realpath(buf_name) or buf_name
end

local function get_search_path()
	local buf_path = get_buffer_path()

	if buf_path == nil or buf_path == "" then
		return nil
	end

	if vim.fn.isdirectory(buf_path) == 1 then
		return buf_path
	end

	return vim.fs.dirname(buf_path)
end

local function get_nearest_package_root()
	local search_path = get_search_path()

	if search_path == nil or search_path == "" then
		return nil
	end

	local package_json = vim.fs.find("package.json", { path = search_path, upward = true })[1]

	if package_json == nil then
		return nil
	end

	return vim.fs.dirname(package_json)
end

local function get_git_root()
	local search_path = get_search_path()

	if search_path == nil or search_path == "" then
		return nil
	end

	local git_dir = vim.fs.find(".git", { path = search_path, upward = true })[1]

	if git_dir == nil then
		return nil
	end

	return vim.fs.dirname(git_dir)
end

local function get_lsp_name_by_ft()
	local ft = vim.api.nvim_buf_get_option(0, "filetype")

	local ftToServerMap = {
		typescript = "vtsls",
		javascript = "vtsls",
		typescriptreact = "vtsls",
		javascriptreact = "vtsls",
		lua = "lua_ls",
	}
	return ftToServerMap[ft]
end

---@param client_name string
-- TODO most probably client_name is useless
local function get_cwd_by_lsp(client_name)
	local roots = {} ---@type string[]

	local bufnr = vim.api.nvim_get_current_buf()
	local clients = vim.lsp.get_clients({ bufnr })

	local buff_path = get_buffer_path()

	for _, client in pairs(clients) do
		if client.name == client_name then
			-- only check workspace folders, since we're not interested in clients
			-- running in single file mode
			local workspace = client.config.workspace_folders

			for _, ws in pairs(workspace or {}) do
				roots[#roots + 1] = vim.uri_to_fname(ws.uri)
			end
		end
	end

	local filtered = vim.tbl_filter(function(path)
		-- TODO make sure this is right solution
		return path and buff_path and buff_path:find(path, 1, true) == 1
	end, roots)

	table.sort(filtered, function(a, b)
		return #a > #b
	end)

	return filtered
end

--- Get the current working directory by filetype and lsp client.
--- If no client is found, return the current working directory
---@return string The current working directory
CWD.get_cwd = function()
	local package_root = get_nearest_package_root()

	if package_root ~= nil then
		return package_root
	end

	local ft_client_name = get_lsp_name_by_ft()

	if ft_client_name == nil then
		return vim.fn.getcwd()
	end

	local dirs = get_cwd_by_lsp(ft_client_name)

	return dirs[1] or vim.fn.getcwd()
end

CWD.get_root = function()
	return get_git_root() or vim.fn.getcwd()
end

return CWD
