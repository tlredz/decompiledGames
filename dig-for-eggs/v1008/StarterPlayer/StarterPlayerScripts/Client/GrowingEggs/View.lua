local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage.Shared
local GrowingEggsConfig = require(Shared.GrowingEggsConfig)
local Style = require(script.Parent.Parent.UI.SidePanels.Style)
local List = require(script.Parent.Parent.UI.SidePanels.List)
local ProductPrices = require(script.Parent.Parent.ProductPrices)
local Row = require(script.Parent.Row)
return {
	new = function(data, callback)
		local v = {
			Eggs = {},
			Signature = "",
			Credits = 0,
			Grow = Style.button({
				Parent = data.Header,
				Name = "GrowAll",
				Text = "Grow all",
				Tone = "Gold",
				Position = UDim2.fromScale(0.79, 0.5),
				Size = UDim2.fromScale(0.39, 0.79),
				UseAspectRatio = false,
				ZIndex = 25,
				GamepadKeyCode = Enum.KeyCode.ButtonY,
				OnActivated = function()
					callback("GrowAll")
				end
			}, "Gold")
		}
		v.List = List.new(data.Body, function(p, p2)
			return Row.new(p, p2, function(p3)
				callback("Hatch", p3)
			end)
		end, function(object, p)
			object:SetEgg(p)
		end)
		v.Empty = Style.label({
			Parent = data.Body,
			Text = "Plant eggs on your plot\nto watch them grow here!",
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
		v.OpenAll = Style.button({
			Parent = data.Footer,
			Name = "OpenAll",
			Text = "Open All",
			Tone = "Green",
			Position = UDim2.fromScale(0.71, 0.5),
			Size = UDim2.fromScale(0.58, 0.9),
			UseAspectRatio = false,
			ZIndex = 25,
			GamepadKeyCode = Enum.KeyCode.ButtonX,
			OnActivated = function()
				callback("HatchAll")
			end
		}, "Green")

		function v:Tick(p)
			local serverTimeNow = workspace:GetServerTimeNow()
			local count = 0
			local count2 = 0

			for _, egg in self.Eggs do
				if egg.Hatching then
					continue
				end

				if egg.ReadyAt <= serverTimeNow then
					count += 1
				else
					count2 += 1
				end
			end

			for _, row in self.List.Rows do
				row:Update(serverTimeNow, p or self.OpeningAll)
			end

			local v2 = ProductPrices.get(self.Product)
			self.Grow:SetEnabled(count2 > 0 and not p and (self.Credits > 0 or v2 ~= nil))
			self.OpenAll:SetEnabled(count > 0 and not (p or self.OpeningAll))
			return count
		end

		function v:Update(data2, p, value, p2)
			self.Product = GrowingEggsConfig.find(data2.GrowAllProductId)
			self.OpeningAll = data2.OpeningAll == true
			local credits = data2.Credits or 0
			self.Eggs = {}
			self.Credits = credits

			for _, v2 in data2.Eggs or {} do
				if not (v2.Hatching or p2 and p2[v2.Id]) then
					table.insert(self.Eggs, v2)
				end
			end

			local v2 = {}

			for _, egg in self.Eggs do
				table.insert(v2, egg.Id .. ":" .. egg.ReadyAt .. ":" .. egg.Duration .. ":" .. tostring(egg.Hatching))
			end

			local joined = table.concat(v2, "|")

			if joined ~= self.Signature then
				self.Signature = joined
				self.List:Set(self.Eggs)
			end

			self.Empty.Visible = #(data2.Eggs or {}) == 0
			self.Status.Text = value or ""
			self:Tick(p)
		end

		return v
	end
}