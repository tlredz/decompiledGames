local parentModule = require(script.Parent)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Registry = require(ReplicatedStorage.Content.Marketplace.Gamepass.Registry)
local v = Registry:Get("Run Faster")

local function scaleToWalkSpeed(p) -- 1 equivalent call inferred from this helper
	local v2 = (p - 0.5) * 30 + 15
	return math.floor(v2) == v2 and v2 or math.ceil(v2 * 2) / 2
end

return parentModule.new({
	Id = script.Name,
	DisplayName = "Run Fast Setting",
	Deprecated = true,
	Layout = 4,
	Metadata = { Percentage = 50 },
	OnLoad = function(_, instance, p: number)
		local TransactionService = require(ServerScriptService.Services.TransactionService)

		if not TransactionService:PlayerOwnsGamepass(instance, v.GamepassId) then
			return
		end

		instance:SetAttribute("RunSpeed", scaleToWalkSpeed(p)) -- inferred equivalent call
	end,
	Type = parentModule.Type.Slider
})