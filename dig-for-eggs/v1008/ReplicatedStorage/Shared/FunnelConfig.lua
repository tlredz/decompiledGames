local FunnelConfig = { Version = 1 }
FunnelConfig.Paths = {
	{
		Name = "DAH_Depth_v1",
		Metric = "Depth",
		Unit = "studs mined",
		Values = {
			6,
			30,
			60,
			120,
			240,
			360,
			720,
			1200,
			1800,
			2520,
			3360,
			4320,
			5400,
			7200,
			10800,
			16200,
			24000,
			30000
		}
	},
	{
		Name = "DAH_Income_v1",
		Metric = "Income",
		Unit = "Cash/s",
		Values = {
			1,
			5,
			10,
			25,
			50,
			100,
			500,
			1000,
			5000,
			10000,
			50000,
			100000,
			1000000,
			10000000,
			100000000,
			1000000000
		}
	},
	{
		Name = "DAH_Shovels_v1",
		Metric = "Shovel",
		Unit = "shovel tier",
		Values = {
			2,
			3,
			4,
			5,
			6,
			7,
			8,
			9,
			10,
			11
		}
	},
	{
		Name = "DAH_Training_v1",
		Metric = "Training",
		Unit = "training level",
		Values = {
			2,
			3,
			5,
			8,
			12,
			16,
			20,
			25,
			30,
			35,
			40
		}
	},
	{
		Name = "DAH_Plot_v1",
		Metric = "Plot",
		Unit = "plot level",
		Values = {
			2,
			3,
			4,
			5,
			6,
			7,
			8,
			9,
			10
		}
	},
	{
		Name = "DAH_Pets_v1",
		Metric = "Hatches",
		Unit = "pets hatched",
		Values = {
			1,
			3,
			5,
			10,
			25,
			50,
			100,
			250,
			500,
			1000
		}
	},
	{
		Name = "DAH_Playtime_v1",
		Metric = "Minutes",
		Unit = "minutes played",
		Values = {
			1,
			3,
			5,
			10,
			20,
			30,
			60,
			120,
			240,
			480,
			960,
			1800
		}
	},
	{
		Name = "DAH_Power_v1",
		Metric = "Power",
		Unit = "base Dig Power",
		Values = {
			5,
			10,
			25,
			50,
			100,
			250,
			500,
			1000,
			5000,
			10000,
			100000,
			1000000,
			10000000,
			100000000,
			1000000000
		}
	}
}

function FunnelConfig.reached(p, p2)
	local v = 1

	for _, value in p.Values do
		if p2 < value then
			break
		else
			v += 1
		end
	end

	return v
end

function FunnelConfig.stepName(p, p2)
	if p2 == 1 then
		return "Profile enrolled"
	end

	return `{p.Values[p2 - 1]} {p.Unit}`
end

return FunnelConfig