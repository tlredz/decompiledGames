local v = {
	Name = "UNFATHOMABLE EGG",
	Edition = "Unfathomable1",
	EggType = "Unfathomable",
	HatchSeconds = 10,
	AllowedAttribute = "PaidRandomItemsAllowed",
	Artwork = "rbxassetid://98868662509597",
	Background = "rbxassetid://76240674340214",
	Products = {
		{
			Key = "Unfathomable1",
			Kind = "UnfathomableEgg",
			Name = "1 Unfathomable Egg",
			Count = 1,
			Robux = 80,
			ProductId = 3714469820
		},
		{
			Key = "Unfathomable3",
			Kind = "UnfathomableEgg",
			Name = "3 Unfathomable Eggs",
			Count = 3,
			Robux = 200,
			ProductId = 3714470061
		},
		{
			Key = "Unfathomable10",
			Kind = "UnfathomableEgg",
			Name = "10 Unfathomable Eggs",
			Count = 10,
			Robux = 640,
			ProductId = 3714470151
		},
		{
			Key = "Unfathomable50",
			Kind = "UnfathomableEgg",
			Name = "50 Unfathomable Eggs",
			Count = 50,
			Robux = 2800,
			ProductId = 3714470633
		}
	},
	Outcomes = {
		{ Species = "Velicoraptor", Weight = 3900, Odds = "39%" },
		{ Species = "Spinosaurus", Weight = 2400, Odds = "24%" },
		{ Species = "T-Rex", Weight = 1800, Odds = "18%" },
		{ Species = "HYDRA", Weight = 1100, Odds = "11%" },
		{ Species = "GARUDA", Weight = 700, Odds = "7%" },
		{ Species = "QILIN", Weight = 100, Odds = "1%" }
	},
	TotalWeight = 10000
}

function v.find(value)
	if type(value) ~= "string" then
		return nil
	end

	for _, product in v.Products do
		if product.Key == value then
			return product
		end
	end

	return nil
end

function v.product(value)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end

	for _, product in v.Products do
		if product.ProductId == value then
			return product
		end
	end

	return nil
end

function v.pick(value)
	local v2 = type(value) == "number" and value % 1 == 0 and value >= 1 and value <= v.TotalWeight
	assert(v2, "Invalid egg roll")

	for _, outcome in v.Outcomes do
		value -= outcome.Weight

		if value <= 0 then
			return outcome.Species
		end
	end

	error("Invalid egg weights")
end

for _, list in { v.Products, v.Outcomes } do
	for _, list2 in list do
		table.freeze(list2)
	end

	table.freeze(list)
end

return table.freeze(v)