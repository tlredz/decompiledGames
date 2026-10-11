local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
require("@Shared/Types")
local module2 = require("@SFXManager")
local JunkBotClientExecutor = {}
JunkBotClientExecutor.PayloadType = module.strictInterface({ ExecutorId = module.number })

function JunkBotClientExecutor.Start(p)
	local sound = module2:CreateSound("JunkBotsAmbient")

	if sound then
		sound.Looped = true
		sound:Play()
		p.Janitor:Add(sound, "Destroy")
	end
end

function JunkBotClientExecutor.Stop(_) end

return JunkBotClientExecutor