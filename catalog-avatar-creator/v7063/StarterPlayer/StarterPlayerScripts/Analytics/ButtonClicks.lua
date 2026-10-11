local LocalPlayer = game.Players.LocalPlayer
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local buttons = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")
local object = setmetatable({}, { __mode = "k" })

local function GetLocation(button)
	local parent = button.Parent
	local v = {}

	while parent and parent ~= buttons do
		if parent.Parent == buttons or parent:IsA("GuiButton") then
			table.insert(v, 1, parent.Name)
		end

		parent = parent.Parent
	end

	return #v > 0 and table.concat(v, "/") or buttons.Name
end

local function RegisterButton(button) -- 1 equivalent call inferred from this helper
	if button:IsA("GuiButton") and not object[button] then
		object[button] = true
		button.Activated:Connect(function()
			Analytics.NoteInteraction("HUD", button.Name)
			Analytics.Log("ClickButton", { Name = button.Name, Location = GetLocation(button) })
		end)
	end
end

buttons.DescendantAdded:Connect(RegisterButton)

for _, descendant in pairs(buttons:GetDescendants()) do
	RegisterButton(descendant) -- inferred equivalent call
end