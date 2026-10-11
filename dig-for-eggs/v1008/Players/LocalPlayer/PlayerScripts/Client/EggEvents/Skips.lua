local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local ContextActionService = game:GetService("ContextActionService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local EggEventSkipCatalog = require(ReplicatedStorage.Shared.EggEventSkipCatalog)
local EggEventRules = require(ReplicatedStorage.Shared.EggEventRules)
local EggEventOrder = require(ReplicatedStorage.Shared.EggEventOrder)
local UI = require(script.Parent.Parent.UI)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local Audio = require(script.Parent.Parent.Audio)
local v = { Enum.KeyCode.DPadUp, Enum.KeyCode.DPadLeft, Enum.KeyCode.DPadDown }
local v2 = {
	Changed = "That timer changed. Try its new skip button.",
	Refilling = "Skips return after the refill",
	TooFar = "Move closer to the dig site",
	Loading = "Loading...",
	Busy = "Please wait...",
	Pending = "Finish your current purchase first",
	Failed = "Please try again",
	RobuxUnavailable = "Purchase unavailable"
}
return {
	attach = function(self, instance)
		local localPlayer = Players.LocalPlayer
		local child = ReplicatedStorage:WaitForChild(EggEventSkipCatalog.RemoteName)
		local mineCycle = ReplicatedStorage:WaitForChild("MineCycle")
		local buttons = {}
		local v3 = {}
		local connections = {}
		local v4 = false
		local v5 = nil
		local v6 = 0
		local flag = false
		self.Active = true
		local label = UI.Panel.label({
			Parent = self,
			Name = "SkipStatus",
			Text = "",
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 1.04),
			Size = UDim2.fromScale(1, 0.16),
			StrokeThickness = 0.06
		})

		local function available()
			local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			local digFrame = instance:GetAttribute("DigFrame")
			local enabled = not flag and self.Enabled

			if not enabled then
				return enabled
			end

			if humanoidRootPart then
				if
					typeof(digFrame) == "CFrame"
					and (humanoidRootPart.Position - digFrame.Position).Magnitude <= EggEventSkipCatalog.MaxDistance
					and localPlayer:GetAttribute("CurrenciesReady") == true
				then
					enabled = not (GuiService.MenuIsOpen or UI.Menu.isAnyOpen() or UserInputService:GetFocusedTextBox())
				else
					enabled = false
				end
			else
				enabled = humanoidRootPart
			end

			return enabled
		end

		local function blocked(serverTimeNow) -- 1 equivalent call inferred from this helper
			return mineCycle:GetAttribute("Resetting") == true
				or (mineCycle:GetAttribute("ResetAt") or 1e999) - EggEventRules.RefillGrace <= serverTimeNow
		end

		local function refresh()
			if flag then
				return
			end

			v3 = EggEventOrder.read(instance)
			local serverTimeNow = workspace:GetServerTimeNow()
			local v7 = available() == true
			local v8 = blocked(serverTimeNow) -- inferred equivalent call

			for k, v9 in buttons do
				local v10 = v3[k]
				local v11 = v10 and EggEventSkipCatalog.Products[v10.EggId]
				local v12 = ProductPrices.get(v11)
				local v13 = v7 and not v4 and not (v5 or v8)

				if v13 then
					if v12 == nil or v10 == nil then
						v13 = false
					else
						v13 = serverTimeNow < v10.SpawnAt
					end
				end

				v9:SetEnabled(v13)
				v9:SetVisible(v13)
			end

			local now = os.clock()

			if v6 <= now then
				label.Text = localPlayer:GetAttribute("PendingEventEgg") and "Paid egg saved — waiting for the mine"
					or v8 and "Skips return after the refill"
					or ""
			end
		end

		local function buy(p)
			if not v4 and not v5 and available() then
				local serverTimeNow = workspace:GetServerTimeNow()

				if
					mineCycle:GetAttribute("Resetting") ~= true
					and not ((mineCycle:GetAttribute("ResetAt") or 1e999) - EggEventRules.RefillGrace <= serverTimeNow)
				then
					local v7 = v3[p]

					if not v7 then
						return
					end

					local product = EggEventSkipCatalog.Products[v7.EggId]

					if not ProductPrices.get(product) then
						return
					end

					local generation = v7.Slot:GetAttribute("Generation")
					local productId = product.ProductId
					v4 = true
					v5 = productId
					refresh()
					task.spawn(function()
						local success, result = pcall(function()
							return child:InvokeServer(v7.Index, v7.EggId, generation)
						end)
						v4 = false
						local v8 = (not success or type(result) ~= "table") and "Failed" or result.Code

						if v8 ~= "Prompted" then
							v5 = nil
						end

						if flag then
							return
						end

						Audio.result(v8)
						local v9 = label
						local text = v2[v8] or ""
						local v10 = os.clock() + 4
						v9.Text = text
						v6 = v10
						refresh()
					end)
				end
			end
		end

		for i = 1, 3 do
			local child2 = self:FindFirstChild("Slot" .. i)
			child2.Position = UDim2.fromScale(0.375, (i - 1) / 3)
			child2.Size = UDim2.fromScale(0.75, 1 / 3)
			local v7 = i
			local button = UI.Button.new({
				Parent = self,
				Name = "Skip" .. i,
				Icon = "",
				Text = "SKIP",
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0.758, (i - 0.5) / 3),
				Size = UDim2.fromScale(0.21, 0.245),
				AspectRatio = 4,
				GamepadKeyCode = v[i],
				Enabled = false,
				Visible = false,
				SelectionOrder = i,
				OnActivated = function()
					buy(v7)
				end
			})
			local refs = button._refs

			for _, v8 in {
				refs.Face,
				refs.Shadow,
				refs.Stud,
				refs.Highlight,
				refs.StateOverlay,
				refs.FocusRing
			} do
				v8.Visible = false
			end

			refs.Label.TextColor3 = Color3.new(0, 0, 0)
			refs.LabelStroke.Enabled = false
			button.Root.Active = true
			buttons[i] = button
			local v8 = i

			local function positionSkip()
				local absoluteSize = child2.AbsoluteSize

				if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
					return
				end

				local v9 = math.min(child2.Size.X.Scale, child2.TextBounds.X / absoluteSize.X * child2.Size.X.Scale)
				local v10 = child2.Position.X.Scale + v9 / 2
				local v11 = (child2.TextBounds.Y - refs.Label.TextBounds.Y) / absoluteSize.Y * child2.Size.Y.Scale
				button.Root.Position = UDim2.fromScale(v10 + 0.008, (v8 - 0.5) / 3 + v11 / 2)
			end

			for _, v9 in { child2, refs.Label } do
				for _, propertyName in { "TextBounds", "AbsoluteSize" } do
					table.insert(connections, v9:GetPropertyChangedSignal(propertyName):Connect(positionSkip))
				end
			end

			positionSkip()
			local v9 = i
			ContextActionService:BindAction("SkipEggEvent" .. i, function(_, p)
				if not buttons[v9].Root.Visible or not available() or GuiService.SelectedObject then
					return Enum.ContextActionResult.Pass
				end

				local currentCamera = workspace.CurrentCamera

				if not currentCamera then
					return Enum.ContextActionResult.Pass
				end

				local _, v10 = currentCamera:WorldToViewportPoint(self.Adornee.Position)

				if not v10 then
					return Enum.ContextActionResult.Pass
				end

				if p == Enum.UserInputState.Begin then
					buttons[v9]:Activate("Gamepad")
				end

				return Enum.ContextActionResult.Sink
			end, false, v[i])
		end

		for k, v7 in buttons do
			v7.Root.NextSelectionUp = buttons[math.max(1, k - 1)].Root
			v7.Root.NextSelectionDown = buttons[math.min(3, k + 1)].Root
		end

		table.insert(connections, MarketplaceService.PromptProductPurchaseFinished:Connect(function(p, p2, p3)
			if p ~= localPlayer.UserId or p2 ~= v5 then
				return
			end

			v5 = nil

			if p3 then
				local v7 = label
				local v8 = os.clock() + 8
				v7.Text = "Preparing your event egg..."
				v6 = v8
			end

			refresh()
		end))
		table.insert(connections, ProductPrices.Changed:Connect(refresh))
		local total = 0
		table.insert(connections, RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total >= 0.2 then
				total = 0
				refresh()
			end
		end))
		self.Destroying:Connect(function()
			flag = true

			for _, connection in connections do
				connection:Disconnect()
			end

			ContextActionService:UnbindAction("SkipEggEvent" .. 1)
			ContextActionService:UnbindAction("SkipEggEvent" .. 2)
			ContextActionService:UnbindAction("SkipEggEvent" .. 3)
		end)
		refresh()
	end
}