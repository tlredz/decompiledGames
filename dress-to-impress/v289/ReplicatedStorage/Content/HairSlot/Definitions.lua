local parentModule = require(script.Parent)
return {
	parentModule.new({ Name = "Free-1", Type = parentModule.Type.Free, Metadata = {} }),
	parentModule.new({ Name = "Free-2", Type = parentModule.Type.Free, Metadata = {} }),
	parentModule.new({
		Name = "Money-1",
		Type = parentModule.Type.Currency,
		Metadata = { Currency = "Money", Price = 2500 }
	}),
	parentModule.new({
		Name = "Money-2",
		Type = parentModule.Type.Currency,
		Metadata = { Requirement = "Money-1", Currency = "Money", Price = 5000 }
	}),
	parentModule.new({
		Name = "Money-3",
		Type = parentModule.Type.Currency,
		Metadata = { Requirement = "Money-2", Currency = "Money", Price = 10000 }
	}),
	parentModule.new({
		Name = "Money-4",
		Type = parentModule.Type.Currency,
		Metadata = { Requirement = "Money-3", Currency = "Money", Price = 25000 }
	}),
	parentModule.new({
		Name = "Money-5",
		Type = parentModule.Type.Currency,
		Metadata = { Requirement = "Money-4", Currency = "Money", Price = 50000 }
	}),
	parentModule.new({
		Name = "Stars-1",
		Type = "Rank",
		Metadata = { Currency = "Stars", Price = 3000 }
	}),
	parentModule.new({
		Name = "Stars-2",
		Type = "Rank",
		Metadata = { Currency = "Stars", Price = 15000, Requirement = "Stars-1" }
	}),
	parentModule.new({
		Name = "Stars-3",
		Type = "Rank",
		Metadata = { Currency = "Stars", Price = 50000, Requirement = "Stars-2" }
	}),
	parentModule.new({ Name = "VIP-1", Type = "VIP", Metadata = {} }),
	parentModule.new({
		Name = "Summer-1",
		Type = "Currency",
		Metadata = { Currency = "Flowers", Price = 750 }
	}),
	parentModule.new({
		Name = "Robux-1",
		Type = "Product",
		Metadata = { Price = 99, ProductId = 3477729037 }
	}),
	parentModule.new({
		Name = "Robux-2",
		Type = "Product",
		Metadata = { Requirement = "Robux-1", Price = 149, ProductId = 3477729602 }
	}),
	parentModule.new({
		Name = "Robux-3",
		Type = "Product",
		Metadata = { Requirement = "Robux-2", Price = 299, ProductId = 3477729835 }
	}),
	parentModule.new({
		Name = "Robux-4",
		Type = "Product",
		Metadata = { Requirement = "Robux-3", Price = 499, ProductId = 3477729979 }
	}),
	parentModule.new({
		Name = "Robux-5",
		Type = "Product",
		Metadata = { Requirement = "Robux-4", Price = 499, ProductId = 3477729979 }
	}),
	parentModule.new({
		Name = "Robux-6",
		Type = "Product",
		Metadata = { Requirement = "Robux-5", Price = 499, ProductId = 3477729979 }
	}),
	parentModule.new({
		Name = "Robux-7",
		Type = "Product",
		Metadata = { Requirement = "Robux-6", Price = 499, ProductId = 3477729979 }
	}),
	parentModule.new({
		Name = "Robux-8",
		Type = "Product",
		Metadata = { Requirement = "Robux-7", Price = 499, ProductId = 3477729979 }
	}),
	parentModule.new({
		Name = "Robux-9",
		Type = "Product",
		Metadata = { Requirement = "Robux-8", Price = 499, ProductId = 3477729979 }
	}),
	parentModule.new({
		Name = "Robux-10",
		Type = "Product",
		Metadata = { Requirement = "Robux-9", Price = 499, ProductId = 3477729979 }
	}),
	parentModule.new({
		Name = "Dev-1",
		Type = parentModule.Type.Dev,
		Metadata = { Hidden = true }
	})
}