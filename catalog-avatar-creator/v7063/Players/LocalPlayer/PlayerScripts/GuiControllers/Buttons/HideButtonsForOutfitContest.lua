local buttons = game.Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons")

local function Update()
	local outfitContestPrivateServer = workspace:GetAttribute("OutfitContestPrivateServer")
	buttons.Left.OpenOutfitLoader.Visible = not outfitContestPrivateServer
	buttons.Left.OpenCommunityOutfits.Visible = not outfitContestPrivateServer
	buttons.Right.OpenSavedOutfits.Visible = not outfitContestPrivateServer
	buttons.BottomRight.Effects.Visible = not outfitContestPrivateServer
	buttons.BottomRight.Photoshoot.Visible = not outfitContestPrivateServer
	buttons.TopCentre.OpenUGCStores.Visible = not outfitContestPrivateServer;
	(buttons.BottomCentre:FindFirstChild("CreateNewAvatar") or buttons.BottomRight:FindFirstChild("CreateNewAvatar") or buttons.BottomLeft:FindFirstChild("CreateNewAvatar")).Parent = outfitContestPrivateServer
		and buttons.BottomRight
		or buttons.BottomCentre
end

workspace:GetAttributeChangedSignal("OutfitContestPrivateServer"):Connect(Update)

if workspace:GetAttribute("OutfitContestPrivateServer") then
	Update()
end