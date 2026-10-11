return {
	Name = "abuse-givegear",
	Description = "While live, instantly give everyone a gear-shop item across all servers and announce the gift.",
	Group = "GameAdmin",
	Args = {
		{
			Type = "gearShopItem",
			Name = "item",
			Description = "Gear-shop item; use Tab for suggestions."
		},
		{
			Type = "gearGiftAmount",
			Name = "amount",
			Description = "1–100 consumables, or 1 permanent drill.",
			Default = 1
		}
	}
}