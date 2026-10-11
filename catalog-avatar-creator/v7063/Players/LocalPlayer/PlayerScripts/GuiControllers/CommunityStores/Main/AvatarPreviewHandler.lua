local AvatarPreviewHandler = {}
local LocalPlayer = game.Players.LocalPlayer
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local avatarPreview = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CommunityStores"):WaitForChild("Holder"):WaitForChild("AvatarPreview")
local viewportHolder = avatarPreview:WaitForChild("ViewportHolder")
local perspective = avatarPreview:WaitForChild("Perspective")
local v = "HumanoidRootPart"

local function UpdatePerspective()
	local npc = viewportHolder:FindFirstChild("NPC", true)
	local viewportFrame = viewportHolder:FindFirstChildWhichIsA("ViewportFrame", true)

	if not (npc and viewportFrame) then
		return
	end

	if v == "HumanoidRootPart" then
		viewportFrame.Target.Value = npc.HumanoidRootPart
		viewportFrame:SetAttribute("MoveUp", -0.25)
	else
		viewportFrame.Target.Value = npc.Head
		viewportFrame:SetAttribute("MoveUp", 0.25)
	end
end

perspective.Activated:Connect(function()
	v = v == "HumanoidRootPart" and "Head" or "HumanoidRootPart"
	UpdatePerspective()
end)

function AvatarPreviewHandler:UpdatePreviewNPC(p)
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(p, humanoid and humanoid.RigType)
	viewportHolder:ClearAllChildren()
	draggableVPFNPC.Parent = viewportHolder
	UpdatePerspective()
end

local function OnCharacterAdded(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(function(p)
		AvatarPreviewHandler:UpdatePreviewNPC(p)
	end)
	local appliedDescription = humanoid:FindFirstChildOfClass("HumanoidDescription")
		and humanoid:GetAppliedDescription()

	if appliedDescription then
		AvatarPreviewHandler:UpdatePreviewNPC(appliedDescription)
	end
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character)
end

return AvatarPreviewHandler