local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContextActionService = game:GetService("ContextActionService")
local RunService = game:GetService("RunService")
local GearStockConfig = require(ReplicatedStorage.Shared.GearStockConfig)
local UnfathomableEggConfig = require(ReplicatedStorage.Shared.UnfathomableEggConfig)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local UI = require(script.Parent.Parent.UI)
return {
	create = function(p, instance, data, callback, callback2, callback3, instance2)
		p.Title.Size = UDim2.fromScale(0.245, 0.64)
		local frame = Instance.new("Frame")
		local udim = UDim2.fromScale(0.53, 1)
		frame.Name = "RestockHeader"
		frame.BackgroundTransparency = 1
		frame.Size = udim
		local udim2 = UDim2.fromScale(0.37, 0)
		local parent = p.Title.Parent
		frame.Position = udim2
		frame.ZIndex = 11
		frame.Parent = parent
		local label = UI.Panel.label({
			Parent = frame,
			Text = "...",
			Position = UDim2.fromScale(0.17, 0.23),
			Size = UDim2.fromScale(0.4, 0.54),
			TextXAlignment = Enum.TextXAlignment.Center,
			StrokeThickness = 0.055,
			ZIndex = 16
		})
		local button = UI.Button.new({
			Parent = frame,
			Name = "Restock",
			Text = "RESTOCK",
			Tone = "Gold",
			GamepadKeyCode = Enum.KeyCode.ButtonY,
			Position = UDim2.fromScale(0.82, 0.5),
			Size = UDim2.fromScale(0.36, 0.68),
			UseAspectRatio = false,
			ZIndex = 17
		})
		UI.HudButtons.applyBorderStyle(button)
		button.Activated:Connect(function()
			callback2(button)
		end)
		local total = 0
		local v = 0

		local function update()
			if not callback() then
				return
			end

			local stock = data.Snapshot.Stock
			local v2 = stock and math.max(0, (math.ceil(stock.NextRestock - workspace:GetServerTimeNow())))
			label.Text = not v2 and "..." or string.format("%dm %02ds", math.floor(v2 / 60), v2 % 60)
			local v3 = ProductPrices.get(GearStockConfig.Product)
			local v4 = instance:GetAttribute(UnfathomableEggConfig.AllowedAttribute) == true
			button:SetText(v4 and "RESTOCK" or "UNAVAILABLE")

			if v4 then
				if v3 == nil or stock == nil then
					v4 = false
				else
					v4 = not (data.Busy or instance:GetAttribute("ProductPurchaseOpen"))
				end
			end

			button:SetEnabled(v4)

			if data.RestockError and os.clock() < (data.RestockErrorUntil or 0) then
				button:SetText(data.RestockError)
			end

			if not stock or v2 == 0 then
				local now = os.clock()

				if v <= now and not data.Busy then
					v = os.clock() + 2
					task.spawn(callback3)
				end
			end
		end

		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.25 then
				return
			end

			total = 0
			update()
		end)
		ContextActionService:BindActionAtPriority("GearShopRestock", function(_, p2)
			if not callback() then
				return Enum.ContextActionResult.Pass
			end

			if p2 == Enum.UserInputState.Begin then
				button:Activate("Gamepad")
			end

			return Enum.ContextActionResult.Sink
		end, false, 3100, Enum.KeyCode.ButtonY)
		frame.Destroying:Connect(function()
			heartbeatConnection:Disconnect()
			ContextActionService:UnbindAction("GearShopRestock")
		end)
		instance2.Destroying:Connect(function()
			frame:Destroy()
		end)
		update()
		return button
	end
}