local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local PlotUpgradeConfig = require(Shared.PlotUpgradeConfig)
local FormatNumber = require(Shared.FormatNumber)
local Style = require(script.Parent.Parent.UI.SidePanels.Style)
local List = require(script.Parent.Parent.UI.SidePanels.List)
local Row = require(script.Parent.Row)
return {
	new = function(data, callback)
		local v = {
			Data = { Pets = {}, Page = 1 },
			Busy = false,
			Level = 1
		}
		data.Title.Size = UDim2.fromScale(0.44, 0.76)
		v.Upgrade = Style.button({
			Parent = data.Header,
			Name = "AddEquip",
			Text = "+1 EQUIP",
			Tone = "Red",
			Position = UDim2.fromScale(0.74, 0.5),
			Size = UDim2.fromScale(0.49, 0.79),
			UseAspectRatio = false,
			ZIndex = 25,
			GamepadKeyCode = Enum.KeyCode.ButtonX,
			OnActivated = function()
				callback("Upgrade", v.Level)
			end
		}, "Red")

		local function updateUpgradeColor() -- 1 equivalent call inferred from this helper
			local offer = PlotUpgradeConfig.offer(v.Level)
			local v2 = offer and (Players.LocalPlayer:GetAttribute("Cash") or 0) >= offer.CashCost
			Style.setButtonPalette(v.Upgrade, v2 and "Green" or "Red")
		end

		v.List = List.new(data.Body, function(p, p2)
			local v2 = Row.new(p, p2, callback)
			v2.Toggle:SetEnabled(not v.Busy)
			return v2
		end, function(object, p)
			object:Update(p)
		end)
		v.Empty = Style.label({
			Parent = data.Body,
			Text = "Hatch your first egg\nto collect a pet!",
			Position = UDim2.fromScale(0.06, 0.2),
			Size = UDim2.fromScale(0.88, 0.4),
			ZIndex = 30
		})
		v.Status = Style.label({
			Parent = data.Root,
			Position = UDim2.fromScale(0.04, 0.82),
			Size = UDim2.fromScale(0.92, 0.057),
			ZIndex = 30
		})
		v.Best = Style.button({
			Parent = data.Footer,
			Name = "EquipBest",
			Text = "Equip Best",
			Tone = "Green",
			Position = UDim2.fromScale(0.71, 0.5),
			Size = UDim2.fromScale(0.58, 0.9),
			UseAspectRatio = false,
			ZIndex = 25,
			GamepadKeyCode = Enum.KeyCode.ButtonY,
			OnActivated = function()
				callback("EquipBest")
			end
		}, "Green")
		v.Previous = Style.button({
			Parent = data.Footer,
			Name = "Previous",
			Text = "<",
			Tone = "Gold",
			Position = UDim2.fromScale(0.05, 0.5),
			Size = UDim2.fromScale(0.1, 0.72),
			UseAspectRatio = false,
			ZIndex = 25,
			OnActivated = function()
				callback("Snapshot", nil, (v.Data.Page or 1) - 1)
			end
		}, "Gold")
		v.Page = Style.label({
			Parent = data.Footer,
			Position = UDim2.fromScale(0.105, 0.2),
			Size = UDim2.fromScale(0.16, 0.6),
			ZIndex = 25
		})
		v.Next = Style.button({
			Parent = data.Footer,
			Name = "Next",
			Text = ">",
			Tone = "Gold",
			Position = UDim2.fromScale(0.32, 0.5),
			Size = UDim2.fromScale(0.1, 0.72),
			UseAspectRatio = false,
			ZIndex = 25,
			OnActivated = function()
				callback("Snapshot", nil, (v.Data.Page or 1) + 1)
			end
		}, "Gold")

		function v:SetBusy(busy)
			self.Busy = busy

			for _, row in self.List.Rows do
				row.Toggle:SetEnabled(not busy)
			end

			self.Upgrade:SetEnabled(not busy and PlotUpgradeConfig.offer(self.Level) ~= nil)
			self.Best:SetEnabled(not busy and (self.Data.Count or 0) > 0)
			self.Previous:SetEnabled(not busy and (self.Data.Page or 1) > 1)
			self.Next:SetEnabled(not busy and (self.Data.Page or 1) < (self.Data.Pages or 1))
		end

		function v:Update(data2, p, value, p2)
			local v2 = p2 or self.List:SelectedId()
			local v3 = (self.Data.Page or 1) ~= (data2.Page or 1)
			self.Data = data2
			self.Level = PlotUpgradeConfig.level(Players.LocalPlayer:GetAttribute("PlotLevel"))
			local offer = PlotUpgradeConfig.offer(self.Level)
			data.Title.Text = `{data2.Equipped or 0}/{data2.Capacity or PlotUpgradeConfig.capacity(self.Level)} Active`
			self.Upgrade:SetText(not offer and "MAX EQUIPPED" or "+1 EQUIP [$" .. FormatNumber(offer.CashCost) .. "]")
			updateUpgradeColor() -- inferred equivalent call
			self.List:Set(data2.Pets or {}, v3)
			self.Empty.Visible = #(data2.Pets or {}) == 0
			self.Page.Text = `{data2.Page or 1}/{data2.Pages or 1}`
			local visible = (data2.Pages or 1) > 1
			self.Previous:SetVisible(visible)
			self.Next:SetVisible(visible)
			self.Page.Visible = visible
			self.Status.Text = value or ""
			self:SetBusy(p)
			local v4 = self.List:Find(v2)
			local v5

			if v4 then
				v5 = v4.Toggle.Root
			else
				v5 = self.Best.Root
			end

			data:Select(v5)
		end

		local cashChangedConnection = Players.LocalPlayer:GetAttributeChangedSignal("Cash"):Connect(updateUpgradeColor)
		data.Root.Destroying:Connect(function()
			cashChangedConnection:Disconnect()
		end)
		return v
	end
}