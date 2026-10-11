local createVector = vector.create
sp = script.Parent
theface = "http://www.roblox.com/asset?id=103838612"
health = 80
textureclosed = "http://www.roblox.com/asset?id=103920391"
textureopen = "http://www.roblox.com/asset?id=103920471"
storedface = ""
local Debris = game:GetService("Debris")
check = true
sp.Equipped:connect(function(p)
	equipped = true

	if p ~= nil then
		p.Icon = "rbxasset://textures\\GunCursor.png"
		p.Button1Down:connect(function()
			local parent = sp.Parent

			if parent and check then
				local torso = parent:FindFirstChild("Torso")
				local humanoid = parent:FindFirstChild("Humanoid")
				local eat = sp:FindFirstChild("Eat")

				if eat and torso and humanoid and humanoid.Health > 0 and equipped and check then
					p.Icon = "rbxasset://textures\\GunWaitCursor.png"
					check = false
					anim2 = humanoid:LoadAnimation(eat)
					anim2:Play()
					local handle = sp:FindFirstChild("Handle")

					if handle ~= nil then
						local mesh = handle:FindFirstChild("Mesh")

						if mesh ~= nil then
							mesh.TextureId = textureopen
						end
					end

					wait(2)
					local sound = sp.Handle:FindFirstChild("Sound")

					if sound == nil or not equipped or w == nil then
						check = true
						return
					end

					w.C0 = CFrame.new(0, -1, -0.3) * CFrame.Angles(-0.3, 0, 0.7853981633974483)
					sound:Play()
					wait(2)

					if humanoid == nil or not (humanoid.Health > 0) or not equipped or w == nil then
						check = true
						return
					end

					humanoid:TakeDamage(-math.min(health * 0.5, humanoid.MaxHealth - humanoid.Health))
					head = nil
					face = nil
					local head = humanoid.Parent:FindFirstChild("Head")

					if head ~= nil then
						face = head:FindFirstChild("face")

						if face ~= nil then
							storedface = face.Texture
							face.Texture = theface
						end
					end

					w.C0 = CFrame.new(0, -1, -0.3) * CFrame.Angles(0.3, 0, 0.7853981633974483)
					wait(2)
					local sound2 = sp.Handle:FindFirstChild("Sound")

					if sound2 == nil or not equipped or w == nil then
						check = true
						return
					end

					w.C0 = CFrame.new(0, -1, -0.3) * CFrame.Angles(-0.3, 0, 0.7853981633974483)
					sound2:Play()
					wait(2)

					if humanoid ~= nil and humanoid.Health > 0 and equipped and w ~= nil then
						humanoid:TakeDamage(-math.min(health * 0.5, humanoid.MaxHealth - humanoid.Health))
						w.C0 = CFrame.new(0, -1, -0.3) * CFrame.Angles(0, 0, 0.7853981633974483)
					end

					wait(3)

					if p ~= nil then
						p.Icon = "rbxasset://textures\\GunCursor.png"
					end

					if face ~= nil then
						face.Texture = storedface
					end

					local handle2 = sp:FindFirstChild("Handle")

					if handle2 ~= nil then
						local mesh = handle2:FindFirstChild("Mesh")

						if mesh ~= nil then
							mesh.TextureId = textureclosed
						end
					end

					check = true
				end
			end
		end)
	end

	delay(0, function()
		local leftArm = sp.Parent:FindFirstChild("Left Arm")

		if leftArm ~= nil then
			if spoon then
				spoon:remove()
			end

			spoon = Instance.new("Part")
			spoon.FormFactor = "Custom"
			spoon.Name = "Handle"
			spoon.Size = createVector(0.2, 0.2, 1.3)
			spoon.TopSurface = "Smooth"
			spoon.BottomSurface = "Smooth"
			spoon.CanCollide = false
			local specialMesh = Instance.new("SpecialMesh")
			specialMesh.MeshId = "http://www.roblox.com/asset?id=103919885"
			specialMesh.TextureId = textureopen
			specialMesh.Parent = spoon
			w = Instance.new("Motor")
			w.Part0 = leftArm
			w.Part1 = spoon
			w.C0 = CFrame.new(0, -1, -0.3) * CFrame.Angles(0, 0, 0.7853981633974483)
			w.Parent = spoon
			Debris:AddItem(spoon, 600)
			spoon.Parent = game.Workspace
		end
	end)
end)
sp.Unequipped:connect(function()
	equipped = false

	if anim2 then
		anim2:Stop()
	end

	if face ~= nil then
		face.Texture = storedface
	end

	local handle = sp:FindFirstChild("Handle")

	if handle ~= nil then
		local mesh = handle:FindFirstChild("Mesh")

		if mesh ~= nil then
			mesh.TextureId = textureclosed
		end
	end

	if spoon then
		spoon:remove()
	end
end)