local parent = script.Parent.Parent
local Fusion = require(parent.Fusion)
local RailUtil = require(parent.RailUtil)
local Symbol = require(parent.Symbol)
local symbol = Symbol("AttributeConnections")
local symbol2 = Symbol("AttributeValues")
local symbol3 = Symbol("AttributeFusionScope")

local function GetAttribute(p, attributeName: string) -- 6 equivalent calls inferred from this helper
	local attribute = p.Instance:GetAttribute(attributeName)

	if attribute == nil then
		return nil
	end

	return attribute
end

local function SetAttribute(p, attributeName: string, p2) -- 4 equivalent calls inferred from this helper
	p.Instance:SetAttribute(attributeName, p2)
end

local function UpdateAttribute(p, attributeName: string, callback)
	local v = callback(GetAttribute(p, attributeName)) -- inferred equivalent call
	SetAttribute(p, attributeName, v) -- inferred equivalent call
	return v
end

local function ObserveAttribute(p, attributeName: string, fn)
	local connection = p.Instance:GetAttributeChangedSignal(attributeName):Connect(function()
		fn(GetAttribute(p, attributeName)) -- inferred equivalent call
	end)
	table.insert(p[symbol], connection)
	fn(GetAttribute(p, attributeName)) -- inferred equivalent call
	return function()
		if not connection.Connected then
			return
		end

		RailUtil.Table.SwapRemoveFirstValue(p[symbol], connection)
		connection:Disconnect()
	end
end

local ComponentAttributeUtil = {}
ComponentAttributeUtil.ClassName = "ComponentAttributeUtil"
ComponentAttributeUtil.Methods = {
	SetAttribute = SetAttribute,
	GetAttribute = GetAttribute,
	OutAttribute = function(p, attributeName: string)
		if p[symbol2][attributeName] then
			return p[symbol2][attributeName]
		end

		local v = Fusion.Value(p[symbol3], GetAttribute(p, attributeName)) -- inferred equivalent call
		ObserveAttribute(p, attributeName, function(p2)
			v:set(p2)
		end)
		table.insert(p[symbol], Fusion.Observer(p[symbol3], v):onChange(function()
			SetAttribute(p, attributeName, Fusion.peek(v)) -- inferred equivalent call
		end))
		p[symbol2][attributeName] = v
		return p[symbol2][attributeName]
	end,
	IncrementAttribute = function(p, attributeName: string, value: number?)
		local v = GetAttribute(p, attributeName) or 0 -- inferred equivalent call
		assert(typeof(v) == "number", "Attempted to increment a non-number attribute")
		local v2 = v + (value or 1)
		SetAttribute(p, attributeName, v2) -- inferred equivalent call
		return v2
	end,
	UpdateAttribute = UpdateAttribute,
	MutateAttribute = UpdateAttribute,
	ObserveAttribute = ObserveAttribute,
	DefaultAttribute = function(p, attributeName: string, p2, list)
		local attribute = GetAttribute(p, attributeName) -- inferred equivalent call

		if attribute == nil then
			SetAttribute(p, attributeName, p2) -- inferred equivalent call
			return p2
		end

		if list then
			local typeName = typeof(attribute)
			assert(
				table.find(list, typeName),
				`{p.Instance:GetFullName()} Attribute {attributeName} is not of a valid type. Expected [{table.concat(list, ", ")}], got {typeName}`
			)
		end

		return attribute
	end,
	AttributeChanged = function(p, p2: string, callback)
		local attributeChangedSignal = p.Instance:GetAttributeChangedSignal(p2)

		if not callback then
			return attributeChangedSignal
		end

		local connection = attributeChangedSignal:Connect(callback)
		table.insert(p[symbol], connection)
		return connection
	end
}

function ComponentAttributeUtil.Constructing(p)
	p[symbol] = {}
	p[symbol2] = {}
	p[symbol3] = Fusion.scoped()
end

function ComponentAttributeUtil.Stopped(p)
	for _, connection in p[symbol] do
		if typeof(connection) == "function" then
			connection()
		elseif connection.Connected then
			connection:Disconnect()
		end
	end

	Fusion.doCleanup(p[symbol3])
	p[symbol2] = nil
	p[symbol] = nil
	p[symbol3] = nil
end

return ComponentAttributeUtil