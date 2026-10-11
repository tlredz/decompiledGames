local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local t = require(Packages.t)
local Tool = {
	Type = { Equipment = "Equipment" }
}
local strictInterface = t.strictInterface({
	Type = t.valueOf(Tool.Type),
	Name = t.string,
	Icon = t.number,
	Metadata = t.map(t.string, t.any)
})

function Tool.new(p)
	local v, v2 = strictInterface(p)

	if not v then
		error(`{p} was not created properly: {v2}`)
	end

	return p
end

function Tool.interact(p, p2)
	if p.Type ~= Tool.Type.Equipment then
		return p2
	end

	local clone = table.clone(p2)
	clone.Equipped = not clone.Equipped
	return clone
end

function Tool.serialize(p)
	local instanceProps = {
		Name = p.Name,
		UUID = HttpService:GenerateGUID(false)
	}

	if p.Metadata.InstanceProps then
		for k, instanceProp in pairs(p.Metadata.InstanceProps) do
			instanceProps[k] = instanceProp
		end
	end

	return instanceProps
end

return Tool