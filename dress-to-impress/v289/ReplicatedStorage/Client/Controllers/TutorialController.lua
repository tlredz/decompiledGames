local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local ConfettiEffect = require(ReplicatedStorage.LocalModules.ConfettiEffect)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local Assets = ReplicatedStorage:WaitForChild("Assets")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local clone = Assets:WaitForChild("TutorialZones"):Clone()
local remoteEvent = GetRemoteEvent("TutorialFinished")

local function arrowFade(tutorial)
	TweenService:Create(tutorial, TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		ImageTransparency = 1
	}):Play()
	task.delay(0.75, function()
		tutorial.Visible = false
	end)
end

local v = {
	[0] = {
		Name = "Skintones",
		Physical = clone:WaitForChild("Skintones"),
		Task = "Step 1: Edit your Skintone!"
	},
	[1] = {
		Name = "Makeup",
		Physical = clone:WaitForChild("MakeUp"),
		Task = "Step 2: Pick a Makeup Look!"
	},
	[2] = {
		Name = "Hair",
		Physical = clone:WaitForChild("Hair"),
		Task = "Step 3: Pick a Hairstyle!"
	},
	[3] = {
		Name = "Nails",
		Physical = clone:WaitForChild("Nails"),
		Task = "Step 4: Color your Nails!"
	},
	[4] = {
		Name = "RandomItem",
		Physical = clone:WaitForChild("RandomItem"),
		Task = "Step 5: Select a Random Item!",
		Clear = function()
			local main = PlayerGui:WaitForChild("Color Window"):WaitForChild("Main")
			main.Close.Visible = false
		end
	},
	[5] = {
		Name = "ColorItem",
		Physical = false,
		Task = "Step 6: Color your item using the Color Menu!)",
		UI = PlayerGui:WaitForChild("Color Window"):WaitForChild("Main"),
		UIArrowSize = UDim2.fromScale(0.145, 0.164),
		Clear = function()
			arrowFade(PlayerGui:WaitForChild("Color Window"):WaitForChild("Main").Tutorial)
			local main = PlayerGui:WaitForChild("Color Window"):WaitForChild("Main")
			main.Close.Visible = true
		end
	},
	[6] = {
		Name = "CloseColoring",
		Physical = false,
		Task = "Step 7: Close out of the Coloring Menu!",
		UI = PlayerGui:WaitForChild("Color Window"):WaitForChild("Main"):WaitForChild("Close"),
		UIArrowSize = UDim2.fromScale(0.595, 0.606),
		Clear = function()
			arrowFade(PlayerGui:WaitForChild("Color Window"):WaitForChild("Main"):WaitForChild("Close").Tutorial)
		end
	},
	[7] = {
		Name = "DeleteItemMenu",
		Physical = false,
		Task = "Step 8: Open the Edit Menu!",
		UI = PlayerGui:WaitForChild("HUD"):WaitForChild("Right"):WaitForChild("Bar"):WaitForChild("Wearing"),
		UIArrowSize = UDim2.fromScale(0.777, 0.813),
		Clear = function()
			arrowFade(PlayerGui:WaitForChild("HUD"):WaitForChild("Right"):WaitForChild("Bar"):WaitForChild("Wearing").Tutorial)
		end
	},
	[8] = {
		Name = "DeleteItem",
		Physical = false,
		Task = "Step 9: Delete the Item!",
		UI = PlayerGui:WaitForChild("Widgets"):WaitForChild("WearingBar"),
		UIArrowSize = UDim2.fromScale(0.145, 0.164),
		Clear = function()
			arrowFade(PlayerGui:WaitForChild("Widgets"):WaitForChild("WearingBar").Tutorial)
		end
	}
}
clone.Parent = workspace
local TutorialController = {
	Name = "TutorialController",
	_CurrentJanitor = nil,
	_inTutorial = false,
	_tutorialRoutine = nil,
	_tutorialFocus = nil,
	arrowInst = nil,
	Init = function(_) end
}

