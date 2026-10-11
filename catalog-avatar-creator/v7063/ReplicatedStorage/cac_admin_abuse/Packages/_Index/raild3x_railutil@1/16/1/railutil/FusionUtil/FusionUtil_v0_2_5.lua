local parent = script.Parent.Parent
local MathUtil = require(parent.MathUtil)
local Janitor = require(parent.Parent.Janitor)
local Promise = require(parent.Parent.Promise)
local Fusion_v0_2_5 = require(parent.Parent.Fusion_v0_2_5)
local peek = Fusion_v0_2_5.peek
local value = Fusion_v0_2_5.Value
local Observer = Fusion_v0_2_5.Observer
local Computed = Fusion_v0_2_5.Computed

local function isState(p) -- 5 equivalent calls inferred from this helper
	return typeof(p) == "table" and p.type == "State"
end

local function isValue(state) -- 2 equivalent calls inferred from this helper
	return isState(state) and state.set -- inferred equivalent call
end

local v = {
	isState = isState,
	isValue = isValue,
	promiseStateChange = function(state, callback)
		assert(
			callback == nil or typeof(callback) == "function",
			"FusionUtil.promiseStateChange: Expected callback to be a function or nil"
		)
		local v = nil
		return Promise.new(function(callback2, _, _)
			v = Fusion_v0_2_5.Observer(state):onChange(function()
				if callback == nil or callback(peek(state)) then
					callback2(peek(state))
				end
			end)
		end):finallyCall(v)
	end,
	defaultProps = function(items, p)
		local clone = table.clone(p)

		for k, item in items do
			if typeof(k) == "number" then
				table.insert(clone, item)
			else
				if item == nil then
					item = clone[k]
				end

				clone[k] = item
			end
		end

		return clone
	end,
	ensureIsState = function(state, p, value2)
		if state == nil then
			return value(p)
		end

		if value2 then
			local typeName = typeof(peek(state))
			local v = typeof(value2) == "string" and { value2 } or value2

			if not table.find(v, typeName) then
				warn(
					"FusionUtil.ensureIsState: Expected data to be of type",
					v,
					", got " .. typeName .. ". Defaulting to",
					p
				)
				return value(state)
			end
		end

		if isState(state) then -- inferred equivalent call
			return state
		end

		return value(state)
	end,
	ensureIsValue = function(state, p, value2)
		if value2 then
			local typeName = typeof(peek(state))
			local v = typeof(value2) == "string" and { value2 } or value2

			if not table.find(v, typeName) then
				warn(
					"FusionUtil.ensureIsValue: Expected data to be of type",
					v,
					", got " .. typeName .. ". Defaulting to",
					p
				)

				if isValue(state) then -- inferred equivalent call
					state:set(p)
				else
					state = p
				end
			end
		end

		if isValue(state) then -- inferred equivalent call
			return state
		end

		if not isState(state) then -- inferred equivalent call
			return value(state or p)
		end

		warn("FusionUtil.ensureIsValue: Expected data to be a Value, got a State.")
		return state
	end,
	syncValues = function(state, object)
		object:set(peek(state))
		return Observer(state):onChange(function()
			object:set(peek(state))
		end)
	end,
	ensureAssetId = function(p, p2)
		local function Tranform(peek2) -- 1 equivalent call inferred from this helper
			local v = peek2(p) or p2

			if v and typeof(v) ~= "string" then
				assert(typeof(v) == "number", "AssetId must be a string or number")
				return "rbxassetid://" .. v
			end

			if v and typeof(v) == "string" and tonumber(v) then
				v = "rbxassetid://" .. v
			end

			return v or ""
		end

		if isState(p) then -- inferred equivalent call
			return (Computed(Tranform))
		end

		return Tranform(peek) -- inferred equivalent call
	end,
	ratio = function(p, p2, callback)
		return Computed(function(callback2)
			local v = callback2(p) / callback2(p2)

			if not callback then
				return v
			end

			if typeof(callback) == "function" then
				return callback(v, callback2)
			end

			return callback2(callback) * v
		end)
	end
}

function v.ratioUDim2(p, p2, p3)
	return (v.ratio(p, p2, function(p4, callback)
		p3 = callback(p3)
		return UDim2.new(p3.X.Scale * p4, p3.X.Offset * p4, p3.Y.Scale * p4, p3.Y.Offset * p4)
	end))
end

function v.screenRatio(p, p2)
	local v2 = p2 or v.ratio
	local CameraUtil = require(Util.CameraUtil)
	return v2(CameraUtil.ViewportSizeY, 1080, p)
end

function v.lerpNumber(p, p2, p3, callback)
	if callback then
		return MathUtil.lerp(callback(p), callback(p2), callback(p3))
	end

	return Computed(function(callback2)
		return MathUtil.lerp(callback2(p), callback2(p2), callback2(p3))
	end)
end

function v.ifThenElse(p, p2, p3)
	return Computed(function(callback)
		if callback(p) then
			return (callback(p2))
		end

		return (callback(p3))
	end)
end

function v.eq(p, p2)
	return Computed(function(callback)
		return callback(p) == callback(p2)
	end)
end

function v.ifExists(p, callback, ...)
	if p then
		return (callback(...))
	end

	return nil
end

function v.ifIsState(p, callback, ...)
	if isState(p) then -- inferred equivalent call
		return (callback(...))
	end

	return nil
end

function v.observeState(state, callback)
	local function onStateChange() -- 1 equivalent call inferred from this helper
		callback(peek(state))
	end

	onStateChange() -- inferred equivalent call
	return Observer(state):onChange(onStateChange)
end

function v.watchAttribute(instance, attributeName: string, p)
	assert(typeof(instance) == "Instance", "parent must be an instance")
	assert(typeof(attributeName) == "string", "attribute must be a string")
	local maid = Janitor.new()
	local v2 = value()

	local function updateState()
		local attribute = instance:GetAttribute(attributeName)

		if attribute == nil and p ~= nil then
			attribute = p
		end

		v2:set(attribute)
	end

	local attribute = instance:GetAttribute(attributeName)

	if attribute == nil and p ~= nil then
		attribute = p
	end

	v2:set(attribute)
	maid:Add(instance:GetAttributeChangedSignal(attributeName):Connect(updateState))
	maid:LinkToInstance(instance)

	local function cleanup()
		maid:Destroy()
	end

	return v2, cleanup
end

return table.freeze(v)