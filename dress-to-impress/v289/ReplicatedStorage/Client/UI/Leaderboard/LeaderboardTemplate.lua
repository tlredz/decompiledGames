local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Client = ReplicatedStorage.Client
local ui = ReplicatedStorage.Assets.UI
local Controllers = Client.Controllers
local InterfaceController = require(Controllers.InterfaceController)
local Fusion = require(Packages.Fusion)
local Hydrate = Fusion.Hydrate
local template = ui.Templates.Leaderboard.Template

local function LeaderboardTemplate(data)
	local clone = template:Clone()
	local text = InterfaceController:BindToPlayerName(data.userId)
	Hydrate(clone.Placement.PlacementNumber)({ Text = tostring(data.placement) })
	Hydrate(clone.Amount)({
		Text = tostring((math.round(data.value)))
	})
	Hydrate(clone.Icon)({ Image = data.icon })
	Hydrate(clone.PlayerName)({ Text = text })
	return clone
end

return LeaderboardTemplate