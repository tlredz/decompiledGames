local v = { [7828250275] = "Staging", [5203828273] = "Production", [7728523111] = "Staging" }
local Place = { This = game.PlaceId, ExperienceType = v[game.GameId] }
local v2 = v[game.GameId]

if not v2 then
	warn("Failed to find experience type for id: ", game.GameId)
	return Place
end

for k, v3 in ({
	Production = {
		Classic = 110125451314286,
		Regular = 15101393044,
		Freeplay = 17481176031,
		QuickPlay = 134615726608029,
		VIP = 15642262165,
		Pro = 15642275269,
		Master = 89606894431558,
		Event = 123319722447199,
		StyleShowdownLobby = 127076465038391,
		StyleShowdownGame = 93577264377184,
		Rooms = 124926923981145,
		MainTesting = 100281385700068,
		LinaEventLobby = 123319722447199,
		LGQNA = 105764668548382,
		HalloweenLobby = 134934496342792,
		WinterLobby = 75162152842511,
		ValentinesLobby = 102776598174583,
		KatseyeLobby = 138426716467368
	},
	Staging = {
		Classic = 83336745883953,
		Regular = 91732685148261,
		Freeplay = 138937299583930,
		Pro = 86785278433458,
		StyleShowdownLobby = 122061917549078,
		StyleShowdownGame = 106153673498996,
		Event = 110326291691920,
		LinaEventLobby = 110326291691920,
		LGQNA = 128997103569769,
		HalloweenLobby = 76735507908705,
		WinterLobby = 115514530661406,
		ValentinesLobby = 112197960443524,
		KatseyeLobby = 133473789244762
	}
})[v2] do
	Place[k] = v3
end

return Place