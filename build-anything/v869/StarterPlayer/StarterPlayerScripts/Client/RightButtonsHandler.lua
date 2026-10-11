local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local hud = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD", 20)
local container = hud:WaitForChild("TimeRewards", 20):WaitForChild("Container", 20)
local starterPack = hud:WaitForChild("StarterPack", 20)
local timerLabel = starterPack:WaitForChild("TimerLabel", 20)
local imageLabel = starterPack:WaitForChild("ImageLabel", 20)
local Events = ReplicatedStorage:WaitForChild("Events")
local TimeReward = Events:WaitForChild("TimeReward")
local RequestGamepass = Events:WaitForChild("RequestGamepass")
local v = {
	One = { 300, "StoneBlockPack" },
	Two = { 600, "LogBlockPack" },
	Three = { 900, "WoodBlockPack" },
	Four = { 1800, "FenceGateBlockPack" },
	Five = { 2700, "FenceBlockPack" },
	Six = { 4800, "GlassBlockPack" },
	Seven = { 6000, "DoorBlockPack" }
}
local v2 = {
	GlassBlockPack = { Image = "rbxassetid://112084720005079" },
	RainbowBlockPack = { Image = "rbxassetid://138598849364687" },
	DoorBlockPack = { Image = "rbxassetid://117606699299313" }
}

local function formatTime(p) -- 1 equivalent call inferred from this helper
	local v3 = math.floor(p / 60)
	local v4 = p % 60
	return string.format("%d:%02d", v3, v4)
end

local function updateTimeRewardLabels(value, playerValues)
	for childName, v3 in pairs(v) do
		local v4 = v3[1]
		local v5 = v3[2]
		local child = container:FindFirstChild(childName)

		if not child then
			continue
		end

		local claim = child:FindFirstChild("Claim")

		if not claim then
			continue
		end

		local textLabel = claim:FindFirstChildWhichIsA("TextLabel")

		if not textLabel then
			continue
		end

		if playerValues:FindFirstChild(v5) then
			textLabel.Text = "Claimed!"
		else
			local v6 = v4 - value

			if v6 <= 0 then
				textLabel.Text = "Claim!"
			else
				textLabel.Text = formatTime(v6) -- inferred equivalent call
			end
		end
	end
end

return {
	Init = function()
		local playerValues = LocalPlayer:WaitForChild("PlayerValues", 20)
		local seconds = playerValues:WaitForChild("Seconds", 20)
		task.spawn(function()
			seconds:GetPropertyChangedSignal("Value"):Connect(function()
				updateTimeRewardLabels(seconds.Value, playerValues)
			end)
			playerValues.ChildAdded:Connect(function()
				updateTimeRewardLabels(seconds.Value, playerValues)
			end)

			for childName, v3 in pairs(v) do
				local v4 = v3[1]
				local v5 = v3[2]
				local child = container:FindFirstChild(childName)

				if not child then
					continue
				end

				local claim = child:FindFirstChild("Claim")

				if not (claim and claim:FindFirstChildWhichIsA("TextLabel")) then
					continue
				end

				local v6 = childName
				claim.MouseButton1Click:Connect(function()
					if v4 <= seconds.Value and not playerValues:FindFirstChild(v5) then
						TimeReward:FireServer(v6)
					elseif seconds.Value < v4 then
						RequestGamepass:FireServer("UnlockAll")
					end
				end)
			end
		end)
		task.spawn(function()
			local playerValues2 = LocalPlayer:WaitForChild("PlayerValues", 20)
			local v3 = starterPack

			local function getUnownedPacks()
				local childNames = {}

				for childName, _ in pairs(v2) do
					if not playerValues2:FindFirstChild(childName) then
						table.insert(childNames, childName)
					end
				end

				return childNames
			end

			local function pickRandomPack()
				local unownedPacks = getUnownedPacks()

				if #unownedPacks == 0 then
					v3.Visible = false
					return nil
				end

				local unownedPack = unownedPacks[math.random(1, #unownedPacks)]
				imageLabel.Image = v2[unownedPack].Image
				v3:SetAttribute("GamepassName", unownedPack)
				v3.Visible = true
				return unownedPack
			end

			local unownedPacks = getUnownedPacks()
			local v4

			if #unownedPacks == 0 then
				v3.Visible = false
			else
				v4 = unownedPacks[math.random(1, #unownedPacks)]
				imageLabel.Image = v2[v4].Image
				v3:SetAttribute("GamepassName", v4)
				v3.Visible = true
			end

			if not v4 then
				return
			end

			repeat
				local v5 = 300

				while v5 > 0 do
					timerLabel.Text = string.format("%d:%02d", math.floor(v5 / 60), v5 % 60)
					task.wait(1)
					v5 -= 1
				end

				local unownedPacks2 = getUnownedPacks()
				local v6

				if #unownedPacks2 == 0 then
					v3.Visible = false
				else
					v6 = unownedPacks2[math.random(1, #unownedPacks2)]
					imageLabel.Image = v2[v6].Image
					v3:SetAttribute("GamepassName", v6)
					v3.Visible = true
				end
			until not v6
		end)
	end
}