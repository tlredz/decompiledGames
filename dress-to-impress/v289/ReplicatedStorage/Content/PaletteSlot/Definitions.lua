local parentModule = require(script.Parent)
return {
	parentModule.new({ Name = "Free-1", Type = parentModule.Type.Free, Metadata = {} }),
	parentModule.new({
		Name = "Robux-1",
		Type = "Product",
		Metadata = { Price = 99, ProductId = 3568779572 }
	}),
	parentModule.new({
		Name = "Robux-2",
		Type = "Product",
		Metadata = { Requirement = "Robux-1", Price = 99, ProductId = 3568779572 }
	}),
	parentModule.new({
		Name = "Robux-3",
		Type = "Product",
		Metadata = { Requirement = "Robux-2", Price = 99, ProductId = 3568779572 }
	}),
	parentModule.new({
		Name = "Robux-4",
		Type = "Product",
		Metadata = { Requirement = "Robux-3", Price = 99, ProductId = 3568779572 }
	})
}