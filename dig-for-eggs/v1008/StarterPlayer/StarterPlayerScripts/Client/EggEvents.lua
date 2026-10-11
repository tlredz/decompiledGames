local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local View = require(script.View)
local Audio = require(script.Parent.Audio)
local EggEventOrder = require(ReplicatedStorage.Shared.EggEventOrder)
local Skips = require(script.Skips)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local eggEvents = ReplicatedStorage:WaitForChild("EggEvents")
		local active = eggEvents:WaitForChild("Active")
		local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
		local folder = Instance.new("Folder")
		local workspace2 = workspace
		folder.Name = "EggEventAnchors"
		folder.Parent = workspace2
		local v = {}
		local v2 = nil
		local total = 0

		local function remove(k) -- 1 equivalent call inferred from this helper
			local v3 = v[k]

			if not v3 then
				return
			end

			v3.gui:Destroy()
			v3.part:Destroy()
			v[k] = nil
		end

		local childRemovedConnection = active.ChildRemoved:Connect(remove)
		local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.1 then
				return
			end

			total = 0
			local serverTimeNow = workspace:GetServerTimeNow()
			local digFrame = eggEvents:GetAttribute("DigFrame")

			if not v2 and typeof(digFrame) == "CFrame" then
				v2 = View.timers(folder, digFrame, playerGui)
				Skips.attach(v2, eggEvents)
			end

			if v2 then
				View.timerVisibility(v2, digFrame)
				local v3 = EggEventOrder.read(eggEvents)

				for i = 1, 3 do
					local v4 = v3[i]
					local child = v2:FindFirstChild("Slot" .. i)

					if v4 then
						View.countdown(child, v4.EggId, (math.max(0, (math.ceil(v4.SpawnAt - serverTimeNow)))))
					else
						child.Text = ""
					end
				end
			end

			local character = Players.LocalPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local position = humanoidRootPart and humanoidRootPart.Position
			local currentCamera = workspace.CurrentCamera
			local v3 = position or currentCamera and currentCamera.CFrame.Position
			local v4 = {}

			for _, child in active:GetChildren() do
				local v5 = serverTimeNow - (child:GetAttribute("SpawnedAt") or -1e999)
				local marker = v[child]

				if not marker then
					marker = View.marker(folder, child, playerGui)

					if not marker then
						continue
					end

					v[child] = marker

					if v5 >= 0 and v5 < 2 then
						Audio.rarity(marker.rarity)
					end
				end

				View.pulse(marker, v5)
				View.distance(marker, position)
				local distance = not v3 and 0 or (marker.part.Position - v3).Magnitude
				local v6 = v4[marker.rarity]

				if not v6 or distance < v6.distance then
					v4[marker.rarity] = { marker = marker, distance = distance }
				end
			end

			for _, v5 in v do
				local v6 = v4[v5.rarity]
				local gui = v5.gui
				gui.Enabled = v6 ~= nil and v6.marker == v5
			end
		end)
		folder.Destroying:Connect(function()
			heartbeatConnection:Disconnect()
			childRemovedConnection:Disconnect()

			if v2 then
				v2:Destroy()
			end

			for k in v do
				remove(k) -- inferred equivalent call
			end
		end)
	end
}