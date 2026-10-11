local parent = script.Parent.Parent
local Promise = require(parent.Parent.Promise)
local Fusion_v0_2_0 = require(parent.Parent.Fusion_v0_2_0)
local _ = Fusion_v0_2_0.Value
local Observer = Fusion_v0_2_0.Observer
local Computed = Fusion_v0_2_0.Computed

local function isState(p) -- 3 equivalent calls inferred from this helper
	return typeof(p) == "table" and p.type == "State"
end

local function use(object) -- 6 equivalent calls inferred from this helper
	if isState(object) then -- inferred equivalent call
		return (object:get())
	end

	return object
end

return table.freeze({
	use = use,
	isState = isState,
	isValue = function(p)
		return isState(p) and p.set -- inferred equivalent call
	end,
	promiseStateChange = function(object, callback)
		assert(
			callback == nil or typeof(callback) == "function",
			"FusionUtil.promiseStateChange: Expected callback to be a function or nil"
		)
		local v = nil
		return Promise.new(function(p, _, _)
			v = Fusion_v0_2_0.Observer(object):onChange(function()
				local v2, v3, v4

				if callback == nil then
					v2 = p
					v3 = object

					if typeof(v3) == "table" then
						v4 = v3.type == "State"
					else
						v4 = false
					end

					if v4 then
						v3 = v3:get()
					end

					v2(v3)
				elseif callback(use(object)) then -- inferred equivalent call
					v2 = p
					v3 = object

					if typeof(v3) == "table" then
						v4 = v3.type == "State"
					else
						v4 = false
					end

					if v4 then
						v3 = v3:get()
					end

					v2(v3)
				end
			end)
		end):finallyCall(v)
	end,
	formatAssetId = function(p, p2)
		local function Tranform(use2) -- 1 equivalent call inferred from this helper
			local v = (use2 or use)(p) or p2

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

		return Tranform(use) -- inferred equivalent call
	end,
	ratio = function(object, object2, callback)
		return Computed(function()
			local v = use(object) / use(object2) -- inferred equivalent call
			callback = use(callback) -- inferred equivalent call

			if not callback then
				return v
			end

			if typeof(callback) == "function" then
				return callback(v)
			end

			return callback * v
		end)
	end,
	eq = function(object, object2)
		return Computed(function()
			return use(object) == use(object2) -- inferred equivalent call
		end)
	end
})