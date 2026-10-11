game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Controllers = ReplicatedStorage.Client.Controllers
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local LocalModules = ReplicatedStorage.LocalModules
local DataController = require(Controllers.DataController)
local InterfaceController = require(Controllers.InterfaceController)
require(Packages.Janitor)
local Fusion = require(Packages.Fusion)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
require(Utilities.GetRemoteFunction)
local Player = require(Utilities.Player)
local KyleUtil = require(Utilities.KyleUtil)
local Spring = require(LocalModules.Spring)
local Hydrate = Fusion.Hydrate
local Computed = Fusion.Computed
local OnEvent = Fusion.OnEvent
local seashellMinigame = Player.GetPlayerGui():WaitForChild("SeashellMinigame")
local sfx = seashellMinigame:WaitForChild("Sfx")
seashellMinigame:WaitForChild("Options"):WaitForChild("Quit")
local header = seashellMinigame:WaitForChild("Header")
local complete = seashellMinigame:WaitForChild("Complete")
local seashellMinigame2 = ReplicatedStorage:WaitForChild("Assets").SeashellMinigame
local minigame = seashellMinigame2.Minigame
local seashellsOptions = seashellMinigame2.SeashellsOptions
local consolePrompt = seashellMinigame2.ConsolePrompt
local vfx = seashellMinigame2.VFX
local tweenInfo = TweenInfo.new(0.5)
local tweenInfo2 = TweenInfo.new(15, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut)
local mouseButton1ClickConnection = nil
local v = nil
local v2 = nil
local SeashellMinigame = {
	Name = "SeashellController",
	_activeMinigame = Fusion.Value(false),
	_resultScreen = Fusion.Value(false),
	_collectedAmount = Fusion.Value(0),
	_collectedShells = {}
}
local v3 = {
	Begin = GetRemoteEvent("SeashellMinigameBegin"),
	Finished = GetRemoteEvent("SeashellMinigameEnd"),
	SendSeashells = GetRemoteEvent("SendSeashells"),
	CollectSeashell = GetRemoteEvent("CollectSeashell"),
	UpdateSeashell = GetRemoteEvent("UpdateSeashell")
}
local v4 = nil

local function isUserUsingController() -- 2 equivalent calls inferred from this helper
	return UserInputService:GetLastInputType().Name:find("Gamepad") ~= nil
end

local function setupSunburst(sunburst)
	if v then
		v:Cancel()
		v:Destroy()
	end

	if v2 then
		v2:Cancel()
		v2:Destroy()
	end

	v = TweenService:Create(sunburst, tweenInfo2, { Rotation = 180 })
	v2 = TweenService:Create(sunburst, tweenInfo2, { Rotation = 360 })
	v.Completed:Connect(function()
		v2:Play()
	end)
	v2.Completed:Connect(function()
		sunburst.Rotation = 0
		v:Play()
	end)
	sunburst.Rotation = 0
	v:Play()
end

