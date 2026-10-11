local CollectionService = game:GetService("CollectionService")
local TagHandler = {}

function TagHandler.Add(_, tag, callback)
	for _, v in CollectionService:GetTagged(tag) do
		task.spawn(callback, v)
	end

	CollectionService:GetInstanceAddedSignal(tag):Connect(callback)
end

function TagHandler.Clean(_, p, p2)
	CollectionService:GetInstanceRemovedSignal(p):Connect(p2)
end

return TagHandler