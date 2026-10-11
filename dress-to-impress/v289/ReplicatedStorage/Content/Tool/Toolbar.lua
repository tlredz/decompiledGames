local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Registry = require(script.Parent.Registry)
local parentModule = require(script.Parent)
local Toolbar = {}
Toolbar.__index = Toolbar

function Toolbar.new()
	local self = setmetatable({}, Toolbar)
	self.Tools = {}
	self._janitor = Janitor.new()
	return self
end

function Toolbar.AddTool(p, p2)
	table.insert(p.Tools, p2)
end

function Toolbar.RemoveTool(p, p2: string)
	for i, tool in ipairs(p.Tools) do
		if tool.UUID ~= p2 then
			continue
		end

		table.remove(p.Tools, i)
		return true, tool
	end

	return false
end

function Toolbar:GetTool(p: string)
	for k, tool in self.Tools do
		if tool.UUID == p then
			return tool, k
		end
	end

	return nil, nil
end

function Toolbar.GetToolByName(p, p2: string)
	for _, tool in p.Tools do
		if tool.Name == p2 then
			return tool
		end
	end

	return nil
end

function Toolbar:InteractTool(p: string)
	local tool, v = self:GetTool(p)

	if not (tool and v) then
		return false
	end

	local v2 = Registry:Get(tool.Name)

	if not v2 then
		return false
	end

	local clone = table.clone(self.Tools)
	clone[v] = parentModule.interact(v2, tool)
	self.Tools = clone

	if v2.Type ~= parentModule.Type.Equipment or not tool.Equipped then
		return true
	end

	local tools = {}

	for _, tool2 in self.Tools do
		if not (tool2.Type == parentModule.Type.Equipment and tool2.UUID ~= p) then
			continue
		end

		tool2.Equipped = false
		table.insert(tools, tool2)
	end

	return true, { tools }
end

function Toolbar:Destroy()
	self._janitor:Destroy()
	table.clear(self.Tools)
end

return Toolbar