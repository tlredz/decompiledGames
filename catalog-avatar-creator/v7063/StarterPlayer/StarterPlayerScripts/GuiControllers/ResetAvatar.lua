local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local resetAvatar = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("ResetAvatar")
local main = resetAvatar:WaitForChild("Main")
local resetAvatar2 = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("BottomLeft"):WaitForChild("ResetAvatar")
local rigType = nil

local function FetchRobloxAvatarRigType()
	local success, result = pcall(function()
		local characterAppearanceInfoAsync = game.Players:GetCharacterAppearanceInfoAsync(LocalPlayer.UserId) or {}
		return Enum.HumanoidRigType[characterAppearanceInfoAsync.playerAvatarType or "R15"]
	end)
	return success and result or Enum.HumanoidRigType.R15
end

local function ResetAvatar()
	local dictionary = CatalogModule:ToDictionary((game.Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)))
	local itemsBucket = Analytics.ItemsBucket()
	game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
		Action = "CreateAndWearHumanoidDescription",
		Properties = dictionary,
		RigType = rigType
	})
	Analytics.Log("AvatarReset", { Type = "ResetAvatar", Items = itemsBucket })
end

local function PromptResetWithModal()
	local success, result = pcall(function()
		local characterAppearanceInfoAsync = game.Players:GetCharacterAppearanceInfoAsync(LocalPlayer.UserId) or {}
		return Enum.HumanoidRigType[characterAppearanceInfoAsync.playerAvatarType or "R15"]
	end)
	rigType = success and result or Enum.HumanoidRigType.R15
	local success2, humanoidDescriptionFromUserId = pcall(
		game.Players.GetHumanoidDescriptionFromUserId,
		game.Players,
		LocalPlayer.UserId
	)
	ModalPrompt.Prompt({
		Title = "Reset avatar?",
		Text = "Your outfit will be reset to your current Roblox avatar.",
		HumanoidDescription = success2 and humanoidDescriptionFromUserId or nil,
		RigType = rigType,
		Buttons = {
			{ Text = "Cancel" },
			{ Text = "Reset", OnClick = ResetAvatar }
		}
	})
end

main.Options.Yes.Activated:Connect(function()
	ToggleOpen(false)
	ResetAvatar()
end)
main.Options.No.Activated:Connect(function()
	ToggleOpen(false)
end)
main.Perspective.Activated:Connect(function()
	local viewportFrame = main.ViewportHolder:FindFirstChildOfClass("ViewportFrame")

	if viewportFrame then
		if viewportFrame.Target.Value == viewportFrame.WorldModel.NPC.HumanoidRootPart then
			viewportFrame.Target.Value = viewportFrame.WorldModel.NPC.Head
			viewportFrame:SetAttribute("MoveUp", 0.25)
		else
			viewportFrame.Target.Value = viewportFrame.WorldModel.NPC.HumanoidRootPart
			viewportFrame:SetAttribute("MoveUp", -0.25)
		end

		main.Perspective.Image = viewportFrame.Target.Value
			and viewportFrame.Target.Value.Name == "Head"
			and main.Perspective:GetAttribute("HeadFocusedImage")
			or main.Perspective:GetAttribute("HeadUnfocusedImage")
	end
end)

function OnOpened()
	local humanoidDescriptionFromUserId = game.Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
	main.ViewportHolder:ClearAllChildren()
	main.Perspective.Image = main.Perspective:GetAttribute("HeadUnfocusedImage")
	local success, result = pcall(function()
		local characterAppearanceInfoAsync = game.Players:GetCharacterAppearanceInfoAsync(LocalPlayer.UserId) or {}
		return Enum.HumanoidRigType[characterAppearanceInfoAsync.playerAvatarType or "R15"]
	end)
	rigType = success and result or Enum.HumanoidRigType.R15
	local createDraggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(humanoidDescriptionFromUserId, rigType)
	createDraggableVPFNPC.Parent = main.ViewportHolder
end

function OnClosed()
	main.ViewportHolder:ClearAllChildren()
end

local visible = false

function ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	main.Visible = visible

	if not visible then
		OnClosed()
		return
	end

	OnOpened()
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(resetAvatar)
end

local function OnResetAvatarRequested(_)
	PromptResetWithModal()
end

resetAvatar2.Activated:Connect(OnResetAvatarRequested)
main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= resetAvatar and visible then
		ToggleOpen(false)
	end
end)
game.ReplicatedStorage.Events.ClientToggleResetAvatarMenu.Event:Connect(OnResetAvatarRequested)