local LocalPlayer = game.Players.LocalPlayer
local bottomCentre = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("BottomCentre")
local Backpack = LocalPlayer:WaitForChild("Backpack")
local position = bottomCentre.Position
local udim = UDim2.new(0.5, 0, 1, -60)

local function HasTool() -- 2 equivalent calls inferred from this helper
	if Backpack:FindFirstChildOfClass("Tool") == nil then
		if LocalPlayer.Character == nil then
			return false
		else
			return LocalPlayer.Character:FindFirstChildOfClass("Tool") ~= nil
		end
	else
		return true
	end
end

local v = position

local function UpdatePosition() -- 1 equivalent call inferred from this helper
	task.wait()
	local position2 = HasTool() and udim or v -- inferred equivalent call
	bottomCentre.Position = position2
	bottomCentre:SetAttribute("BasePosition", position2)
end

Backpack.ChildAdded:Connect(UpdatePosition)
Backpack.ChildRemoved:Connect(UpdatePosition)
local _ = position
LocalPlayer.CharacterAdded:Connect(function(character)
	UpdatePosition() -- inferred equivalent call
	character.ChildAdded:Connect(UpdatePosition)
	character.ChildRemoved:Connect(UpdatePosition)
end)

if LocalPlayer.Character then
	LocalPlayer.Character.ChildAdded:Connect(UpdatePosition)
	LocalPlayer.Character.ChildRemoved:Connect(UpdatePosition)
end

task.wait()

if HasTool() then -- inferred equivalent call
	position = udim or position
end

bottomCentre.Position = position
bottomCentre:SetAttribute("BasePosition", position)