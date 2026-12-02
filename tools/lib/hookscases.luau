--!nocheck
-- tools/lib/hookscases.luau
-- Core/Hooks (cheap HUD re-renders) and the memoized kit modules, called from
-- tools/lib/componentcheck.luau with its Check table and ok() reporter.
--   - same / shallowEqual / memo
--   - useAttributes on a live mini React (state, effects, cleanup) and a fake Instance: an
--     attribute the component did not ask for never re-renders it (HP regen writes one ~5x/s)
--   - every primitive / component a HUD draws many of is React.memo'd (the stub's memo object)
--   - Badge countdownTo: the pill shows the time left and is gone at zero

local fs = require("@lune/fs")
local luau = require("@lune/luau")

-- a one-component React with real state, effects (run after each render, cleaned up on a deps
-- change or unmount) and a re-render whenever a setter really changes a value
local function liveReact()
	local R = {}
	local cells, effects, idx = {}, {}, 0
	local dirty = false
	local pending = {}

	local function depsChanged(a, b)
		if a == nil or b == nil then
			return true
		end
		if #a ~= #b then
			return true
		end
		for i = 1, #a do
			if a[i] ~= b[i] then
				return true
			end
		end
		return false
	end

	function R.useState(init)
		idx += 1
		local i = idx
		if cells[i] == nil then
			cells[i] = { v = if type(init) == "function" then init() else init }
		end
		local cell = cells[i]
		return cell.v, function(u)
			local nv = if type(u) == "function" then u(cell.v) else u
			if nv ~= cell.v then
				cell.v = nv
				dirty = true
			end
		end
	end
	function R.useRef(v)
		idx += 1
		if cells[idx] == nil then
			cells[idx] = { current = v }
		end
		return cells[idx]
	end
	function R.useEffect(fn, deps)
		idx += 1
		local slot = effects[idx]
		if slot == nil or depsChanged(slot.deps, deps) then
			table.insert(pending, { i = idx, fn = fn, deps = deps })
		end
	end
	function R.useMemo(fn)
		return fn()
	end
	function R.useCallback(fn)
		return fn
	end

	local h = { React = R, renders = 0 }
	function h.mount(component, props)
		h.component, h.props = component, props
		h.flush(true)
	end
	-- render (again while a setter changed state), then run the pending effects
	function h.flush(force)
		local guard = 0
		while force or dirty do
			force, dirty = false, false
			guard += 1
			assert(guard < 50, "render loop")
			idx = 0
			pending = {}
			h.renders += 1
			h.result = h.component(h.props)
			for _, p in pending do
				local old = effects[p.i]
				if old and old.cleanup then
					old.cleanup()
				end
				effects[p.i] = { deps = p.deps, cleanup = p.fn() }
			end
		end
	end
	function h.unmount()
		for _, slot in effects do
			if slot.cleanup then
				slot.cleanup()
			end
		end
		effects = {}
	end
	return h
end

-- a stand-in Instance: attributes + an AttributeChanged signal that fires on a real change
local function fakeInstance(attrs)
	local listeners = {}
	local inst = { attrs = attrs, connections = 0 }
	function inst.GetAttribute(self, n)
		return self.attrs[n]
	end
	function inst.SetAttribute(self, n, v)
		if self.attrs[n] == v then
			return
		end
		self.attrs[n] = v
		for _, c in table.clone(listeners) do
			if c.on then
				c.fn(n)
			end
		end
	end
	inst.AttributeChanged = {
		Connect = function(_, fn)
			local c = { fn = fn, on = true }
			table.insert(listeners, c)
			inst.connections += 1
			return {
				Disconnect = function()
					if c.on then
						c.on = false
						inst.connections -= 1
					end
				end,
			}
		end,
	}
	return inst
end

-- Core/Hooks loaded against a given React (the live one, or one without memo)
local function loadHooks(ReactImpl)
	local any
	any = setmetatable({}, {
		__index = function()
			return any
		end,
	})
	local src = fs.readFile("src/StudKit/Core/Hooks.luau")
	local fn = luau.load(luau.compile(src), {
		debugName = "Core/Hooks (live)",
		environment = {
			script = any,
			require = function()
				return { React = ReactImpl }
			end,
		},
	})
	return fn()
end

