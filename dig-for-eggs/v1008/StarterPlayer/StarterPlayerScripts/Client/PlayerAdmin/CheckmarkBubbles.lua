local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Shared = ReplicatedStorage.Shared
local CheckmarkContestConfig = require(Shared.CheckmarkContestConfig)
local LiveAdminConfig = require(Shared.LiveAdminConfig)
local AdminAbuseEligibility = require(Shared.AdminAbuseEligibility)
local CheckmarkVisual = require(script.Parent.CheckmarkVisual)
local Reward = require(script.Parent.Parent.Progression.Reward)
return {
	start = function(instance)
		local localPlayer = Players.LocalPlayer
		local folder = Instance.new("Folder")
		local workspace2 = workspace
		folder.Name = "CheckmarkContestVisuals"
		folder.Parent = workspace2
		local v = {}
		local total = 0
		local v2 = nil
		instance:WaitForChild(CheckmarkContestConfig.RewardRemoteName).OnClientEvent:Connect(function(p, p2)
			if
				localPlayer:GetAttribute(CheckmarkContestConfig.RoundAttribute) ~= p
				or not AdminAbuseEligibility.allowed(localPlayer)
			then
				return
			end

			CheckmarkVisual.pop(folder, p2)
			Reward.play(localPlayer, 1, {
				Name = "CheckmarkReward",
				Icon = LiveAdminConfig.VerifiedBadgeImage,
				Color = Color3.fromRGB(107, 220, 255),
				Cue = "EggPickup"
			})
		end)
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 1 / 30 then
				return
			end

			total = 0
			local attribute

			if AdminAbuseEligibility.allowed(localPlayer) then
				attribute = localPlayer:GetAttribute(CheckmarkContestConfig.RoundAttribute)
			end

			local child

			if attribute then
				child = workspace:FindFirstChild(CheckmarkContestConfig.FolderName)
			end

			if child and child:GetAttribute(CheckmarkContestConfig.RoundAttribute) ~= attribute then
				child = nil
			end

			if v2 ~= attribute then
				folder:ClearAllChildren()
				table.clear(v)
				v2 = attribute
			end

			for k, v3 in v do
				if not (not child or k.Parent ~= child) then
					continue
				end

				v3:Destroy()
				v[k] = nil
			end

			if not child then
				return
			end

			local serverTimeNow = workspace:GetServerTimeNow()

			for _, part in child:GetChildren() do
				if not part:IsA("BasePart") then
					continue
				end

				local v3 = v[part]

				if not v3 then
					v3 = CheckmarkVisual.create(folder, part.Position)
					v[part] = v3
				end

				v3.Position = part.Position + Vector3.new(0, math.sin(serverTimeNow * 2.4 + part.Position.X) * 0.3, 0)
			end
		end)
	end
}