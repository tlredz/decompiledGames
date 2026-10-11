local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local HumanoidDescriptionItemsList = require(game.ReplicatedStorage.CatalogModule.AssetButtonFactory.HumanoidDescriptionItemsList)
local Transitions = require(game.ReplicatedStorage.Modules.UI.Transitions)
local GuiService = game:GetService("GuiService")
local inspectHumanoidDescription = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("InspectHumanoidDescription")
local holder = inspectHumanoidDescription:WaitForChild("Holder")
local main = holder:WaitForChild("Main")
local topbarKeepOutPadding = holder:WaitForChild("TopbarKeepOutPadding")
holder.Visible = false
local humanoidDescription = nil
local rigType = nil
local frameToMakeVisibleAfterClosing = nil
local onWearButtonActivated = nil
local applyDescriptionFinishedConnection = nil
local size = main.Wear.Size
HumanoidDescriptionItemsList:Setup(main.OutfitItems.List, main.ViewportHolder.Holder, main.OutfitCost, "<PRICE>")

function ExitGui()
	if frameToMakeVisibleAfterClosing then
		frameToMakeVisibleAfterClosing.Visible = true
	end

	Transitions.Hide(holder, main)

	if applyDescriptionFinishedConnection then
		applyDescriptionFinishedConnection:Disconnect()
		applyDescriptionFinishedConnection = nil
	end
end

game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if p ~= inspectHumanoidDescription and holder.Visible then
		frameToMakeVisibleAfterClosing = nil
		ExitGui()
	end
end)

local function DisplayOutfit(state)
	humanoidDescription = state.HumanoidDescription
	rigType = state.RigType or LocalPlayer.Character.Humanoid.RigType
	main.OutfitName.Text = state.Title or ""
	main.OutfitName.Visible = state.Title ~= nil

	local function CreateDraggableVPFNPC(_, p)
		main.ViewportHolder.Holder:ClearAllChildren()
		local createDraggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(state.HumanoidDescription, p)
		createDraggableVPFNPC.Parent = main.ViewportHolder.Holder
	end

	task.defer(CreateDraggableVPFNPC, state.HumanoidDescription, state.RigType)
	main.Wear.Visible = not state.DisableWearButton
	main.Wear.Text = state.WearButtonText or "Wear"
	main.Wear.Size = state.WearButtonSize or size
	topbarKeepOutPadding.PaddingTop = UDim.new(0, GuiService.TopbarInset.Max.Y)
	main.OutfitItems.List.CanvasPosition = Vector2.zero
	main.Position = state.FramePosition or UDim2.fromScale(0.5, 0.5)
	Transitions.Show(holder, main)
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(inspectHumanoidDescription)

	if applyDescriptionFinishedConnection then
		applyDescriptionFinishedConnection:Disconnect()
		applyDescriptionFinishedConnection = nil
	end

	if state.UpdateVPFWhenLocalPlayersDescriptionIsChanged then
		applyDescriptionFinishedConnection = LocalPlayer.Character:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(humanoidDescription2)
			state.HumanoidDescription = humanoidDescription2
			humanoidDescription = humanoidDescription2
			task.defer(CreateDraggableVPFNPC, humanoidDescription2, LocalPlayer.Character.Humanoid.RigType)
		end)
	end

	onWearButtonActivated = state.OnWearButtonActivated
	frameToMakeVisibleAfterClosing = state.FrameToMakeVisibleAfterClosing
end

game.ReplicatedStorage.Events.ClientInspectHumanoidDescription.Event:Connect(DisplayOutfit)
main.Perspective.Activated:Connect(function()
	local viewportFrame = main.ViewportHolder.Holder:FindFirstChildOfClass("ViewportFrame")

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
main.ViewportHolder.Holder.ChildAdded:Connect(function(viewportFrame)
	if viewportFrame:IsA("ViewportFrame") then
		if viewportFrame:WaitForChild("Target").Value == nil then
			viewportFrame.Target:GetPropertyChangedSignal("Value"):Wait()
		end

		main.Perspective.Image = viewportFrame.Target.Value
			and viewportFrame.Target.Value.Name == "Head"
			and main.Perspective:GetAttribute("HeadFocusedImage")
			or main.Perspective:GetAttribute("HeadUnfocusedImage")
	end
end)
main.Wear.Activated:Connect(function()
	frameToMakeVisibleAfterClosing = nil
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(nil)
	ExitGui()

	if onWearButtonActivated then
		onWearButtonActivated()
	else
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "CreateAndWearHumanoidDescription",
			Properties = CatalogModule:ToDictionary(humanoidDescription),
			RigType = rigType
		})
	end
end)
main.PurchaseItems.Activated:Connect(function()
	task.spawn(Transitions.Hide, holder, main)
	game.ReplicatedStorage.Events.ClientPurchaseItems:Fire(humanoidDescription, holder, main.Position)
end)
main.Exit.Activated:Connect(ExitGui)
local animationPreviewOptions = main:WaitForChild("AnimationPreviewOptions")

function PreviewAnimation(value)
	for _, button in pairs(animationPreviewOptions:GetChildren()) do
		if button:IsA("GuiButton") then
			button.ImageLabel.Image = button.Name == value and button:GetAttribute("SelectedImage")
				or button:GetAttribute("UnselectedImage")
		end
	end

	local humanoid = main.ViewportHolder.Holder:FindFirstChildWhichIsA("Humanoid", true)
	local animator = humanoid and (humanoid:FindFirstChild("Animator") or Instance.new("Animator", humanoid))

	if humanoid and animator then
		for _, v in pairs(animator:GetPlayingAnimationTracks()) do
			if v.Name == "AnimationOverride" then
				v:Stop()
			end
		end

		local animate = humanoid.Parent:FindFirstChild("Animate")
		local animation = animate
			and animate:FindFirstChild(value:lower())
			and animate[value:lower()]:FindFirstChildOfClass("Animation")

		if animation then
			local track = animator:LoadAnimation(animation)
			track.Name = "AnimationOverride"
			track.Priority = Enum.AnimationPriority.Action
			track.Looped = true
			track:Play(0.2)
		end
	end
end

for _, button in pairs(animationPreviewOptions:GetChildren()) do
	if not button:IsA("GuiButton") then
		continue
	end

	local v = button
	button.Activated:Connect(function()
		PreviewAnimation(v.Name)
	end)
end

main.ViewportHolder.Holder.ChildAdded:Connect(function(child)
	child:WaitForChild("WorldModel"):WaitForChild("NPC"):WaitForChild("Humanoid")
	child.WorldModel.NPC:WaitForChild("Animate")
	PreviewAnimation("Idle")
end)
LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("BottomLeft"):WaitForChild("ViewCurrentlyWearing").Activated:Connect(function()
	if holder.Visible and main.OutfitItems.OutfitName.Text == "Currently Wearing" then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(nil)
		return
	end

	local humanoid = LocalPlayer.Character.Humanoid
	game.ReplicatedStorage.Events.ClientInspectHumanoidDescription:Fire({
		HumanoidDescription = humanoid:GetAppliedDescription(),
		RigType = humanoid.RigType,
		Title = "Currently Wearing",
		WearButtonText = "Save to Roblox",
		WearButtonSize = UDim2.fromScale(0.25, 0.085),
		OnWearButtonActivated = function()
			game.ReplicatedStorage.Events.ClientSaveOutfitToRoblox:Fire(nil, nil, nil, true, true)
		end,
		UpdateVPFWhenLocalPlayersDescriptionIsChanged = true
	})
end)