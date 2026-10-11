local v = {
	"ThemeProps",
	"MonthlyVIPProps",
	"PermVIPProps",
	"CustomMakeupProps",
	"RunFasterProps",
	"IncreasedItemLimitProps",
	"x2MoneyProps",
	"ExtraTimeProps",
	"Money",
	"Stars",
	"Snowflakes",
	"CandyHearts",
	"Taiyaki",
	"Flowers",
	"LuxuryDressProps",
	"FrenchLuxuryBagProps",
	"RichGirlSetProps",
	"DenimSetProps",
	"MoongazerSetProps",
	"QueenOfHeartsProps",
	"HauntingBeautyProps",
	"HauntingBeautyProps",
	"DiamondPassProps"
}
return function(registry)
	registry:RegisterType("statistic", registry.Cmdr.Util.MakeEnumType("Statistic", v))
end