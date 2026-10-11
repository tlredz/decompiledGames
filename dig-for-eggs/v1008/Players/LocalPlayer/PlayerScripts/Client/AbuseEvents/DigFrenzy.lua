local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AbuseEventConfig = require(ReplicatedStorage.Shared.AbuseEventConfig)
local Giant = require(script.Parent.Parent.LiveAdmin.Giant)
local Smash = require(script.Parent.Smash)
local DigFrenzyEffects = require(script.Parent.DigFrenzyEffects)
local DigFrenzy = {}

function DigFrenzy.create(data, data2)
	local folder = Instance.new("Folder")
	local folder2 = data2.Folder
	folder.Name = "LiveDigFrenzy"
	folder.Parent = folder2
	local v = { Folder = folder, Giant = data2.Giant }
	local v2 = data.startTime + AbuseEventConfig.Events.DigFrenzy.SlamSeconds

	local function step()
		if v.Destroyed then
			return
		end

		local serverTimeNow = workspace:GetServerTimeNow()

		if data.endTime <= serverTimeNow or not folder.Parent or data2.Giant.Destroyed or data2.Giant.Sinking then
			DigFrenzy.destroy(v)
			return
		end

		if serverTimeNow < data.startTime then
			return
		end

		if v2 <= serverTimeNow and not v.Impacted then
			v.Impacted = true

			if serverTimeNow - v2 < 0.8 then
				v.Ground = DigFrenzyEffects.create(folder, data2.GroundPosition, data2.MaxRadius, data.seed)
			end
		end

		if v.Ground and not DigFrenzyEffects.step(v.Ground, serverTimeNow - v2) then
			v.Ground = nil
			folder:ClearAllChildren()
		end
	end

	v.Connection = RunService.RenderStepped:Connect(step)
	step()

	if not v.Destroyed then
		Smash.play(v, data2.Giant, data.startTime)
	end

	return v
end

function DigFrenzy:destroy()
	if not self or self.Destroyed then
		return
	end

	self.Destroyed = true

	if self.Connection then
		self.Connection:Disconnect()
	end

	Giant.restHammer(self.Giant)
	self.Folder:Destroy()
end

return DigFrenzy