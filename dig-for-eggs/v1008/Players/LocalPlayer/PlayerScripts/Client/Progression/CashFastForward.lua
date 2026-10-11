local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CashFastForwardConfig = require(ReplicatedStorage.Shared.CashFastForwardConfig)
local ProgressionConfig = require(ReplicatedStorage.Shared.ProgressionConfig)
local PlotPresence = require(ReplicatedStorage.Shared.PlotPresence)
local ProgressionMath = require(ReplicatedStorage.Shared.ProgressionMath)
local FormatNumber = require(ReplicatedStorage.Shared.FormatNumber)
local FastForwardView = require(script.Parent.FastForwardView)
local Menu = require(script.Parent.Parent.UI.Menu)
local Audio = require(script.Parent.Parent.Audio)
return {
	start = function()
		local localPlayer = Players.LocalPlayer
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local child = ReplicatedStorage:WaitForChild(CashFastForwardConfig.RemoteName)
		local v = false
		local v2 = nil
		local v3 = 0
		local v4 = {
			Failed = "Please try again",
			Loading = "Loading your cash...",
			Busy = "Please wait...",
			Pending = "Finish your current purchase first",
			NotInPlot = "Stand on your own plot",
			NoIncome = "Equip an animal to earn cash",
			CashFull = "Your Cash is full",
			SaveUnavailable = "Could not save. Please try again.",
			RobuxUnavailable = "Purchase unavailable"
		}

		local function visible()
			return localPlayer:GetAttribute("CurrenciesReady") == true
				and localPlayer:GetAttribute("AfkTraining") ~= true
				and localPlayer:GetAttribute("TutorialStage") == "Done"
				and not Menu.isAnyOpen()
				and not GuiService.MenuIsOpen
				and PlotPresence.ownPlot(localPlayer)
		end

		local function refresh()
			v2.Gui.Enabled = visible()

			if v2.Gui.Enabled then
				FastForwardView.layout(v2, playerGui)
				local v5 = math.max(
					CashFastForwardConfig.amount(localPlayer:GetAttribute("CashPerSecond")),
					ProgressionMath.balance(localPlayer:GetAttribute("CashFastForwardQuote"), "Cash")
				)
				v2.Buy:SetText(`SKIP 30 MIN (${FormatNumber(v5)})`)
				v2.Buy:SetEnabled(not v and CashFastForwardConfig.fits(localPlayer:GetAttribute("Cash"), v5))
				local v6 = math.max(
					CashFastForwardConfig.amount(
						localPlayer:GetAttribute("CashPerSecond"),
						CashFastForwardConfig.ShortProduct
					),
					ProgressionMath.balance(
						localPlayer:GetAttribute(CashFastForwardConfig.ShortProduct.QuoteKey),
						"Cash"
					)
				)
				v2.ShortBuy:SetText(`SKIP 5 MIN (${FormatNumber(v6)})`)
				v2.ShortBuy:SetEnabled(not v and CashFastForwardConfig.fits(localPlayer:GetAttribute("Cash"), v6))
				local now = os.clock()

				if v3 <= now then
					v2.Status.Text = v5 <= 0 and "Equip an animal to earn cash" or ""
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

		v2 = FastForwardView.create(playerGui, buy, {
			Name = "FastForwardCash",
			ButtonName = "BuyCashTime",
			Tone = "Green",
			Icon = ProgressionConfig.CashIcon
		})

		for _, v5 in {
			"AfkTraining",
			"CurrenciesReady",
			"TutorialStage",
			"CashPerSecond",
			"Cash",
			"CashFastForwardQuote",
			"CashFastForward5Quote",
			"AssignedPlotIndex"
		} do
			localPlayer:GetAttributeChangedSignal(v5):Connect(refresh)
		end

		ContextActionService:BindAction("FastForwardCash", function(_, p, p2)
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