local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Assets = ReplicatedStorage.Assets
local Packages = ReplicatedStorage.Packages
local Controllers = ReplicatedStorage.Client.Controllers
local Content = ReplicatedStorage.Content
local InterfaceController = require(Controllers.InterfaceController)
local Fusion = require(Packages.Fusion)
local Keycodes = require(Content.Keycodes)
local Tool = require(Content.Tool)
local Button = require(ReplicatedStorage.Client.UI.Common.Button)
local Registry = require(Content.Tool.Registry)
local ToolTemplates = Assets.UI.Templates.Toolbar.ToolTemplates
local Computed = Fusion.Computed
local Hydrate = Fusion.Hydrate
local OnEvent = Fusion.OnEvent

local function ToolComponent(data)
	local theme = data.metadata.Theme or "Default"
	local child = ToolTemplates:FindFirstChild(theme)
	local clone = child and child:Clone() or ToolTemplates.Default:Clone()
	local v = Registry:Get(data.tool.Name)
	local computed = Computed(function()
		local v2 = InterfaceController.PreferredInput:get()
		return data.keybindMap[v2]
	end)
	Hydrate(clone.ToolName)({ Text = data.tool.Name })
	Hydrate(clone.Interact)({
		Image = `rbxassetid://{data.icon}`,
		[OnEvent("Activated")] = function()
			data.onInteract()
		end
	})
	Button(Hydrate(clone.RemoveTool)({
		Visible = data.tool.Equipped == nil or data.tool.Equipped
	}), { resizeOnInteraction = true, onActivated = data.onRemove })
	Hydrate(clone.Keybind)({
		Visible = Computed(function()
			return computed:get() ~= nil
		end),
		Text = Computed(function()
			local v2 = computed:get()
			return v2 and Keycodes.getKeyName(v2) or ""
		end)
	})

	if v.Type == Tool.Type.Equipment then
		local _equipped = data.tool.Equipped
	end

	return clone
end

return ToolComponent