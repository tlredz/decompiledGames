local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
require(game.ReplicatedStorage.CatalogModule)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local savedOutfitsRemote = game.ReplicatedStorage:WaitForChild("Events"):WaitForChild("SavedOutfitsRemote")
local StartSavedOutfitsRecovery = game.ReplicatedStorage.Events:WaitForChild("StartSavedOutfitsRecovery")
local savedOutfitsRecovery = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("SavedOutfitsRecovery")
local scriptTemplates = savedOutfitsRecovery:WaitForChild("ScriptTemplates")
local main = savedOutfitsRecovery:WaitForChild("Main")
local list = main:WaitForChild("OutfitList"):WaitForChild("List")

function CreateOutfitButton(p, text)
	local clone = scriptTemplates.OutfitButton:Clone()
	clone.OutfitName.Text = text
	task.defer(function()
		clone.LoadingShine.Visible = true
		local humanoidModelFromDescription = game.Players:CreateHumanoidModelFromDescription(
			p,
			Enum.HumanoidRigType.R15,
			Enum.AssetTypeVerification.Always
		)

		for _, luaSourceContainer in pairs(humanoidModelFromDescription:GetChildren()) do
			if luaSourceContainer:IsA("LuaSourceContainer") then
				luaSourceContainer:Destroy()
			end
		end

		humanoidModelFromDescription.HumanoidRootPart.Anchored = true
		humanoidModelFromDescription.Humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoidModelFromDescription.HumanoidRootPart.CFrame = CFrame.new(0, -50, 0)
		humanoidModelFromDescription.Parent = workspace
		clone.ViewportFrame.Target.Value = humanoidModelFromDescription:WaitForChild("Head")
		local v = game.ReplicatedStorage.InsertedAnimations:FindFirstChild(p.IdleAnimation)
			or game.ReplicatedStorage.InsertedAnimations:FindFirstChild("IdleAnimation:0")

		if v then
			humanoidModelFromDescription.Humanoid:LoadAnimation(v):Play(0, 1, 0)
		end

		task.wait(0.25)

		if clone and clone.Parent and clone:FindFirstChild("ViewportFrame") then
			humanoidModelFromDescription.Parent = clone.ViewportFrame
			clone.LoadingShine.Visible = false
		else
			humanoidModelFromDescription:Destroy()
		end
	end)
	clone.MouseEnter:Connect(function()
		clone.ViewportFrame:SetAttribute("FOV", 60)
	end)
	clone.MouseLeave:Connect(function()
		clone.ViewportFrame:SetAttribute("FOV", 70)
	end)
	CollectionService:AddTag(clone, script:GetFullName())
	clone.Visible = true
	clone.Parent = list
	return clone
end

local flag = false

function RecoverOutfits()
	if flag then
		ToggleOpen()
		return
	end

	game.ReplicatedStorage.Events.ClientPopupMessage:Fire("Searching for deleted outfits...")
	local v = savedOutfitsRemote:InvokeServer({ Action = "RecoverDeletedOutfits" })

	if not v.Success then
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`<font color="#ff0000">[Error]:</font> {v.Message}`)
		return
	end

	flag = true
	ToggleOpen(true)
	game.ReplicatedStorage.Events.ClientPopupMessage:Fire(`{#v.Outfits:GetChildren()} outfit{#v.Outfits:GetChildren() == 1 and " was" or "s were"} found!`)

	for i, child in pairs(v.Outfits:GetChildren()) do
		local humanoidDescription = child:FindFirstChildOfClass("HumanoidDescription")
		local v2 = CreateOutfitButton(humanoidDescription, child:GetAttribute("OutfitName") or "Unnamed Outfit")
		v2.LayoutOrder = i
		local outfitFolder = child
		v2.Activated:Connect(function()
			if ModalPrompt.Prompt({
				Title = "Restore outfit?",
				Text = "Would you like to restore this deleted outfit?",
				HumanoidDescription = humanoidDescription,
				RigType = Enum.HumanoidRigType[outfitFolder:GetAttribute("RigType") or "R15"],
				Buttons = {
					{ Text = "Cancel" },
					{ Text = "Restore", Id = "Confirm" }
				}
			}) == "Confirm" then
				v2.Visible = false
				local v3 = savedOutfitsRemote:InvokeServer({
					Action = "RecoverDeletedOutfit",
					OutfitFolder = outfitFolder
				})
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v3.Message)
			end
		end)
	end
end

game.TextChatService.ChatCommands.SavedOutfitsRecovery.Triggered:Connect(function(_, _: string)
	RecoverOutfits()
end)
StartSavedOutfitsRecovery.Event:Connect(RecoverOutfits)
local visible = false

function ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	main.Visible = visible

	if not visible then
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
		return
	end

	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, {}, true)
	game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(savedOutfitsRecovery)
end

main.OutfitList.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)

local function UpdateOutfitViewportFrameVisibilities()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		if v.Visible then
			local y = v.AbsolutePosition.Y
			local v2 = v.AbsolutePosition.Y + v.AbsoluteSize.Y < list.AbsolutePosition.Y
			local v3 = list.AbsolutePosition.Y + list.AbsoluteSize.Y < y

			if v2 or v3 then
				v.ViewportFrame.Visible = false
			else
				v.ViewportFrame.Visible = true
			end
		else
			v.ViewportFrame.Visible = false
		end
	end
end

list:GetPropertyChangedSignal("CanvasPosition"):Connect(UpdateOutfitViewportFrameVisibilities)
list.ChildAdded:Connect(function()
	task.wait(0.1)
	UpdateOutfitViewportFrameVisibilities()
end)
list.ChildRemoved:Connect(function()
	task.wait(0.1)
	UpdateOutfitViewportFrameVisibilities()
end)
UpdateOutfitViewportFrameVisibilities()