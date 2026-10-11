local Shared = script.Shared
local RunContext = require(Shared.RunContext)
local LogService = game:GetService("LogService")

if not pcall(function()
	LogService:Info("LOADING RELICSXYZ MODULE...")
end) then
	warn("LOADING RELICSXYZ MODULE")
end

for _, child in script.Shared:GetChildren() do
	local v = child
	xpcall(require, function(p)
		warn(`Error loading module {v.Name}: {p} {debug.traceback()}`)
	end, child)
end

local RelicsPlayer

if RunContext.IsClient or RunContext.IsEdit then
	RelicsPlayer = require(script.RelicsPlayer)
else
	RelicsPlayer = table.freeze({
		new = function(_)
			error("RelicsPlayer cannot be created on the server.")
		end
	})
end

return table.freeze({
	Auras = require(Shared.Auras),
	Emotes = require(Shared.Emotes),
	Boombox = require(Shared.Boombox),
	Bundles = require(Shared.Bundles),
	Settings = require(Shared.Settings),
	Favorites = require(Shared.Favorites),
	MusicData = require(Shared.MusicData),
	Ownership = require(Shared.Ownership),
	GamePasses = require(Shared.GamePasses),
	Marketplace = require(Shared.Marketplace),
	RelicsPlayer = RelicsPlayer
})