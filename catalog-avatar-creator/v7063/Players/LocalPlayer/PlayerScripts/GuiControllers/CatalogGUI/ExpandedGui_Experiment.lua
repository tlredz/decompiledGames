local GuiService = game:GetService("GuiService")
local catalogGUI = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI")
local holder = catalogGUI:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local avatarPreview = holder:WaitForChild("AvatarPreview")
local shortcutMenu = holder:WaitForChild("ShortcutMenu")
local equippedItems = holder:WaitForChild("EquippedItems")
local v = {
	[catalogGUI] = { ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets },
	[main] = {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, 0, 0.5, 0),
		Size = UDim2.new(0.685, 0, 1, 0)
	},
	[avatarPreview] = {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(),
		Size = UDim2.new()
	},
	[shortcutMenu] = {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 0, 0.74, 0),
		Size = UDim2.new(0.3, 0, 0.125, 0)
	},
	[equippedItems] = {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(0.3, 0, 0.125, 0)
	}
}

local function RefreshTopbarOffset() -- 1 equivalent call inferred from this helper
	local y = GuiService.TopbarInset.Max.Y
	v[avatarPreview].Position = UDim2.new(0, 0, 0, y)
	v[avatarPreview].Size = UDim2.new(0.3, 0, 0.73, -y)
end

local v2 = {}

for k, v3 in pairs(v) do
	v2[k] = {}

	for k2 in pairs(v3) do
		v2[k][k2] = k[k2]
	end
end

local uiPadding = Instance.new("UIPadding")
uiPadding.PaddingLeft = UDim.new(0, 10)
uiPadding.PaddingRight = UDim.new(0, 10)
uiPadding.PaddingTop = UDim.new(0, 10)
uiPadding.PaddingBottom = UDim.new(0, 10)

local function ApplyLayout(p)
	if p then
		RefreshTopbarOffset() -- inferred equivalent call
	end

	for k, v3 in pairs(p and v or v2) do
		for k2, v4 in pairs(v3) do
			k[k2] = v4
		end
	end

	uiPadding.Parent = p and holder or nil
end

local expandedGuiEnabled = catalogGUI:WaitForChild("ExpandedGuiEnabled")
ApplyLayout(expandedGuiEnabled.Value)
expandedGuiEnabled:GetPropertyChangedSignal("Value"):Connect(function()
	ApplyLayout(expandedGuiEnabled.Value)
end)
GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(function()
	if expandedGuiEnabled.Value then
		ApplyLayout(true)
	end
end)
task.defer(function()
	local v3 = game.ReplicatedStorage.Events.ClientGetSetting:Invoke("AvatarPreviewOnRight")

	if v3 then
		print("Expanded GUI experiment disabled: AvatarPreviewOnRight is enabled.")
		return
	end

	local v4 = game.ReplicatedStorage.Events.GetConfig:InvokeServer("expanded_catalog_gui_enabled")
	local v5 = game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer() == 61648063 or v4
	print("UseExpandedGUI:", v5, "AvatarPreviewOnRight:", v3)
	expandedGuiEnabled.Value = v5
end)