return function(folder, p)
	local handle = folder:FindFirstChild("Handle")
	assert(handle and handle:IsA("BasePart"), "Scaled tool needs a BasePart named Handle.")
	local cframe = handle.CFrame
	local v = {}
	local positionsByDescendant = {}
	local v2 = {}
	local descendants = {}
	local v3 = {}

	for _, descendant in folder:GetDescendants() do
		if descendant:IsA("BasePart") then
			v[descendant] = {
				RelativeCFrame = cframe:ToObjectSpace(descendant.CFrame),
				Size = descendant.Size
			}
		elseif descendant:IsA("Attachment") then
			positionsByDescendant[descendant] = descendant.Position
		elseif descendant:IsA("DataModelMesh") then
			v2[descendant] = { Offset = descendant.Offset, Scale = descendant.Scale }
		elseif descendant:IsA("WeldConstraint") then
			table.insert(descendants, descendant)
			descendant.Enabled = false
		elseif descendant:IsA("JointInstance") then
			v3[descendant] = { C0 = descendant.C0, C1 = descendant.C1 }
		end
	end

	for k, v4 in v do
		local relativeCFrame = v4.RelativeCFrame
		k.Size = v4.Size * p
		k.CFrame = cframe * CFrame.new(relativeCFrame.Position * p) * relativeCFrame.Rotation
		k.Anchored = false
		k.CanCollide = false
		k.CanQuery = false
		k.CanTouch = false
		k.Massless = true
	end

	for k, v4 in positionsByDescendant do
		k.Position = v4 * p
	end

	for k, v4 in v2 do
		k.Scale = v4.Scale * p
		k.Offset = v4.Offset * p
	end

	for k, v4 in v3 do
		k.C0 = CFrame.new(v4.C0.Position * p) * v4.C0.Rotation
		k.C1 = CFrame.new(v4.C1.Position * p) * v4.C1.Rotation
	end

	for _, v4 in descendants do
		v4.Enabled = true
	end

	local grip = folder.Grip
	folder.Grip = CFrame.new(grip.Position * p) * grip.Rotation
end