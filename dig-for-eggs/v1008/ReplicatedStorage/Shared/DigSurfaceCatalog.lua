local v = {
	Starlith = {
		ColorMap = "rbxassetid://6794155353",
		TileSize = 6,
		Transparency = 0.65,
		Tint = { 137, 171, 255 }
	},
	Meteorstone = {
		ColorMap = "rbxassetid://6794187004",
		TileSize = 6,
		Transparency = 0.68,
		Tint = { 192, 155, 255 }
	},
	Starcore = {
		ColorMap = "rbxassetid://6794101632",
		TileSize = 4,
		Transparency = 0.72,
		Tint = { 192, 235, 255 }
	},
	Sand = { Material = "Sand" },
	Clay = {
		ColorMap = "rbxassetid://6126349756",
		TileSize = 16,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	["Soft Rock"] = {
		ColorMap = "rbxassetid://6794119868",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Limestone = {
		ColorMap = "rbxassetid://6794198295",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Granite = {
		ColorMap = "rbxassetid://6794130566",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Slate = {
		ColorMap = "rbxassetid://5975770212",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 108, 108, 108 }
	},
	Basalt = {
		ColorMap = "rbxassetid://6794121248",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Obsidian = {
		ColorMap = "rbxassetid://6794183895",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Emberstone = {
		ColorMap = "rbxassetid://411269072",
		TileSize = 10,
		Transparency = 0,
		Tint = { 255, 255, 255 }
	},
	Astralstone = {
		ColorMap = "rbxassetid://6794155353",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Voidstone = {
		ColorMap = "rbxassetid://6794187004",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Eternalstone = {
		ColorMap = "rbxassetid://6794153626",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Divinestone = {
		ColorMap = "rbxassetid://6794101632",
		TileSize = 4,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Deepstone = {
		ColorMap = "rbxassetid://6794148037",
		TileSize = 6,
		Transparency = 0.9,
		Tint = { 255, 255, 255 }
	},
	Godstone = {
		ColorMap = "rbxassetid://6794155353",
		TileSize = 6,
		Transparency = 0.85,
		Tint = { 170, 242, 255 }
	},
	Genesisstone = {
		ColorMap = "rbxassetid://6794101632",
		TileSize = 4,
		Transparency = 0.85,
		Tint = { 231, 196, 255 }
	},
	Aetherstone = {
		ColorMap = "rbxassetid://6794187004",
		TileSize = 6,
		Transparency = 0.68,
		Tint = { 199, 145, 255 }
	},
	Zenithstone = {
		ColorMap = "rbxassetid://6794101632",
		TileSize = 4,
		Transparency = 0.72,
		Tint = { 226, 199, 255 }
	},
	Originstone = {
		ColorMap = "rbxassetid://411269072",
		TileSize = 10,
		Transparency = 0.25,
		Tint = { 255, 93, 51 }
	},
	Worldheart = {
		ColorMap = "rbxassetid://6794155353",
		TileSize = 5,
		Transparency = 0.65,
		Tint = { 255, 179, 83 }
	}
}

for _, list in v do
	if list.Tint then
		table.freeze(list.Tint)
	end

	table.freeze(list)
end

return table.freeze(v)