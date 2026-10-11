return {
	create = function(instance, p)
		local humanoid = instance:FindFirstChildOfClass("Humanoid")
		local leftUpperArm = instance:FindFirstChild("LeftUpperArm")
		local leftHand = instance:FindFirstChild("LeftHand")
		local upperTorso = instance:FindFirstChild("UpperTorso")

		if
			not humanoid
			or humanoid.RigType ~= Enum.HumanoidRigType.R15
			or not (leftUpperArm and leftHand and upperTorso)
		then
			return nil
		end

		local leftShoulder = leftUpperArm:FindFirstChild("LeftShoulder")

		if not (leftShoulder and (leftShoulder:IsA("Motor6D") or leftShoulder:IsA("AnimationConstraint"))) then
			return nil
		end

		local isA = leftShoulder:IsA("Motor6D")
		local c0

		if isA then
			c0 = leftShoulder.C0
		else
			c0 = nil
		end

		local vector = Vector3.new(upperTorso.Size.X * 0.275, -upperTorso.Size.Y * 0.075, -upperTorso.Size.Z * 0.45)
		local attachment = Instance.new("Attachment")
		attachment.Name = "ShovelSupportTarget"
		local drillSupportGrip = p.Handle:FindFirstChild("DrillSupportGrip")
		local position

		if drillSupportGrip then
			position = drillSupportGrip.Position
		else
			position = Vector3.new(0, p.Handle.Size.Y * 0.145, 0)
		end

		attachment.Position = position
		attachment.Parent = p.Handle
		local attachment2 = Instance.new("Attachment")
		attachment2.Name = "ShovelSupportElbow"
		attachment2.Position = Vector3.new(-upperTorso.Size.X, -upperTorso.Size.Y * 0.5, 0)
		attachment2.Parent = upperTorso
		local ikControl = Instance.new("IKControl")
		ikControl.Name = "ShovelSupport"
		ikControl.Type = Enum.IKControlType.Position
		ikControl.ChainRoot = leftUpperArm
		ikControl.EndEffector = leftHand
		ikControl.Target = attachment
		ikControl.Pole = attachment2
		ikControl.Priority = 5
		ikControl.Weight = 1
		ikControl.SmoothTime = 0
		ikControl.Parent = humanoid

		local function syncShoulder()
			if isA then
				local v = leftShoulder
				local c0_2

				if ikControl.Enabled then
					c0_2 = c0 + vector
				else
					c0_2 = c0
				end

				v.C0 = c0_2
			end
		end

		local enabledChangedConnection = ikControl:GetPropertyChangedSignal("Enabled"):Connect(syncShoulder)

		if isA then
			local c0_2

			if ikControl.Enabled then
				c0_2 = c0 + vector
			else
				c0_2 = c0
			end

			leftShoulder.C0 = c0_2
		end

		ikControl:AddTag("ShovelSupport")
		return {
			destroy = function()
				enabledChangedConnection:Disconnect()

				if isA and leftShoulder.Parent then
					leftShoulder.C0 = c0
				end

				ikControl:Destroy()
				attachment:Destroy()
				attachment2:Destroy()
			end
		}
	end
}