return function(C, ok)
	local e, kit, Stub, case = C.e, C.kit, C.Stub, C.case

	--------------------------------------------------------------------------
	-- same / shallowEqual / memo
	--------------------------------------------------------------------------
	local Hooks = kit("Core/Hooks")
	ok(Hooks.same({ a = 1, b = { c = "x", d = { 1, 2 } } }, { a = 1, b = { c = "x", d = { 1, 2 } } }), "Hooks.same: equal nested data")
	ok(not Hooks.same({ a = 1, b = { 1, 2 } }, { a = 1, b = { 1, 3 } }), "Hooks.same: a nested change differs")
	ok(not Hooks.same({ a = 1 }, { a = 1, b = 2 }), "Hooks.same: an extra key differs")
	ok(not Hooks.same({ 1 }, 1) and Hooks.same(nil, nil) and Hooks.same("x", "x"), "Hooks.same: non-tables by value")
	local shared = { 1 }
	ok(Hooks.shallowEqual({ a = shared, b = 2 }, { a = shared, b = 2 }), "Hooks.shallowEqual: same refs")
	ok(not Hooks.shallowEqual({ a = { 1 } }, { a = { 1 } }), "Hooks.shallowEqual: a fresh table differs")
	ok(not Hooks.shallowEqual({ a = 1 }, { a = 1, b = false }), "Hooks.shallowEqual: an extra key differs")

	local function Plain(props)
		return e("Frame", props)
	end
	local m = Hooks.memo(Plain)
	ok(type(m) == "table" and m.__memo and m.type == Plain, "Hooks.memo wraps with React.memo")
	local noMemo = loadHooks({ useState = function() end })
	ok(noMemo.memo(Plain) == Plain, "Hooks.memo is the plain component when React has no memo")

	-- the components a HUD draws many of are memoized (re-rendered only when a prop changes)
	for _, name in {
		"Primitives/Surface",
		"Primitives/StrokedText",
		"Primitives/Pressable",
		"Primitives/Icon",
		"Components/Badge",
		"Components/HudButton",
		"Components/IconButton",
		"Components/CurrencyCounter",
	} do
		local mod = kit(name)
		ok(type(mod) == "table" and mod.__memo == true, `{name} is memoized (Core/Hooks.memo)`)
	end

	--------------------------------------------------------------------------
	-- useAttributes: only the named attributes re-render
	--------------------------------------------------------------------------
	do
		local h = liveReact()
		local LiveHooks = loadHooks(h.React)
		local inst = fakeInstance({ Coins = 5, Hp = 100 })
		local seen
		h.mount(function()
			seen = LiveHooks.useAttributes(inst, { "Coins", "Badge" })
			return nil
		end, {})
		ok(seen.Coins == 5 and seen.Badge == nil and seen.Hp == nil, "useAttributes: the first render reads the named attributes only")
		ok(inst.connections == 1, "useAttributes: one AttributeChanged connection", tostring(inst.connections))
		local base = h.renders
		for i = 1, 25 do
			inst:SetAttribute("Hp", 100 - i) -- HP regen: an attribute nobody here asked for
			h.flush()
		end
		ok(h.renders == base, "useAttributes: 25 changes of another attribute never re-render", `{h.renders - base} renders`)
		inst:SetAttribute("Coins", 6)
		h.flush()
		ok(h.renders == base + 1 and seen.Coins == 6, "useAttributes: a named attribute re-renders once with the new value", `{h.renders - base} renders, Coins {seen.Coins}`)
		inst:SetAttribute("Badge", "NEW")
		h.flush()
		ok(h.renders == base + 2 and seen.Badge == "NEW" and seen.Coins == 6, "useAttributes: a second named attribute too, the first kept")
		h.unmount()
		ok(inst.connections == 0, "useAttributes: unmount disconnects", tostring(inst.connections))
		inst:SetAttribute("Coins", 7)
		h.flush()
		ok(h.renders == base + 2, "useAttributes: no render after unmount")
	end

	--------------------------------------------------------------------------
	-- Badge countdownTo: a self-ticking pill (only it re-renders each second)
	--------------------------------------------------------------------------
	local Badge = kit("Components/Badge")
	local NOW = 1700000000 -- (the stub's workspace:GetServerTimeNow())
	case("Badge countdownTo pill", function()
		return e(Badge, { kind = "pill", countdownTo = NOW + 107, variant = "dark", notify = false })
	end, function(t)
		return Stub.hasText(t, "1:47"), "have: " .. table.concat(Stub.texts(t), " | ")
	end)
	case("Badge countdownTo custom now + format", function()
		return e(Badge, {
			kind = "pill",
			countdownTo = 165,
			now = function()
				return 100
			end,
			format = function(s)
				return s .. "s left"
			end,
		})
	end, function(t)
		return Stub.hasText(t, "65s left"), "have: " .. table.concat(Stub.texts(t), " | ")
	end)
	case("Badge countdownTo in the past draws nothing", function()
		return e("Frame", {}, { B = e(Badge, { kind = "pill", countdownTo = NOW - 5, variant = "dark" }) })
	end, function(t)
		return #Stub.texts(t) == 0, "have: " .. table.concat(Stub.texts(t), " | ")
	end)
	case("Badge countdownTo is ignored on a tag", function()
		return e(Badge, { kind = "tag", text = "OP!", countdownTo = NOW + 60 })
	end, function(t)
		return Stub.hasText(t, "OP!") and not Stub.hasText(t, "1:00"), "have: " .. table.concat(Stub.texts(t), " | ")
	end)
end
