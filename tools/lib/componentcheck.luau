--!nocheck
-- tools/lib/componentcheck.luau
-- Renders the kit's components in a sandbox (tools/lib/reactstub.luau: a React stand-in, stub
-- services) in both presets and on desktop and phone, and checks what they draw. Called from
-- tools/check.luau with its ok() reporter.

local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")
local Stub = require("./reactstub")

local Check = {}

function Check.run(ok)
	local React = Stub.react()
	local g = Stub.globals()
	local cache = {}
	local loadModule

	local function proxy(parts)
		return setmetatable({ __parts = parts }, {
			__index = function(self, key)
				local p = table.clone(rawget(self, "__parts"))
				if key == "Parent" then
					table.remove(p)
				else
					table.insert(p, key)
				end
				return proxy(p)
			end,
		})
	end

	local env = {
		Color3 = roblox.Color3,
		ColorSequence = roblox.ColorSequence,
		ColorSequenceKeypoint = roblox.ColorSequenceKeypoint,
		NumberSequence = roblox.NumberSequence,
		NumberSequenceKeypoint = roblox.NumberSequenceKeypoint,
		NumberRange = roblox.NumberRange,
		Vector2 = roblox.Vector2,
		Vector3 = roblox.Vector3,
		CFrame = roblox.CFrame,
		UDim = roblox.UDim,
		UDim2 = roblox.UDim2,
		Rect = roblox.Rect,
		Font = roblox.Font,
		Enum = roblox.Enum,
		game = g.game,
		Instance = g.Instance,
		task = g.task,
		workspace = g.workspace,
		TweenInfo = g.TweenInfo,
	}

	function loadModule(parts)
		local path = table.concat(parts, "/")
		if cache[path] ~= nil then
			return cache[path]
		end
		if path == "src/StudKit/Packages" then
			cache[path] = { React = React, ReactRoblox = {} }
			return cache[path]
		end
		local file = path .. ".luau"
		assert(fs.isFile(file), "module not found: " .. file)
		local moduleEnv = table.clone(env)
		moduleEnv.script = proxy(parts)
		moduleEnv.require = function(p)
			return loadModule(rawget(p, "__parts"))
		end
		local fn = luau.load(luau.compile(fs.readFile(file)), { debugName = file, environment = moduleEnv })
		local result = fn()
		cache[path] = result
		return result
	end

	local function kit(name)
		local parts = { "src", "StudKit" }
		for p in string.gmatch(name, "[^/]+") do
			table.insert(parts, p)
		end
		return loadModule(parts)
	end

	local Provider = kit("Core/Provider")
	local Theme = kit("Core/Theme")
	local Scale = kit("Core/Scale")
	local e = React.createElement
	local V2 = roblox.Vector2

	local DEVICES = {
		desktop = { viewport = V2.new(1920, 1080), touch = false },
		phone = { viewport = V2.new(844, 390), touch = true },
	}
	local function scaleValue(device)
		local d = DEVICES[device]
		local s = Scale.compute(d.viewport, d.touch)
		return {
			scale = s,
			touch = d.touch,
			device = Scale.device(d.viewport, d.touch),
			viewport = d.viewport,
			design = Scale.designSize(d.viewport, s),
			safe = Scale.safeRect(d.viewport, s, 58, nil, { left = 18, top = 12, right = 18, bottom = 18 }),
			-- (as Provider: the touch controls at rest, which windows keep clear of)
			zones = if d.touch then Scale.touchZones(d.viewport, s, Theme.layout) else nil,
		}
	end

	-- render an element under a preset + device; returns the tree or nil + error
	local function renderIn(preset, device, element)
		Provider.ThemeContext.current = Theme.build(preset)
		Provider.ScaleContext.current = scaleValue(device)
		local okRender, tree = pcall(Stub.render, element)
		Provider.ThemeContext.current = nil
		Provider.ScaleContext.current = nil
		if not okRender then
			return nil, tostring(tree)
		end
		return tree
	end

	-- run `make()` -> element in every preset x device; `expect(tree, preset, device)` -> ok, detail
	local function case(name, make, expect)
		for _, preset in { "Toy", "Glass", "Worn" } do
			for _, device in { "desktop", "phone" } do
				local tree, err = renderIn(preset, device, make(preset, device))
				ok(tree ~= nil, `{name} renders ({preset}, {device})`, err)
				if tree and expect then
					local good, detail = expect(tree, preset, device)
					ok(good ~= false, `{name} ({preset}, {device})`, detail)
				end
			end
		end
	end

	Check.case = case
	Check.kit = kit
	Check.scaleValue = scaleValue
	Check.e = e
	Check.React = React
	Check.Stub = Stub
	Check.renderIn = renderIn

	local cases = require("./componentcases")
	cases(Check, ok)

	-- Core/Hooks, the memoized modules, Badge countdownTo
	require("./hookscases")(Check, ok)

	-- the Worn slots (texture, frame, accents, icon swaps)
	require("./worncases")(Check, ok)

	-- the blocks (docs/BLOCKS.md): every tools/lib/blockcases/*.luau, sorted; each returns
	-- function(C, ok) like componentcases
	local dir = "tools/lib/blockcases"
	if fs.isDir(dir) then
		local names = {}
		for _, name in fs.readDir(dir) do
			if string.match(name, "%.luau$") then
				table.insert(names, (string.gsub(name, "%.luau$", "")))
			end
		end
		table.sort(names)
		for _, name in names do
			require("./blockcases/" .. name)(Check, ok)
		end
	end
end

return Check
