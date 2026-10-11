local TEMPLATE = {}
local communityStores = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores")
local parentModule = require(script.Parent.Parent.Parent)
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
game:GetService("AvatarEditorService")
local v = communityStores:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Prompts"):WaitForChild("")
local list = v:WaitForChild("Options"):WaitForChild("List")
local v2 = { Type = script.Name, LayoutOrder = 0 }

function TEMPLATE.New(_, p)
	setmetatable(p, { __index = v2 });
	(nil).LayoutOrder = p.LayoutOrder
	local configuration = Instance.new("Configuration", nil)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", p.HeaderText)

	local function Reload()
		(nil).Header.HeaderText.Text = configuration:GetAttribute("HeaderText")
	end

	(nil):GetAttributeChangedSignal("Reload"):Connect(Reload);
	(nil):SetAttribute("Reload", 1)
	return nil
end

function TEMPLATE.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	return attributes
end

local connections = {}

local function StopConfiguring() -- 5 equivalent calls inferred from this helper
	for _, connection in pairs(connections) do
		connection:Disconnect()
	end

	v.Visible = false
	table.clear(connections)
end

function TEMPLATE.Configure(_, instance)
	StopConfiguring() -- inferred equivalent call
	parentModule:DisplayPrompt(v)
	table.insert(connections, list.ApplyChangesOrDeleteSection.Apply.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
		instance.Configs:SetAttribute("", "")
		instance:SetAttribute("Reload", (instance:GetAttribute("Reload") or 0) + 1)
	end))
	table.insert(connections, list.ApplyChangesOrDeleteSection.Delete.Activated:Connect(function()
		ModalPrompt.Prompt({
			Title = "Delete section?",
			Text = `Are you sure you would like to delete this section ("{instance.Header.Title.Text}")?`,
			Buttons = {
				{ Text = "Cancel" },
				{
					Text = "Delete",
					OnClick = function()
						StopConfiguring() -- inferred equivalent call
						instance:Destroy()
					end
				}
			}
		})
	end))
	table.insert(connections, v.Options.Exit.Activated:Once(function()
		StopConfiguring() -- inferred equivalent call
	end))
	table.insert(connections, v:GetPropertyChangedSignal("Visible"):Connect(function()
		StopConfiguring() -- inferred equivalent call
	end))
end

function TEMPLATE.OnEditModeToggled(_, _: boolean) end

return TEMPLATE