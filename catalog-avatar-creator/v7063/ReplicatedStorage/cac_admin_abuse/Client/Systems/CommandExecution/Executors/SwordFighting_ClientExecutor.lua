local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/T")
local SwordFightingClientExecutor = {}
SwordFightingClientExecutor.PayloadType = module.interface({})

function SwordFightingClientExecutor.Start(_)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, true)
end

function SwordFightingClientExecutor.Stop(_)
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
end

return SwordFightingClientExecutor