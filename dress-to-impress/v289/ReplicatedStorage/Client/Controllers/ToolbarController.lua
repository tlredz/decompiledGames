local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local Packages = ReplicatedStorage.Packages
local Content = ReplicatedStorage.Content
local Utilities = ReplicatedStorage.Utilities
local Player = require(Utilities.Player)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local Tool = require(Content.Tool)
local Registry = require(Content.Tool.Registry)
local Fusion = require(Packages.Fusion)
local Signal = require(Packages.Signal)
local Tool2 = require(ReplicatedStorage.Client.UI.Toolbar.Tool)
require(ReplicatedStorage.Content.Types)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local Configuration = require(script.Configuration)
local Toolbar = require(Content.Tool.Toolbar)
local toolbar = Player.GetPlayerGui():WaitForChild("HUD"):WaitForChild("Toolbar")
local remoteEvent = GetRemoteEvent("ToolAdded")
local remoteEvent2 = GetRemoteEvent("ToolRemoved")
local remoteFunction = GetRemoteFunction("InteractTool")
local remoteEvent3 = GetRemoteEvent("ForceInteractTool")
local remoteEvent4 = GetRemoteEvent("RemoveTool")
local Hydrate = Fusion.Hydrate
local ForPairs = Fusion.ForPairs
local Children = Fusion.Children
local Computed = Fusion.Computed
local ToolbarController = {
	Name = "ToolbarController",
	MaximumDisplayedTools = 10,
	Toolbar = Fusion.Value(Toolbar.new()),
	ToolEquipped = Signal.new(),
	ToolUnequipped = Signal.new(),
	ToolRemoved = Signal.new(),
	Init = function(object)
		object:_BindToToolbar()

		for k, interactionKeybind in Configuration.InteractionKeybinds do
			local v = {}

			for _, v2 in interactionKeybind do
				table.insert(v, v2)
			end

			local v2 = k
			ContextActionService:BindAction(`InteractTool{k}`, function(_: string, p, _)
				local v3 = p == Enum.UserInputState.Begin and object.Toolbar:get().Tools[v2]

				if v3 then
					object:InteractTool(v3)
				end
			end, false, table.unpack(v))
		end

		remoteEvent3.OnClientEvent:Connect(function(p, p2)
			local v = Registry:Get(p.Name)

			if not v then
				return
			end

			local v2 = object.Toolbar:get()
			local _, v3 = v2:GetTool(p.UUID)

			if v3 then
				v2:InteractTool(p.UUID)
				local tool = v2.Tools[v3]

				if v.Type == Tool.Type.Equipment then
					if tool.Equipped then
						object.ToolEquipped:Fire(tool, p2)
					else
						object.ToolUnequipped:Fire(tool)
					end
				end

				object.Toolbar:set(table.clone(v2), true)
			end
		end)
	end,
	Start = function(object)
		object:BootToolbarInterface()
	end
}

function ToolbarController:_BindToToolbar()
	remoteEvent.OnClientEvent:Connect(function(p)
		local v = self.Toolbar:get()
		v:AddTool(p)
		self.Toolbar:set(v, true)
	end)
	remoteEvent2.OnClientEvent:Connect(function(p: string)
		local v = self.Toolbar:get()
		local v2, v3 = v:RemoveTool(p)

		if v2 and v3 then
			ToolbarController.ToolRemoved:Fire(v3)
			self.Toolbar:set(v, true)
		end
	end)
end

function ToolbarController:BootToolbarInterface()
	local toolbar2 = self.Toolbar
	local computed = Computed(function()
		return toolbar2:get().Tools
	end)
	Hydrate(toolbar)({
		[Children] = ForPairs(computed, function(slot: number, tool)
			local v = Registry:Get(tool.Name)
			return slot, Tool2({
				tool = tool,
				icon = v.Icon,
				slot = slot,
				onInteract = function()
					self:InteractTool(tool)
				end,
				onRemove = function()
					if v.Metadata.CannotRemove then
						self:InteractTool(tool)
					else
						self:RemoveTool(tool)
					end
				end,
				keybindMap = Configuration.InteractionKeybinds[slot],
				metadata = v.Metadata.ComponentProps or {}
			})
		end, Fusion.cleanup)
	})
end

function ToolbarController.GetToolsWithName(p, p2: string)
	local tools = {}

	for _, tool in p.Toolbar:get().Tools do
		if tool.Name == p2 then
			table.insert(tools, tool)
		end
	end

	return tools
end

function ToolbarController.HasEquippedToolWithName(p, p2: string)
	local v = Registry:Get(p2)

	if not v or v.Type ~= Tool.Type.Equipment then
		return false
	end

	for _, tool in p.Toolbar:get().Tools do
		if tool.Name == p2 and tool.Equipped then
			return true
		end
	end

	return false
end

function ToolbarController:InteractTool(p)
	local v = Registry:Get(p.Name)

	if not v then
		return
	end

	local v2 = self.Toolbar:get()
	local _, v3 = v2:GetTool(p.UUID)
	task.spawn(function()
		local v4 = remoteFunction:InvokeServer(p.UUID)

		if v4.Success and v3 then
			v2:InteractTool(p.UUID)
			local tool = v2.Tools[v3]

			if v.Type == Tool.Type.Equipment then
				if tool.Equipped then
					self.ToolEquipped:Fire(tool, v4.Response)
				else
					self.ToolUnequipped:Fire(tool)
				end
			end

			self.Toolbar:set(v2, true)
		end
	end)
end

function ToolbarController.BindByName(p, p2: string)
	return Fusion.Computed(function()
		for _, tool in p.Toolbar:get().Tools do
			if tool.Name == p2 then
				return tool
			end
		end

		return nil
	end)
end

function ToolbarController:RemoveTool(p)
	remoteEvent4:FireServer(p.UUID)
end

return ToolbarController