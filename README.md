# file-templates.nvim

Create files from configurable templates in any Neovim file explorer (Oil, Neo-tree, or Netrw).

## Features

-  Quick file creation with the `:Mk` command
-  Works with **Oil.nvim**, **Neo-tree**, and **Netrw**
-  Fully configurable templates
-  Support for multi-file templates (e.g., create both Makefile and main.cpp)
-  Pre/post command callbacks for more complex workflows
-  Remembers last explorer directory even when you've switched buffers
-  Automatically refreshes the explorer after file creation

## How It Works

The plugin detects which file explorer you're using and creates files in the appropriate directory:

1. **Active Explorer**: If you're currently in an Oil, Neo-tree, or Netrw buffer, files are created in that directory
2. **Last Directory**: If you've switched to another buffer, files are created in the last directory from your most recently used explorer
3. **Tracking**: Tracks directory changes across all supported explorers

## Requirements

- Neovim >= 0.9.0
- At least one of:
  - [oil.nvim](https://github.com/stevearc/oil.nvim)
  - [neo-tree.nvim](https://github.com/nvim-neo-tree/neo-tree.nvim)
  - Netrw (built-in)

## Installation 
lazy.nvim

```lua
{
	"sparkylc2/file-templates.nvim",
	opts = {
		-- your config here
	},
}
```

packer.nvim

```lua
use {
	'sparkylc2/file-templates.nvim',
	config = function()
		require('file-templates').setup({
			-- your config here
		})
	end
}
```

## Configuration

### Default Templates

The plugin comes with some basic templates:

```lua
require('file-templates').setup({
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
})
```

### Custom Templates

#### Simple Single-File Template

```lua
require('file-templates').setup({
	templates = {
		sh = { -- "sh" becomes the template name
			["script.sh"] = [[ -- the filename and its contents
#!/bin/bash
set -euo pipefail

]],
		},
	},
})
```

#### Multi-File Template

```lua
require('file-templates').setup({
	templates = {
		rust = { -- use a list of files for multi-file templates
			["Cargo.toml"] = [[
[package]
name = "my-project"
version = "0.1.0"
edition = "2021"

[dependencies]
]],
			["src/main.rs"] = [[
fn main() {
	println!("Hello, world!");
}
]],
			[".gitignore"] = [[
/target
Cargo.lock
]],
		},
	},
})
```

### Pre/Post Callbacks

Execute custom logic before or after file creation:

```lua
require('file-templates').setup({
	templates = {
		web = {
			["index.html"] = [[
<!DOCTYPE html>
<html>
<head>
	<title>New Project</title>
	<link rel="stylesheet" href="style.css">
</head>
<body>
	<script src="script.js"></script>
</body>
</html>
]],
			["style.css"] = [[
* {
	margin: 0;
	padding: 0;
	box-sizing: border-box;
}

body {
	font-family: system-ui, -apple-system, sans-serif;
}
]],
			["script.js"] = "// javascript",
			
			-- Runs before any files are created
			pre = function(dir)
				print("Creating web project in: " .. dir)
				-- Could run mkdir, git init, etc.
			end,
			
			-- Runs after all files are created
			-- Receives the directory and list of created files
			post = function(dir, files_created)
				print("Created " .. #files_created .. " files")
				-- Auto-open the main file
				vim.schedule(function()
					vim.cmd("edit " .. dir .. "/index.html")
				end)
			end,
		},
	},
})
```

### Example with Git Integration

```lua
require('file-templates').setup({
	templates = {
		node = {
			["package.json"] = [[
{
  "name": "my-project",
  "version": "1.0.0",
  "main": "index.js",
  "scripts": {
    "start": "node index.js"
  }
}
]],
			["index.js"] = [[
console.log('Hello, world!');
]],
			[".gitignore"] = [[
node_modules/
*.log
.env
]],
			["README.md"] = [[
# My Project

## Installation
...
```

### Basic Usage

1. Open any file explorer (Oil, Neo-tree, or Netrw)
2. Navigate to desired directory
3. Run `:Mk <template_name>` to create files
4. Files are created and the explorer refreshes automatically

### Examples

```vim
" Create a LaTeX project
:Mk tex

" Create a C++ project with Makefile
:Mk cpp

" Create a Python script
:Mk py

" List all available templates
:Mk
```

### Works Across Buffers

The plugin remembers your last explorer directory, so you can:

1. Open Neo-tree and navigate to `/projects/myapp`
2. Switch to a different buffer to work
3. Run `:Mk node` - files are created in `/projects/myapp`
4. Explorer automatically refreshes to show new files

### Tab Completion

The `:Mk` command supports tab completion for all configured template names:

```vim
:Mk <Tab>
" Shows: cpp  node  py  rust  sh  tex  web
```

## File Explorer Compatibility

### Oil.nvim
- Detects current directory via `oil.get_current_dir()`
- Automatically refreshes Oil buffer after file creation
- Works seamlessly with Oil's buffer-based navigation

### Neo-tree
- Detects current directory from Neo-tree state
- Automatically reveals new files in the tree
- Works with all Neo-tree sources (filesystem, buffers, git)

### Netrw
- Detects current directory from `b:netrw_curdir`
- Refreshes netrw buffer to show new files
- Works with Netrw's built-in directory navigation

## License

MIT