function SeashellMinigame.Init(_)
	v4 = DataController:WaitForMyReplica()
	minigame.Parent = workspace
	SeashellMinigame:SetupUI()
	SeashellMinigame:SetupNPC()
	Hydrate((minigame.NPC:FindFirstChild("Prompt", true)))({
		Enabled = Computed(function()
			return not SeashellMinigame._activeMinigame:get()
		end),
		[OnEvent("Triggered")] = function()
			if
				86400 - (workspace:GetServerTimeNow() - v4.Data.SeashellLastComplete) > 0
				or (SeashellMinigame._activeMinigame:get() or SeashellMinigame._resultScreen:get())
			then
				return
			end

			SeashellMinigame._activeMinigame:set(true)
			TextChatService:DisplayBubble(
				minigame.NPC.Head,
				"Oh, hello there! The beach is covered in beautiful seashells today! Could you help me gather some?"
			)
			task.wait(2)
			v3.Begin:FireServer()
		end
	})
	v3.SendSeashells.OnClientEvent:Connect(function(p)
		SeashellMinigame:SetupSeashells(p)
	end)
	v3.UpdateSeashell.OnClientEvent:Connect(function(collectedShells)
		SeashellMinigame._collectedAmount:set(#collectedShells)
		SeashellMinigame._collectedShells = collectedShells

		if SeashellMinigame._activeMinigame:get() then
			sfx.Collect:Play()
		end

		for _, collectedShell in collectedShells do
			if minigame.ActiveSeashells:FindFirstChild((tostring(collectedShell))) then
				minigame.ActiveSeashells:FindFirstChild((tostring(collectedShell))):Destroy()
			end
		end
	end)
	v3.Finished.OnClientEvent:Connect(function(p: number)
		SeashellMinigame:ResultScreen(p)
	end)
end

function SeashellMinigame:SetupUI()
	Hydrate(seashellMinigame)({
		Enabled = Computed(function()
			return SeashellMinigame._activeMinigame:get() or SeashellMinigame._resultScreen:get()
		end)
	})
	Hydrate(header)({
		Visible = Computed(function()
			return SeashellMinigame._activeMinigame:get() and not SeashellMinigame._resultScreen:get()
		end)
	})
	Hydrate(header.Label)({
		Text = Computed(function()
			return "Find the seashells (" .. SeashellMinigame._collectedAmount:get() .. "/15)"
		end)
	})
	Hydrate(header.Label.Label)({
		Text = Computed(function()
			return "Find the seashells (" .. SeashellMinigame._collectedAmount:get() .. "/15)"
		end)
	})
end

function SeashellMinigame:ResultScreen(p: number)
	SeashellMinigame._activeMinigame:set(false)
	SeashellMinigame._collectedAmount:set(0)
	SeashellMinigame._collectedShells = {}
	SeashellMinigame._resultScreen:set(true)
	local clone = complete.Template:Clone()
	clone.Visible = true
	clone.Parent = complete
	clone.Content.Banner.FlowerAmount.Text = "+ " .. p .. " Flowers"
	clone.Content.Banner.FlowerAmount.Label.Text = "+ " .. p .. " Flowers"
	setupSunburst(clone.Sunburst)
	TweenService:Create(clone.Backdrop, tweenInfo, { ImageTransparency = 0 }):Play()
	task.wait(0.05)
	Spring.target(clone.Sunburst.UIScale, 0.3, 3, { Scale = 1 })
	task.defer(function()
		for i = 1, 3 do
			local icon = clone.Content.Icons[tostring(i)]
			Spring.target(icon, 0.35, 3, {
				Position = icon:GetAttribute("finalPos"),
				ImageTransparency = 0
			})
			task.wait(0.1)
		end
	end)
	Spring.target(clone.Content.Banner.UIScale, 0.6, 4, { Scale = 1 })
	task.wait(0.05)
	Spring.target(clone.Content.Banner.FlowerAmount, 0.75, 4, {
		Position = clone.Content.Banner.FlowerAmount:GetAttribute("finalPos"),
		TextTransparency = 0
	})
	Spring.target(clone.Content.Banner.FlowerAmount.UIStroke, 0.75, 4, { Transparency = 0 })
	Spring.target(clone.Content.Banner.FlowerAmount.Label, 0.75, 4, { TextTransparency = 0 })
	Spring.target(clone.Content.Banner.FlowerAmount.Label.UIStroke, 0.75, 4, { Transparency = 0 })
	task.wait(2)
	clone.Content.ClickToContinueTextLabel.Visible = true
	mouseButton1ClickConnection = clone.MouseButton1Click:Connect(function()
		SeashellMinigame._resultScreen:set(false)
		mouseButton1ClickConnection:Disconnect()
		clone:Destroy()
	end)
end

function SeashellMinigame:SetupNPC()
	local info = minigame.NPC:FindFirstChild("Info", true)
	Hydrate(info.Canvas.Notif)({
		Visible = Computed(function()
			InterfaceController.CurrentTimestamp:get()
			return not SeashellMinigame._activeMinigame:get()
				and 86400 - (workspace:GetServerTimeNow() - v4.Data.SeashellLastComplete) <= 0
		end)
	})
	Hydrate(info.Canvas.Label)({
		Visible = Computed(function()
			InterfaceController.CurrentTimestamp:get()
			return not SeashellMinigame._activeMinigame:get()
				and 86400 - (workspace:GetServerTimeNow() - v4.Data.SeashellLastComplete) > 0
		end)
	})
	Hydrate(info.Canvas.Timer)({
		Visible = Computed(function()
			InterfaceController.CurrentTimestamp:get()
			return not SeashellMinigame._activeMinigame:get()
				and 86400 - (workspace:GetServerTimeNow() - v4.Data.SeashellLastComplete) > 0
		end),
		Text = Computed(function()
			InterfaceController.CurrentTimestamp:get()
			local v5 = math.clamp(86400 - (workspace:GetServerTimeNow() - v4.Data.SeashellLastComplete), 0, 86400)
			return KyleUtil.convertToHMS(v5)
		end)
	})
end

function SeashellMinigame:SetupSeashells(items)
	local function foundSeashell(name: number) -- 2 equivalent calls inferred from this helper
		v3.CollectSeashell:FireServer(name)
	end

	local clone = seashellsOptions:Clone()

	for _, item in items do
		local child = clone:FindFirstChild((tostring(item)))

		if not child then
			continue
		end

		child.Parent = minigame.ActiveSeashells
		local clickDetector = Instance.new("ClickDetector")
		clickDetector.MaxActivationDistance = 40
		clickDetector.Parent = child
		Hydrate(clickDetector)({
			[OnEvent("MouseClick")] = function()
				if not SeashellMinigame._activeMinigame:get() then
					return
				end

				foundSeashell(tonumber(child.Name)) -- inferred equivalent call
			end
		})
		local clone2 = consolePrompt:Clone()
		clone2.Parent = child
		Hydrate(clone2)({
			Enabled = Computed(function()
				InterfaceController.CurrentTimestamp:get()
				return isUserUsingController() -- inferred equivalent call
			end),
			[OnEvent("Triggered")] = function()
				if not (SeashellMinigame._activeMinigame:get() and isUserUsingController()) then -- inferred equivalent call
					return
				end

				foundSeashell(tonumber(child.Name)) -- inferred equivalent call
			end
		})
		local clone3 = vfx.Main:Clone()
		clone3.Parent = child
		task.spawn(function()
			while child and child.Parent == minigame.ActiveSeashells do
				task.wait(math.random(5, 15))

				if not child or child.Parent ~= minigame.ActiveSeashells then
					break
				end

				for _, child2 in clone3:GetChildren() do
					child2:Emit(child2:GetAttribute("EmitCount"))
				end
			end
		end)
	end

	clone:Destroy()
end

return SeashellMinigame