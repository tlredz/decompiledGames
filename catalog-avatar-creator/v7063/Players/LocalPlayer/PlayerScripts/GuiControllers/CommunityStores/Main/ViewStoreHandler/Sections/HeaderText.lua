local scriptTemplates = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("ScriptTemplates")
local v = { Type = script.Name, LayoutOrder = 0, HeaderText = "Customizable Header Text" }
local HeaderText = {}

function HeaderText.New(_, p)
	setmetatable(p, { __index = v })
	local clone = scriptTemplates.SectionAssets.HeaderText:Clone()
	local configuration = Instance.new("Configuration", clone)
	configuration.Name = "Configs"
	configuration:SetAttribute("HeaderText", p.HeaderText)
	clone.LayoutOrder = p.LayoutOrder

	local function Reload()
		clone.Header.HeaderText.Text = configuration:GetAttribute("HeaderText")
	end

	clone:GetAttributeChangedSignal("Reload"):Connect(Reload)
	clone:SetAttribute("Reload", 1)
	return clone
end

function HeaderText.Serialize(_, p)
	local attributes = p.Configs:GetAttributes()
	attributes.Type = script.Name
	attributes.LayoutOrder = p.LayoutOrder
	return attributes
end

return HeaderText