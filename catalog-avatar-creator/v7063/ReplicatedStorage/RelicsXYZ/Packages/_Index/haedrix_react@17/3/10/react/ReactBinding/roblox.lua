local parent = script.Parent.Parent
local ReactGlobals = require(parent.ReactGlobals)
local LuauPolyfill = require(parent.LuauPolyfill)
local Shared = require(parent.Shared)
local ReactSymbols = Shared.ReactSymbols
require(parent.Shared)
local Symbol = LuauPolyfill.Symbol
local createSignalroblox = require(script.Parent["createSignal.roblox"])
local symbol = Symbol("BindingImpl")
local Roblox = {}
local v = {
	__index = {
		getValue = function(p)
			return Roblox.getValue(p)
		end,
		map = function(p, callback)
			return Roblox.map(p, callback)
		end
	},
	__tostring = function(object)
		return string.format("RoactBinding(%s)", (tostring(object:getValue())))
	end
}

function Roblox.update(p, p2)
	return p[symbol].update(p2)
end

function Roblox.subscribe(p, callback)
	return p[symbol].subscribe(callback)
end

function Roblox.getValue(p)
	return p[symbol]:getValue()
end

function Roblox.create(p)
	local signalroblox, v2 = createSignalroblox()
	local v3 = { value = p, subscribe = signalroblox }

	function v3.update(p2)
		v3.value = p2
		v2(p2)
	end

	function v3.getValue()
		return v3.value
	end

	local source

	if ReactGlobals.__DEV__ then
		source = debug.traceback("Binding created at:", 3)
	end

	return
		setmetatable({
			["$$typeof"] = ReactSymbols.REACT_BINDING_TYPE,
			[symbol] = v3,
			_source = source
		}, v),
		v3.update
end

function Roblox:map(callback)
	if ReactGlobals.__DEV__ then
		local v2 = typeof(self) == "table" and self["$$typeof"] == ReactSymbols.REACT_BINDING_TYPE
		assert(v2, "Expected `self` to be a binding")
		assert(typeof(callback) == "function", "Expected arg #1 to be a function")
	end

	local source

	if ReactGlobals.__DEV__ then
		source = debug.traceback("Mapped binding created at:", 3)
	end

	return (setmetatable({
		["$$typeof"] = ReactSymbols.REACT_BINDING_TYPE,
		[symbol] = {
			subscribe = function(callback2)
				return Roblox.subscribe(self, function(p)
					callback2(callback(p))
				end)
			end,
			update = function(_)
				error("Bindings created by Binding:map(fn) cannot be updated directly", 2)
			end,
			getValue = function()
				return callback(self:getValue())
			end
		},
		_source = source
	}, v))
end

function Roblox.join(items)
	if ReactGlobals.__DEV__ then
		assert(typeof(items) == "table", "Expected arg #1 to be of type table")

		for k, item in items do
			if not (typeof(item) ~= "table" or item["$$typeof"] ~= ReactSymbols.REACT_BINDING_TYPE) then
				continue
			end

			local formatted = ("Expected arg #1 to contain only bindings, but key %q had a non-binding value"):format((tostring(k)))
			error(formatted, 2)
		end
	end

	local function getValue()
		local result = {}

		for k, item in pairs(items) do
			result[k] = item:getValue()
		end

		return result
	end

	local source

	if ReactGlobals.__DEV__ then
		source = debug.traceback("Joined binding created at:", 2)
	end

	return (setmetatable({
		["$$typeof"] = ReactSymbols.REACT_BINDING_TYPE,
		[symbol] = {
			subscribe = function(callback)
				local v2 = {}

				for k, item in items do
					v2[k] = Roblox.subscribe(item, function(_)
						callback((getValue()))
					end)
				end

				return function()
					if v2 == nil then
						return
					end

					for _, v3 in v2 do
						v3()
					end

					v2 = nil
				end
			end,
			update = function(_)
				error("Bindings created by joinBindings(...) cannot be updated directly", 2)
			end,
			getValue = function()
				return (getValue())
			end
		},
		_source = source
	}, v))
end

return Roblox