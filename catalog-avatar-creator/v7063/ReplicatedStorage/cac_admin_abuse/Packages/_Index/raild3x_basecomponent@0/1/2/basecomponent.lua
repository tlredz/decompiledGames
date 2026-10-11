local parent = script.Parent
local Signal = require(parent.Signal)
local Symbol = require(parent.Symbol)
local ComponentJanitorUtil = require(script.ComponentJanitorUtil)
local ComponentAttributeUtil = require(script.ComponentAttributeUtil)
local ComponentPropertyUtil = require(script.ComponentPropertyUtil)
local ComponentFusionUtil = require(script.ComponentFusionUtil)
local symbol = Symbol("IsDestroyed")
local symbol2 = Symbol("Signals")

local function IsDestroyed(p)
	return p[symbol] == true
end

local Basecomponent = {}
Basecomponent.ClassName = "BaseComponent"
Basecomponent.Methods = {
	RegisterSignal = function(self, p: string)
		local v = self[symbol2]

		if v[p] then
			warn("Signal " .. p .. " already exists")
		else
			v[p] = Signal.new()
		end

		return v[p]
	end,
	GetSignal = function(self, p: string)
		local v = self[symbol2]

		if v[p] then
			return v[p]
		end

		error("Signal " .. p .. " does not exist")
	end,
	FireSignal = function(self, p: string, ...)
		self:GetSignal(p):Fire(...)
	end,
	ConnectSignal = function(self, p: string, callback)
		return self:GetSignal(p):Connect(callback)
	end
}
Basecomponent.Extensions = {
	ComponentJanitorUtil,
	ComponentAttributeUtil,
	ComponentPropertyUtil,
	ComponentFusionUtil
}

function Basecomponent.Constructing(object)
	object[symbol2] = {}
	object:RegisterSignal("Destroyed")

	if not object.IsDestroyed then
		object.IsDestroyed = IsDestroyed
	end
end

function Basecomponent.Stopped(p)
	p[symbol] = true
	p[symbol2].Destroyed:Fire()

	for _, v in pairs(p[symbol2]) do
		v:Destroy()
	end

	setmetatable(p, nil)
end

return Basecomponent