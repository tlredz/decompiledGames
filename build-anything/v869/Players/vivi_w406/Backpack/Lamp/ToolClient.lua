local parent = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local place = ReplicatedStorage:WaitForChild("Events"):WaitForChild("Place")
local placementHandler = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("placementHandler"))
local v = placementHandler.new()
local Blocks = ReplicatedStorage:WaitForChild("Blocks")
local LocalPlayer = game.Players.LocalPlayer

local function findCorrectFace(child, face)
	for _, decal in pairs(child:GetChildren()) do
		if decal:IsA("Decal") and tostring(decal.Face) == tostring(face) then
			return decal
		end
	end
end

local function loadHandleTexture()
	local child = Blocks:FindFirstChild(parent.Name)

	if not child then
		return
	end

	for _, decal in pairs(parent.Handle:GetChildren()) do
		if not decal:IsA("Decal") then
			continue
		end

		local correctFace = findCorrectFace(child, decal.Face)

		if not correctFace then
			continue
		end

		decal.Texture = correctFace.Texture
		decal.Color3 = correctFace.Color3
		decal.Transparency = correctFace.Transparency
	end
end

local function loadToolImageAndTip() -- 1 equivalent call inferred from this helper
	local child = Blocks:FindFirstChild(parent.Name)

	if not child then
		return
	end

	parent.ToolTip = child.Name
	local decal = child:FindFirstChildWhichIsA("Decal")

	if decal then
		parent.TextureId = decal.Texture
		parent:SetAttribute("DecalColor", decal.Color3)
	end
end

loadToolImageAndTip() -- inferred equivalent call
parent.Equipped:Connect(function()
	loadHandleTexture()
	v:activate(tostring(parent.Name), nil, nil)
end)
parent.Unequipped:Connect(function()
	v:cancel()
end)
parent.Activated:Connect(function()
	v:place(place)
end)