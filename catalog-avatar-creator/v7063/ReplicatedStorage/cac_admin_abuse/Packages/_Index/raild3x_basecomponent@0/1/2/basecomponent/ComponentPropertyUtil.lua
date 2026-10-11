local parent = script.Parent.Parent
local Symbol = require(parent.Symbol)
local RailUtil = require(parent.RailUtil)
local Fusion = require(parent.Fusion)
local symbol = Symbol("PropertyConnections")
local symbol2 = Symbol("PropertyValues")
local symbol3 = Symbol("PropertyFusionScope")

local function ObserveProperty(p, propertyName: string, fn)
	local connection = p.Instance:GetPropertyChangedSignal(propertyName):Connect(function()
		fn(p.Instance[propertyName])
	end)
	table.insert(p[symbol], connection)
	task.spawn(fn, p.Instance[propertyName])
	return function()
		if not connection.Connected then
			return
		end

		RailUtil.Table.SwapRemoveFirstValue(p[symbol], connection)
		connection:Disconnect()
	end
end

local ComponentPropertyUtil = {}
ComponentPropertyUtil.ClassName = "ComponentPropertyUtil"
ComponentPropertyUtil.Methods = {
	OutProperty = function(p, p2: string)
		if p[symbol2][p2] then
			return p[symbol2][p2]
		end

		local value = Fusion.Value(p[symbol3], p.Instance[p2])
		ObserveProperty(p, p2, function(p3)
			value:set(p3)
		end)
		table.insert(p[symbol], Fusion.Observer(p[symbol3], value):onChange(function()
			p.Instance[p2] = Fusion.peek(value)
		end))
		p[symbol2][p2] = value
		return p[symbol2][p2]
	end,
	ObserveProperty = ObserveProperty,
	PropertyChanged = function(p, propertyName: string, callback, flag: boolean?)
		local propertyChangedSignal = p.Instance:GetPropertyChangedSignal(propertyName)

		if not callback then
			return propertyChangedSignal
		end

		local connection

		if flag then
			connection = propertyChangedSignal:Once(callback)
		else
			connection = propertyChangedSignal:Connect(callback)
		end

		table.insert(p[symbol], connection)
		return connection
	end
}

function ComponentPropertyUtil.Constructing(p)
	p[symbol] = {}
	p[symbol2] = {}
	p[symbol3] = Fusion.scoped()
end

function ComponentPropertyUtil.Stopped(p)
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

return ComponentPropertyUtil