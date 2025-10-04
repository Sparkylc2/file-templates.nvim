local M = {}

M.config = {
	templates = {
		tex = {
			["main.tex"] = [[
\documentclass{article}
\begin{document}

\end{document}
]],
		},
		cpp = {
			Makefile = [[
CXX = g++
CXXFLAGS = -Wall -Wextra -std=c++17

all: main

main: main.cpp
	$(CXX) $(CXXFLAGS) -o main main.cpp

clean:
	rm -f main
]],
			["main.cpp"] = [[
#include <iostream>

int main() {
	std::cout << "Hello, World!" << std::endl;
	return 0;
}
]],
		},
		py = {
			["main.py"] = [[
#!/usr/bin/env python3

def main():
	pass

if __name__ == "__main__":
	main()
]],
		},
	},
}

local last_dirs = {
	oil = nil,
	neotree = nil,
	netrw = nil,
}

local function get_oil_dir()
	local ok, oil = pcall(require, "oil")
	if not ok then
		return nil
	end
	local dir = oil.get_current_dir()
	if dir then
		last_dirs.oil = dir
	end
	return dir
end

local function get_neotree_dir()
	local ok, manager = pcall(require, "neo-tree.sources.manager")
	if not ok then
		return nil
	end

	local state = manager.get_state("filesystem")
	if not state then
		return nil
	end

	local dir = state.path
	if dir then
		last_dirs.neotree = dir
	end
	return dir
end

local function get_netrw_dir()
	if vim.bo.filetype == "netrw" then
		local dir = vim.b.netrw_curdir
		if dir then
			last_dirs.netrw = dir
			return dir
		end
	end
	return nil
end

local function get_explorer_dir()
	local oil_dir = get_oil_dir()
	if oil_dir then
		return oil_dir, "oil"
	end

	local neotree_dir = get_neotree_dir()
	if neotree_dir then
		return neotree_dir, "neo-tree"
	end

	local netrw_dir = get_netrw_dir()
	if netrw_dir then
		return netrw_dir, "netrw"
	end

	if last_dirs.oil then
		return last_dirs.oil, "oil (last)"
	end

	if last_dirs.neotree then
		return last_dirs.neotree, "neo-tree (last)"
	end

	if last_dirs.netrw then
		return last_dirs.netrw, "netrw (last)"
	end

	return nil, nil
end

local function refresh_explorer(explorer_type, dir)
	if explorer_type:match("^oil") then
		local ok, oil = pcall(require, "oil")
		if ok then
			vim.schedule(function()
				oil.open(dir)
			end)
		end
	elseif explorer_type:match("^neo%-tree") then
		vim.schedule(function()
			vim.cmd("Neotree reveal")
		end)
	elseif explorer_type:match("^netrw") then
		vim.schedule(function()
			vim.cmd("edit " .. vim.fn.fnameescape(dir))
		end)
	end
end

local function create_files(template_name)
	local template = M.config.templates[template_name]
	if not template then
		vim.notify("Template '" .. template_name .. "' not found", vim.log.levels.ERROR)
		return
	end

	local dir, explorer_type = get_explorer_dir()
	if not dir then
		vim.notify("No file explorer directory found. Open Oil, Neo-tree, or Netrw first.", vim.log.levels.WARN)
		return
	end

	if template.pre and type(template.pre) == "function" then
		local ok, err = pcall(template.pre, dir)
		if not ok then
			vim.notify("Pre callback failed: " .. tostring(err), vim.log.levels.ERROR)
			return
		end
	end

	local files_created = {}
	for filename, content in pairs(template) do
		if type(content) == "string" then
			local filepath = dir .. "/" .. filename
			local file = io.open(filepath, "w")
			if file then
				file:write(content)
				file:close()
				table.insert(files_created, filename)
			else
				vim.notify("Failed to create " .. filename, vim.log.levels.ERROR)
			end
		end
	end

	if #files_created > 0 then
		refresh_explorer(explorer_type, dir)
		vim.notify("Created in " .. dir .. ": " .. table.concat(files_created, ", "))
	end

	if template.post and type(template.post) == "function" then
		local ok, err = pcall(template.post, dir, files_created)
		if not ok then
			vim.notify("Post callback failed: " .. tostring(err), vim.log.levels.ERROR)
		end
	end
end

local function setup_tracking()
	vim.api.nvim_create_autocmd({ "BufEnter", "DirChanged" }, {
		callback = function()
			get_oil_dir()
			get_neotree_dir()
			get_netrw_dir()
		end,
	})
end

function M.setup(opts)
	opts = opts or {}

	if opts.templates then
		M.config.templates = vim.tbl_deep_extend("force", M.config.templates, opts.templates)
	end

	setup_tracking()

	vim.api.nvim_create_user_command("Mk", function(cmd_opts)
		local template_name = cmd_opts.args
		if template_name == "" then
			local available = vim.tbl_keys(M.config.templates)
			table.sort(available)
			vim.notify("Available templates: " .. table.concat(available, ", "), vim.log.levels.INFO)
			return
		end
		create_files(template_name)
	end, {
		nargs = "?",
		complete = function()
			local templates = vim.tbl_keys(M.config.templates)
			table.sort(templates)
			return templates
		end,
		desc = "Create files from template in current/last explorer directory",
	})
end

return M
