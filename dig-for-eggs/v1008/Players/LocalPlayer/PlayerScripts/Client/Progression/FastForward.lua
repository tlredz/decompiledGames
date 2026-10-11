local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TrainingFastForwardConfig = require(ReplicatedStorage.Shared.TrainingFastForwardConfig)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local FastForwardView = require(script.Parent.FastForwardView)
local Menu = require(script.Parent.Parent.UI.Menu)
local Audio = require(script.Parent.Parent.Audio)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local child = ReplicatedStorage:WaitForChild(TrainingFastForwardConfig.RemoteName)
		local v = false
		local v2 = nil
		local v3 = 0
		local v4 = {
			Failed = "Please try again",
			Loading = "Loading your training...",
			Busy = "Please wait...",
			Pending = "Finish your current purchase first",
			NotTraining = "Stand on your trainer with your shovel",
			PowerFull = "Your Dig Power is full",
			RobuxUnavailable = "Purchase unavailable"
		}

		local function visible()
			return localPlayer:GetAttribute("AfkTraining") == true
				and localPlayer:GetAttribute("CurrenciesReady") == true
				and localPlayer:GetAttribute("TutorialStage") == "Done"
				and not (Menu.isAnyOpen() or GuiService.MenuIsOpen)
		end

		local function refresh()
			v2.Gui.Enabled = visible()

			if v2.Gui.Enabled then
				FastForwardView.layout(v2, playerGui)
				local amount = TrainingFastForwardConfig.amount(localPlayer:GetAttribute("DigPowerPerSwing"))
				v2.Buy:SetText(`SKIP 30 MIN ({FormatNumber(amount)})`)
				v2.Buy:SetEnabled(not v and TrainingFastForwardConfig.fits(localPlayer:GetAttribute("DigPower"), amount))
				local amount2 = TrainingFastForwardConfig.amount(
					localPlayer:GetAttribute("DigPowerPerSwing"),
					TrainingFastForwardConfig.ShortProduct
				)
				v2.ShortBuy:SetText(`SKIP 5 MIN ({FormatNumber(amount2)})`)
				v2.ShortBuy:SetEnabled(not v and TrainingFastForwardConfig.fits(
					localPlayer:GetAttribute("DigPower"),
					amount2
				))
				local now = os.clock()

				if v3 <= now then
					v2.Status.Text = ""
				end
			else
				v2.Buy:SetEnabled(false)
				v2.ShortBuy:SetEnabled(false)
			end
		end

		local function buy(value)
			local v5 = value or 30

			if v or not visible() then
				return
			end

			v = true
			refresh()
			task.spawn(function()
				local success, result = pcall(function()
					return child:InvokeServer(v5)
				end)
				v = false
				local v6 = (not success or type(result) ~= "table") and "Failed" or result.Code
				Audio.result(v6)
				local status = v2.Status
				local text = v4[v6] or ""
				local v7 = os.clock() + 3
				status.Text = text
				v3 = v7
				refresh()
			end)
		end

		v2 = FastForwardView.create(playerGui, buy)

		for _, v5 in {
			"AfkTraining",
			"CurrenciesReady",
			"TutorialStage",
			"DigPowerPerSwing",
			"DigPower"
		} do
			localPlayer:GetAttributeChangedSignal(v5):Connect(refresh)
		end

		ContextActionService:BindAction("FastForwardTraining", function(_, p, p2)
			if not visible() or GuiService.SelectedObject or UserInputService:GetFocusedTextBox() then
				return Enum.ContextActionResult.Pass
			end

			if p ~= Enum.UserInputState.Begin then
				return Enum.ContextActionResult.Sink
			end

			local v5

			if p2 and p2.KeyCode == Enum.KeyCode.DPadRight then
				v5 = v2.ShortBuy
			else
				v5 = v2.Buy
			end

			v5:Activate("Gamepad")
			return Enum.ContextActionResult.Sink
		end, false, Enum.KeyCode.ButtonR3, Enum.KeyCode.DPadRight)
		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.2 then
				return
			end

			total = 0
			refresh()
		end)
		refresh()
	end
}