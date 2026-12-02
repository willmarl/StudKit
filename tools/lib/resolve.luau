--!nocheck
-- tools/lib/resolve.luau
-- Dependency resolution for `lune run add`: parse `require(script.Parent...)` chains in each
-- kit module, build the graph, and compute the transitive closure for a set of components.
-- Pure (string in, tables out) so tools/check.luau can unit-test it.

local Resolve = {}

-- Game-owned files: copied only when missing, never overwritten, always included.
Resolve.GAME_OWNED = { "Packages", "GameTheme" }

local function split(path: string): { string }
	local out = {}
	for part in string.gmatch(path, "[^/]+") do
		table.insert(out, part)
	end
	return out
end
Resolve.split = split

--[[
	Module keys are paths relative to the kit root without extension, "/"-separated:
	"Core/Theme", "Components/Button", "Packages".
	A module at "Components/Button" has `script` = the module and `script.Parent` = folder
	"Components". Each extra `.Parent` goes one folder up; the remaining names go down.
]]
function Resolve.requiresOf(source: string, key: string): { string }
	local parts = split(key)
	table.remove(parts) -- the module's folder
	local found, seen = {}, {}
	for chain in string.gmatch(source, "require%(%s*script([%.%w_]*)%s*%)") do
		local names = {}
		for name in string.gmatch(chain, "[%w_]+") do
			table.insert(names, name)
		end
		local folder = table.clone(parts)
		local i = 1
		if names[1] ~= "Parent" then
			-- script.Child (a module's own child) is not used in the kit; skip it
			continue
		end
		i = 2
		while names[i] == "Parent" do
			table.remove(folder)
			i += 1
		end
		for j = i, #names do
			table.insert(folder, names[j])
		end
		local dep = table.concat(folder, "/")
		if dep ~= "" and not seen[dep] then
			seen[dep] = true
			table.insert(found, dep)
		end
	end
	table.sort(found)
	return found
end

-- sources: { [key] = source } -> graph { [key] = { deps } }
function Resolve.graph(sources: { [string]: string }): { [string]: { string } }
	local g = {}
	for key, src in sources do
		g[key] = Resolve.requiresOf(src, key)
	end
	return g
end

-- The folders `find` searches by short name, in order. Blocks (docs/BLOCKS.md) are whole screens
-- built from components; they are found and copied exactly like components.
Resolve.FOLDERS = { "Components", "Blocks", "Primitives", "Core" }

-- Is this key a block (a ready-made screen in Blocks/)?
function Resolve.isBlock(key: string): boolean
	return string.match(key, "^Blocks/") ~= nil
end

-- The short names of the keys in one folder ("Components", "Blocks"), sorted.
function Resolve.namesIn(graph: { [string]: { string } }, folder: string): { string }
	local out = {}
	for key in graph do
		local name = string.match(key, "^" .. folder .. "/([^/]+)$")
		if name then
			table.insert(out, name)
		end
	end
	table.sort(out)
	return out
end

-- Find a module key by its short name ("Button", "HudShell") or full key ("Components/Button").
function Resolve.find(graph: { [string]: { string } }, name: string): string?
	if graph[name] then
		return name
	end
	for _, folder in Resolve.FOLDERS do
		local key = folder .. "/" .. name
		if graph[key] then
			return key
		end
	end
	local lower = string.lower(name)
	for key in graph do
		local parts = split(key)
		if string.lower(parts[#parts]) == lower then
			return key
		end
	end
	return nil
end

-- Transitive closure of `roots` (+ the game-owned files). Returns (sorted keys, missing deps).
function Resolve.closure(graph: { [string]: { string } }, roots: { string }): ({ string }, { string })
	local seen, missing, missingSeen = {}, {}, {}
	local stack = table.clone(roots)
	for _, k in Resolve.GAME_OWNED do
		table.insert(stack, k)
	end
	while #stack > 0 do
		local key = table.remove(stack)
		if seen[key] then
			continue
		end
		if graph[key] == nil then
			if not missingSeen[key] then
				missingSeen[key] = true
				table.insert(missing, key)
			end
			continue
		end
		seen[key] = true
		for _, dep in graph[key] do
			if not seen[dep] then
				table.insert(stack, dep)
			end
		end
	end
	local out = {}
	for key in seen do
		table.insert(out, key)
	end
	table.sort(out)
	table.sort(missing)
	return out, missing
end

function Resolve.isGameOwned(key: string): boolean
	return table.find(Resolve.GAME_OWNED, key) ~= nil
end

return Resolve