function TutorialController.Start(_)
	task.spawn(function()
		repeat
			task.wait()
		until LocalPlayer.Character

		local v2 = DataController:WaitForMyReplica()

		if not v2 then
			return
		end

		local character = LocalPlayer.Character
		TutorialController.arrowInst = Assets:WaitForChild("VFX"):WaitForChild("TutorialArrow"):Clone()
		TutorialController.arrowInst.Parent = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")

		local function inRound()
			if v2.Data.TutorialCompleted or workspace:GetAttribute("ServerType") ~= "Classic" then
				return
			end

			if ReplicatedStorage:GetAttribute("InRound") then
				task.wait(2)

				if not TutorialController._inTutorial and (ReplicatedStorage:GetAttribute("TimeLeft") or 0) > 5 then
					TutorialController._tutorialRoutine = coroutine.create(function()
						TutorialController._inTutorial = true
						TutorialController:AssignArrow(character, LocalPlayer:GetAttribute("TutorialStep") or 0)
					end)
					coroutine.resume(TutorialController._tutorialRoutine)
				end
			elseif TutorialController._inTutorial then
				TutorialController:EndTutorial(true)
			end
		end

		ReplicatedStorage:GetAttributeChangedSignal("InRound"):Connect(function()
			inRound()
		end)
		inRound()
	end)
end

function TutorialController:swapText(p)
	local tutorial = PlayerGui:WaitForChild("Tutorial")

	if p then
		tutorial.Holder.Title.Position = UDim2.fromScale(0.5, 0.791)
		tutorial.Holder.Title.Size = UDim2.fromScale(0.242, 0.074)
	else
		tutorial.Holder.Title.Position = UDim2.fromScale(0.5, 0.96)
		tutorial.Holder.Title.Size = UDim2.fromScale(0.264, 0.049)
	end
end

function TutorialController:Validate(parent)
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.fromRGB(255, 108, 248)
	highlight.FillTransparency = 0
	highlight.OutlineTransparency = 1
	TweenService:Create(highlight, TweenInfo.new(0.95, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
		FillTransparency = 1
	}):Play()
	highlight.Parent = parent
	highlight.DepthMode = Enum.HighlightDepthMode.Occluded
	PlayerGui:WaitForChild("Tutorial").ZoneDone:Play()
	task.delay(0.95, function()
		highlight:Destroy()
	end)
end

function TutorialController:ClearPast(p: number)
	if v[p].Clear then
		v[p].Clear()
	end
end

function TutorialController.Advance(_, p: number)
	local character = LocalPlayer.Character

	if TutorialController._inTutorial and TutorialController._tutorialFocus == p then
		TutorialController:Validate(character)
		TutorialController:ClearPast(p)
		local v2 = p + 1

		if v[p + 1] then
			TutorialController:AssignArrow(character, v2)
		else
			TutorialController:EndTutorial()
		end
	end
end

