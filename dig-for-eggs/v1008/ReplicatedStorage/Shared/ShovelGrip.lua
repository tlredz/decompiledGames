return {
	HandOffset = CFrame.new(
		-0.19500350952148438,
		-0.17786669731140137,
		-1.121225357055664,
		-1,
		0,
		0,
		0,
		-0.01597495935857296,
		0.9998723864555359,
		0,
		0.9998723864555359,
		0.01597495935857296
	),
	get = function(instance)
		local handle = instance:FindFirstChild("Handle")
		local gripSocket = handle:FindFirstChild("GripSocket")

		if instance:GetAttribute("ToolKind") == "Drill" then
			return CFrame.Angles(-0.4363323129985824, 0, 0)
		end

		local v

		if gripSocket and gripSocket:IsA("Attachment") then
			v = gripSocket.Position
		else
			v = Vector3.new(0, handle.Size.Y * 0.3, 0)
		end

		local cframe = CFrame.new(v)
		return cframe * CFrame.Angles(-0.4363323129985824, 0, 0) * cframe:Inverse()
	end
}