local v = {
	RemoteName = "RobuxShop",
	RewardEvent = "ShopReward",
	Cash = {
		{
			Key = "Cash1",
			Kind = "CashPack",
			Name = "Cash Bundle",
			Minimum = 24000,
			Seconds = 300,
			Robux = 59,
			ProductId = 3711481202
		},
		{
			Key = "Cash2",
			Kind = "CashPack",
			Name = "Cash Stacks",
			Minimum = 200000,
			Seconds = 1800,
			Robux = 119,
			ProductId = 3711481359
		},
		{
			Key = "Cash3",
			Kind = "CashPack",
			Name = "Cash Pile",
			Minimum = 800000,
			Seconds = 7200,
			Robux = 299,
			ProductId = 3711481572
		},
		{
			Key = "Cash4",
			Kind = "CashPack",
			Name = "Cash Bag",
			Minimum = 4000000,
			Seconds = 28800,
			Robux = 599,
			ProductId = 3711481737
		},
		{
			Key = "Cash5",
			Kind = "CashPack",
			Name = "Cash Vault",
			Minimum = 8000000,
			Seconds = 57600,
			Robux = 959,
			ProductId = 3711482317
		}
	},
	Power = {
		{
			Key = "Power1",
			Kind = "PowerPack",
			Name = "150K Dig Power",
			Amount = 150000,
			Robux = 95,
			ProductId = 3711482541
		},
		{
			Key = "Power2",
			Kind = "PowerPack",
			Name = "1M Dig Power",
			Amount = 1000000,
			Robux = 299,
			ProductId = 3711482696
		},
		{
			Key = "Power3",
			Kind = "PowerPack",
			Name = "10M Dig Power",
			Amount = 10000000,
			Robux = 839,
			ProductId = 3711482903
		},
		{
			Key = "Power4",
			Kind = "PowerPack",
			Name = "50M Dig Power",
			Amount = 50000000,
			Robux = 1799,
			ProductId = 3711483070
		},
		{
			Key = "Power5",
			Kind = "PowerPack",
			Name = "500M Dig Power",
			Amount = 500000000,
			Robux = 2399,
			ProductId = 3711483184
		},
		{
			Key = "Power6",
			Kind = "PowerPack",
			Name = "1B Dig Power",
			Amount = 1000000000,
			Robux = 3599,
			ProductId = 3711483263
		}
	},
	Passes = {
		{
			Key = "GrowthPass",
			Kind = "Pass",
			Name = "2x Growth",
			Attribute = "DoubleGrowth",
			PassId = 1968901123,
			Robux = 565,
			Description = "Eggs grow 2x faster!"
		},
		{
			Key = "MoneyPass",
			Kind = "Pass",
			Name = "2x Cash",
			Attribute = "DoubleCash",
			PassId = 1962621218,
			Robux = 479,
			Description = "Earn 2x Cash!"
		},
		{
			Key = "DigPowerPass",
			Kind = "Pass",
			Name = "2x Dig Power",
			Attribute = "DoubleDigPower",
			PassId = 1972464257,
			Robux = 479,
			Hidden = true,
			Description = "Train 2x dig power"
		}
	}
}

function v.find(value)
	if type(value) ~= "string" then
		return nil
	end

	for _, v2 in { v.Cash, v.Power, v.Passes } do
		for _, v3 in v2 do
			if v3.Key == value then
				return v3
			end
		end
	end

	return nil
end

function v.product(value)
	if type(value) ~= "number" or value <= 0 then
		return nil
	end

	for _, v2 in { v.Cash, v.Power } do
		for _, v3 in v2 do
			if v3.ProductId == value then
				return v3
			end
		end
	end

	return nil
end

function v.amount(data, value)
	if not data then
		return 0
	end

	if data.Kind == "PowerPack" then
		return data.Amount
	end

	if data.Kind ~= "CashPack" then
		return 0
	end

	local v2 = (type(value) ~= "number" or value ~= value or math.abs(value) == 1e999) and 0 or value
	local v3 = math.max(data.Minimum, (math.floor(math.max(0, v2) * data.Seconds)))

	if v3 < 1e999 then
		return v3
	end

	return 0
end

for _, list in { v.Cash, v.Power, v.Passes } do
	for _, list2 in list do
		table.freeze(list2)
	end

	table.freeze(list)
end

return table.freeze(v)