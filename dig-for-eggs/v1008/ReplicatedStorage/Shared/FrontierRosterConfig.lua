local v = {
	Groups = {
		Cosmic = {
			"COCKATRICE",
			"Brachiosaurus",
			"Spinosaurus",
			"ARGENTAVIS",
			"AZHDARCHID",
			"QUETZALCOATLUS"
		},
		Secret = { "MINOTAUR", "HARPY", "GARGOYLE_BAT", "T-Rex" },
		Eternal = { "HYDRA", "STYMPHALIANBIRD", "WINGED_IMP" },
		Divine = { "MANTICORE", "GARUDA", "MOTHMAN" },
		Godly = { "SPHINX", "ROC", "QILIN" },
		Transcendent = { "CHIREMA", "GRIFFIN", "THUNDERBIRD", "SIMURGH" },
		Zero = { "CERBERUS", "WYVERN", "CLASSICDRAGON", "FIREPHOENIX" },
		Astronomical = { "Unicorn", "Kitsune", "PEGASUS", "CALADRIUS" }
	},
	Ranks = {
		Cosmic = { 1, 2, 3, 4, 5, 7 },
		Secret = { 2, 4, 7, 1 },
		Eternal = { 3, 1, 7 },
		Divine = { 1, 2, 4 },
		Godly = { 1, 6, 5 }
	},
	Reserved = {}
}

for _, list in v.Groups do
	table.freeze(list)
end

for _, list in v.Ranks do
	table.freeze(list)
end

table.freeze(v.Ranks)
table.freeze(v.Groups)
table.freeze(v.Reserved)
return table.freeze(v)