function TutorialController:AssignArrow(instance, tutorialFocus)
	if TutorialController._CurrentJanitor then
		TutorialController._CurrentJanitor:Destroy()
		TutorialController._CurrentJanitor = nil
	end

	local maid = Janitor.new()
	TutorialController._CurrentJanitor = maid
	TutorialController._tutorialFocus = tutorialFocus
	LocalPlayer:SetAttribute("TutorialStep", tutorialFocus)
	local v2 = v[tutorialFocus]

	if v2.Physical then
		TutorialController.arrowInst.Enabled = true
		TutorialController.arrowInst.Attachment0 = v2.Physical:WaitForChild("1")
		TutorialController.arrowInst.Attachment1 = instance.HumanoidRootPart.RootRigAttachment
		local overlapParams = OverlapParams.new()
		overlapParams.FilterType = Enum.RaycastFilterType.Include
		overlapParams.FilterDescendantsInstances = instance:GetChildren()
		local v3 = 0
		local total = 0

		local function scanForArrow(partsInPart)
			for _, item in pairs(partsInPart) do
				if not item:IsDescendantOf(instance) then
					continue
				end

				v3 = 0
				return true
			end

			return false
		end

		maid:Add(RunService.RenderStepped:Connect(function(dt)
			total += (v3 - total) * math.clamp(dt * 15, 0, 1)
			TutorialController.arrowInst.Brightness = total

			if v2.Physical and scanForArrow(workspace:GetPartsInPart(v2.Physical, overlapParams)) then
				return
			end

			if
				v[tutorialFocus - 1]
				and v[tutorialFocus - 1].Physical
				and scanForArrow(workspace:GetPartsInPart(v[tutorialFocus - 1].Physical, overlapParams))
			then
				return
			end

			v3 = 1
		end), "Disconnect")
	else
		TutorialController.arrowInst.Enabled = false
		v2.UI.Tutorial.Visible = true
		v2.UI.Tutorial.ImageTransparency = 0
		TutorialController:swapText(false)
		local uiArrowSize = v2.UIArrowSize
		local udim = UDim2.new(
			v2.UIArrowSize.X.Scale * 1.165,
			v2.UIArrowSize.X.Offset,
			v2.UIArrowSize.Y.Scale * 1.165,
			v2.UIArrowSize.Y.Offset
		)
		local total = 0
		maid:Add(RunService.RenderStepped:Connect(function(dt)
			total += dt * 6
			local midpoint = (math.sin(total) + 1) / 2
			v2.UI.Tutorial.Size = UDim2.new(
				math.clamp(uiArrowSize.X.Scale + (udim.X.Scale - uiArrowSize.X.Scale) * midpoint, 0, 10),
				math.clamp(uiArrowSize.X.Offset + (udim.X.Offset - uiArrowSize.X.Offset) * midpoint, -1e999, 1e999),
				math.clamp(uiArrowSize.Y.Scale + (udim.Y.Scale - uiArrowSize.Y.Scale) * midpoint, 0, 10),
				(math.clamp(uiArrowSize.Y.Offset + (udim.Y.Offset - uiArrowSize.Y.Offset) * midpoint, -1e999, 1e999))
			)
		end), "Disconnect")
	end

	local tutorial = PlayerGui:WaitForChild("Tutorial")
	tutorial.Holder.Visible = true
	tutorial.Holder.Title.Text = v2.Task
end

function TutorialController:EndTutorial(p)
	local tutorial = PlayerGui:WaitForChild("Tutorial")
	TutorialController.arrowInst.Attachment0 = nil
	TutorialController.arrowInst.Attachment1 = nil

	if TutorialController._CurrentJanitor then
		TutorialController._CurrentJanitor:Destroy()
		TutorialController._CurrentJanitor = nil
	end

	TutorialController._inTutorial = false
	TutorialController._tutorialFocus = nil
	coroutine.close(TutorialController._tutorialRoutine)
	tutorial.Holder.Visible = false

	for _, v2 in ipairs(v) do
		if v2.Clear then
			v2.Clear()
		end
	end

	if not p then
		LocalPlayer:SetAttribute("TutorialStep", nil)
		ConfettiEffect()
		TutorialController:EndUIAnimation()
		remoteEvent:FireServer()
	end
end

function TutorialController:EndUIAnimation()
	local tutorial = PlayerGui:WaitForChild("Tutorial")
	tutorial.TutorialCompleted.Visible = true
	tutorial.TutorialCompleted.Position = UDim2.fromScale(0.5, 0.5)
	tutorial.TutorialCompleted.Title.UIScale.Scale = 0
	tutorial.TutorialCompleted.Title.Rotation = 45
	TweenService:Create(
		tutorial.TutorialCompleted.Title.UIScale,
		TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Scale = 2.5 }
	):Play()
	TweenService:Create(
		tutorial.TutorialCompleted.Title,
		TweenInfo.new(1.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Rotation = 0 }
	):Play()
	TweenService:Create(
		tutorial.TutorialCompleted,
		TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ GroupTransparency = 0 }
	):Play()
	tutorial.Completed:Play()
	task.delay(1.75, function()
		TweenService:Create(
			tutorial.TutorialCompleted,
			TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			{ GroupTransparency = 1, Position = UDim2.fromScale(0.5, 0.2) }
		):Play()
		task.wait(0.75)
		tutorial.TutorialCompleted.Visible = false
	end)
end

return TutorialController