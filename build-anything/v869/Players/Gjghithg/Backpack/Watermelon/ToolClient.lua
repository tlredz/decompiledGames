local parent = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local place = ReplicatedStorage:WaitForChild("Events"):WaitForChild("Place")
local requestGamepass = ReplicatedStorage:WaitForChild("Events"):WaitForChild("RequestGamepass")
local placementHandler = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("placementHandler"))
local v = placementHandler.new()
local Blocks = ReplicatedStorage:WaitForChild("Blocks")
local LocalPlayer = game.Players.LocalPlayer

local function findCorrectFace(child, face)
	for _, child2 in pairs(child:GetChildren()) do
		if child2.Name == "Decal" and tostring(child2.Face) == tostring(face) then
			return child2
		end
	end
end

local function loadHandleTexture()
	local child = Blocks:FindFirstChild(parent.Name)

	if not child then
		return
	end

	for _, child2 in pairs(parent.Handle:GetChildren()) do
		if child2.Name ~= "Decal" then
			continue
		end

		local correctFace = findCorrectFace(child, child2.Face)

		if not correctFace then
			continue
		end

		child2.Texture = correctFace.Texture
		child2.Color3 = correctFace.Color3
		child2.Transparency = correctFace.Transparency
	end
end

local function loadToolImageAndTip() -- 1 equivalent call inferred from this helper
	local child = Blocks:FindFirstChild(parent.Name)

	if not child then
		return
	end

	parent.ToolTip = child.Name
	local decal = child:FindFirstChildWhichIsA("Decal")
	parent.TextureId = decal.Texture
	parent:SetAttribute("DecalColor", decal.Color3)
end

loadToolImageAndTip() -- inferred equivalent call
parent.Equipped:Connect(function()
	if LocalPlayer:WaitForChild("PlayerValues", 20):FindFirstChild(parent:GetAttribute("BlockPack")) then
		loadHandleTexture()
		v:activate(tostring(parent.Name), nil, nil)
	else
		parent.Parent = LocalPlayer.Backpack
		requestGamepass:FireServer(parent:GetAttribute("BlockPack"))
	end
end)
parent.Unequipped:Connect(function()
	v:cancel()
end)
parent.Activated:Connect(function()
	v:place(place)
end)