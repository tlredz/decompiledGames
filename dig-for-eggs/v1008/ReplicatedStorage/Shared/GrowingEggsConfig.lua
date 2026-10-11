local v = {
	RemoteName = "EggCollection",
	RevisionAttribute = "EggCollectionRevision",
	CreditAttribute = "GrowAllCredits",
	PriceKey = "grow_all_price_199",
	PriceAttribute = "GrowAllPrice199",
	PriceReadyAttribute = "GrowAllPriceReady",
	Product = table.freeze({
		Kind = "GrowAll",
		Name = "Grow All",
		ProductId = 3711650819,
		Robux = 119
	}),
	TreatmentProduct = table.freeze({
		Kind = "GrowAll",
		Name = "Grow All Eggs",
		ProductId = 3712891905,
		Robux = 199
	})
}

function v.find(p)
	for _, v2 in { v.Product, v.TreatmentProduct } do
		if v2.ProductId == p then
			return v2
		end
	end

	return nil
end

return table.freeze(v)