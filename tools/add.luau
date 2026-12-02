--!nocheck
-- tools/add.luau  (run as `lune run add ...` from the StudKit repo root)
--
-- Copies StudKit components and blocks + everything they depend on into a game, shadcn-style.
-- A block (src/StudKit/Blocks, docs/BLOCKS.md) is a ready-made screen (SettingsMenu, HudShell):
-- it is copied exactly like a component, with its whole dependency closure. The game owns its
-- copies afterwards. Game-owned files (Packages.luau, GameTheme.luau) are copied only when
-- missing and never overwritten.
--
--   lune run add Button Window --into ../MyGame
--   lune run add SettingsMenu HudShell --into ../MyGame --dir src/shared/UI/StudKit
--   lune run add all --into ../MyGame --dir src/shared/UI/StudKit --force   (all = every component and block)
--
-- Options:
--   --into <gameRoot>   required: the game's project folder
--   --dir <relative>    destination inside the game (default src/shared/UI/StudKit)
--   --force            overwrite kit files that already exist (game-owned files are still kept)
--   --dry              print what would happen, copy nothing
--   --list             list the components, then the blocks, and exit

local fs = require("@lune/fs")
local process = require("@lune/process")
local Resolve = require("./lib/resolve")

local KIT = "src/StudKit"

local function readSources(): { [string]: string }
	local sources = {}
	local function walk(dir: string, prefix: string)
		for _, name in fs.readDir(dir) do
			local path = dir .. "/" .. name
			if fs.isDir(path) then
				walk(path, prefix .. name .. "/")
			elseif string.match(name, "%.luau$") then
				sources[prefix .. string.gsub(name, "%.luau$", "")] = fs.readFile(path)
			end
		end
	end
	walk(KIT, "")
	return sources
end

local function parseArgs(args: { string })
	local opts = { names = {}, dir = "src/shared/UI/StudKit", force = false, dry = false, list = false }
	local i = 1
	while i <= #args do
		local a = args[i]
		if a == "--into" then
			opts.into = args[i + 1]
			i += 1
		elseif a == "--dir" then
			opts.dir = args[i + 1]
			i += 1
		elseif a == "--force" then
			opts.force = true
		elseif a == "--dry" then
			opts.dry = true
		elseif a == "--list" then
			opts.list = true
		else
			table.insert(opts.names, a)
		end
		i += 1
	end
	return opts
end

local function ensureDir(path: string)
	local acc = ""
	for part in string.gmatch(path, "[^/\\]+") do
		acc = if acc == "" then part else acc .. "/" .. part
		if string.match(acc, "^%a:$") then
			continue -- drive letter
		end
		if not fs.isDir(acc) then
			fs.writeDir(acc)
		end
	end
end

local function main()
	if not fs.isDir(KIT) then
		error("run this from the StudKit repo root (src/StudKit not found)")
	end
	local opts = parseArgs(process.args)
	local sources = readSources()
	local graph = Resolve.graph(sources)

	if opts.list or #opts.names == 0 then
		print("StudKit components:")
		print("  " .. table.concat(Resolve.namesIn(graph, "Components"), ", "))
		print("StudKit blocks (ready-made screens, docs/BLOCKS.md):")
		local blocks = Resolve.namesIn(graph, "Blocks")
		print("  " .. (if #blocks > 0 then table.concat(blocks, ", ") else "(none)"))
		print(
			"usage: lune run add <Component|Block...|all> --into <gameRoot> [--dir src/shared/UI/StudKit] [--force] [--dry]"
		)
		return
	end
	if not opts.into then
		error("--into <gameRoot> is required")
	end

	local roots = {}
	for _, name in opts.names do
		if name == "all" then
			for key in graph do
				table.insert(roots, key)
			end
		else
			local key = Resolve.find(graph, name)
			if not key then
				error(`unknown component or block "{name}" (try --list)`)
			end
			table.insert(roots, key)
		end
	end
	local files, missing = Resolve.closure(graph, roots)
	if #missing > 0 then
		error("kit is inconsistent, missing modules: " .. table.concat(missing, ", "))
	end

	local dest = opts.into .. "/" .. opts.dir
	local copied, skipped, kept = 0, 0, 0
	for _, key in files do
		local target = dest .. "/" .. key .. ".luau"
		local exists = fs.isFile(target)
		local owned = Resolve.isGameOwned(key)
		local action
		if exists and owned then
			action = "keep (game-owned)"
			kept += 1
		elseif exists and not opts.force then
			action = "skip (exists; --force to overwrite)"
			skipped += 1
		else
			action = if exists then "overwrite" else "copy"
			copied += 1
			if not opts.dry then
				local parent = string.match(target, "^(.*)/[^/]+$")
				ensureDir(parent)
				fs.writeFile(target, sources[key])
			end
		end
		print(string.format("  %-28s %s", key, action))
	end
	print(`{if opts.dry then "[dry] " else ""}{copied} copied, {skipped} skipped, {kept} kept -> {dest}`)
	print("Needs React-lua (jsdotlua/react + react-roblox via Wally). Point StudKit/Packages.luau at them.")
end

main()
return nil
