local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShovelScrollDiagnostics = ReplicatedStorage.Shared.ShovelScrollDiagnostics
local Config = require(ShovelScrollDiagnostics.Config)
local Detector = require(ShovelScrollDiagnostics.Detector)
local Touch = require(script.Parent.Touch)
local Snapshot = require(script.Parent.Snapshot)
local ProductPrices = require(script.Parent.Parent.ProductPrices)

local function disconnect(connections) -- 4 equivalent calls inferred from this helper
	for _, connection in connections do
		connection:Disconnect()
	end

	table.clear(connections)
end

return {
	new = function(folder, callback)
		local v = Detector.new()
		local v2 = nil
		local v3 = 0
		local v4 = 0
		local total = 0
		local connections = {}
		local connections2 = {}
		local flag = false
		local v5 = false
		local v6 = false
		local v7 = Touch.new(function()
			if folder.Enabled then
				return v2
			end

			return nil
		end)

		local function sample(p, p2) -- 1 equivalent call inferred from this helper
			if flag or v6 or v5 or not (p2 or folder.Enabled or v.Pending) then
				return
			end

			v5 = true
			local v8 = pcall(function()
				local v8 = v:add(Snapshot.read(folder, v2, v3, p, v7, v4))

				if v8 then
					callback(v8)
				end
			end)
			v5 = false

			if not v8 then
				v6 = true
				warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
			end
		end

		local function connect(connections3, object, p) -- 2 equivalent calls inferred from this helper
			table.insert(connections3, object:Connect(p))
		end

		local function attach(scrollingFrame)
			if
				scrollingFrame.Name ~= "ShovelOffers"
				or not scrollingFrame:IsA("ScrollingFrame")
				or scrollingFrame == v2
			then
				return
			end

			disconnect(connections2) -- inferred equivalent call
			local v8 = v3 + 1
			v2 = scrollingFrame
			v3 = v8
			sample(Config.Events.Added)

			for _, propertyName in {
				"AbsoluteCanvasSize",
				"CanvasSize",
				"AutomaticCanvasSize",
				"ScrollingEnabled",
				"ElasticBehavior",
				"ScrollingDirection"
			} do
				table.insert(connections2, scrollingFrame:GetPropertyChangedSignal(propertyName):Connect(function()
					sample(Config.Events.Canvas)
				end))
			end

			table.insert(connections2, scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
				sample(Config.Events.Window)
			end))
			local x = scrollingFrame.CanvasPosition.X
			table.insert(connections2, scrollingFrame:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
				local x2 = scrollingFrame.CanvasPosition.X
				local x3 = scrollingFrame.AbsoluteWindowSize.X

				if math.abs(x2 - x) > math.max(8, x3 * 0.4) then
					sample(Config.Events.Position)
				end

				x = x2
			end))

			local function watchLayout(uiListLayout) -- 1 equivalent call inferred from this helper
				if uiListLayout:IsA("UIListLayout") then
					table.insert(
						connections2,
						uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
							sample(Config.Events.Layout)
						end)
					)
				end
			end

			connect(connections2, scrollingFrame.ChildAdded, watchLayout) -- inferred equivalent call

			for _, child in scrollingFrame:GetChildren() do
				watchLayout(child) -- inferred equivalent call
			end

			table.insert(connections2, scrollingFrame.Destroying:Connect(function()
				if v2 ~= scrollingFrame then
					return
				end

				sample(Config.Events.Removing)

				if v2 == scrollingFrame then
					v2 = nil
				end

				disconnect(connections2) -- inferred equivalent call
			end))
		end

		connect(connections, folder.DescendantAdded, attach) -- inferred equivalent call
		table.insert(connections, folder:GetPropertyChangedSignal("Enabled"):Connect(function()
			sample(Config.Events.Enabled, true) -- inferred equivalent call
		end))
		table.insert(connections, GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(function()
			local selection = Config.Events.Selection

			if not (flag or v6 or v5) then
				if not (folder.Enabled or v.Pending) then
					return
				end

				v5 = true
				local v8 = pcall(function()
					local v8 = v:add(Snapshot.read(folder, v2, v3, selection, v7, v4))

					if v8 then
						callback(v8)
					end
				end)
				v5 = false

				if not v8 then
					v6 = true
					warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
				end
			end
		end))
		table.insert(connections, UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
			local input = Config.Events.Input

			if not (flag or v6 or v5) then
				if not (folder.Enabled or v.Pending) then
					return
				end

				v5 = true
				local v8 = pcall(function()
					local v8 = v:add(Snapshot.read(folder, v2, v3, input, v7, v4))

					if v8 then
						callback(v8)
					end
				end)
				v5 = false

				if not v8 then
					v6 = true
					warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
				end
			end
		end))
		local localPlayer = Players.LocalPlayer
		table.insert(connections, localPlayer:GetAttributeChangedSignal("Cash"):Connect(function()
			local cash = Config.Events.Cash

			if not (flag or v6 or v5) then
				if not (folder.Enabled or v.Pending) then
					return
				end

				v5 = true
				local v8 = pcall(function()
					local v8 = v:add(Snapshot.read(folder, v2, v3, cash, v7, v4))

					if v8 then
						callback(v8)
					end
				end)
				v5 = false

				if not v8 then
					v6 = true
					warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
				end
			end
		end))
		table.insert(connections, localPlayer:GetAttributeChangedSignal("ShovelInventoryRevision"):Connect(function()
			local inventory = Config.Events.Inventory

			if not (flag or v6 or v5) then
				if not (folder.Enabled or v.Pending) then
					return
				end

				v5 = true
				local v8 = pcall(function()
					local v8 = v:add(Snapshot.read(folder, v2, v3, inventory, v7, v4))

					if v8 then
						callback(v8)
					end
				end)
				v5 = false

				if not v8 then
					v6 = true
					warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
				end
			end
		end))
		table.insert(connections, ProductPrices.Changed:Connect(function()
			local prices = Config.Events.Prices

			if not (flag or v6 or v5) then
				if not (folder.Enabled or v.Pending) then
					return
				end

				v5 = true
				local v8 = pcall(function()
					local v8 = v:add(Snapshot.read(folder, v2, v3, prices, v7, v4))

					if v8 then
						callback(v8)
					end
				end)
				v5 = false

				if not v8 then
					v6 = true
					warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
				end
			end
		end))
		table.insert(connections, RunService.Heartbeat:Connect(function(dt)
			v4 = dt
			total += dt

			if total >= Config.Interval then
				total = 0
				local sample2 = Config.Events.Sample

				if not (flag or v6 or v5) then
					if not (folder.Enabled or v.Pending) then
						return
					end

					v5 = true
					local v8 = pcall(function()
						local v8 = v:add(Snapshot.read(folder, v2, v3, sample2, v7, v4))

						if v8 then
							callback(v8)
						end
					end)
					v5 = false

					if not v8 then
						v6 = true
						warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
					end
				end
			end
		end))

		for _, descendant in folder:GetDescendants() do
			attach(descendant)
		end

		return {
			mark = function(_, p)
				local v8 = Config.Events[p] or Config.Events.Sample

				if not (flag or v6 or v5) then
					if not (folder.Enabled or v.Pending) then
						return
					end

					v5 = true
					local v9 = pcall(function()
						local v9 = v:add(Snapshot.read(folder, v2, v3, v8, v7, v4))

						if v9 then
							callback(v9)
						end
					end)
					v5 = false

					if not v9 then
						v6 = true
						warn("TEMP_SHOVEL_SCROLL_DIAGNOSTICS recorder stopped after an internal failure")
					end
				end
			end,
			Stop = function()
				if flag then
					return
				end

				flag = true
				v7:Stop()
				disconnect(connections) -- inferred equivalent call
				disconnect(connections2) -- inferred equivalent call
			end
		}
	end
}