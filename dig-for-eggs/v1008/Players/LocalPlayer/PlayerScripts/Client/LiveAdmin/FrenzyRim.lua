local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DigConfig = require(ReplicatedStorage.Shared.DigConfig)
local FrenzyRim = {}
local color = Color3.fromRGB(255, 199, 62)

local function isRim(part)
	if part.Name ~= "Rim" or not part:IsA("BasePart") then
		return false
	end

	local parent = part.Parent
	local parent2 = parent and parent.Parent

	if parent then
		if parent.Name == DigConfig.MineName then
			if parent2 then
				if parent2.Name == "RuntimeMap" then
					parent2 = parent2.Parent == workspace
				else
					parent2 = false
				end
			end
		else
			parent2 = false
		end
	else
		parent2 = parent
	end

	return parent2
end

local function restore(p, p2) -- 2 equivalent calls inferred from this helper
	local original = p.Originals[p2]

	if original == nil then
		return
	end

	p.Originals[p2] = nil
	p2.Color = original
end

local function paint(p, part)
	if p.Active then
		local parent

		if part.Name == "Rim" and part:IsA("BasePart") then
			local parent2 = part.Parent
			parent = parent2 and parent2.Parent

			if parent2 then
				if parent2.Name == DigConfig.MineName then
					if parent then
						if parent.Name == "RuntimeMap" then
							parent = parent.Parent == workspace
						else
							parent = false
						end
					end
				else
					parent = false
				end
			else
				parent = parent2
			end
		else
			parent = false
		end

		if parent and p.Originals[part] == nil then
			p.Originals[part] = part.Color
			part.Color = color
		end
	end
end

function FrenzyRim.create()
	local v = { Active = false, Originals = {} }
	v.Added = workspace.DescendantAdded:Connect(function(part)
		if not v.Destroyed then
			local v2 = v

			if v2.Active then
				local parent

				if part.Name == "Rim" and part:IsA("BasePart") then
					local parent2 = part.Parent
					parent = parent2 and parent2.Parent

					if parent2 then
						if parent2.Name == DigConfig.MineName then
							if parent then
								if parent.Name == "RuntimeMap" then
									parent = parent.Parent == workspace
								else
									parent = false
								end
							end
						else
							parent = false
						end
					else
						parent = parent2
					end
				else
					parent = false
				end

				if parent then
					if v2.Originals[part] ~= nil then
						return
					end

					v2.Originals[part] = part.Color
					part.Color = color
				end
			end
		end
	end)
	v.Removing = workspace.DescendantRemoving:Connect(function(descendant)
		restore(v, descendant) -- inferred equivalent call
	end)
	return v
end

function FrenzyRim:setActive(p)
	if not self or self.Destroyed or self.Active == (p == true) then
		return
	end

	self.Active = p == true

	if self.Active then
		local runtimeMap = workspace:FindFirstChild("RuntimeMap")
		local child = runtimeMap and runtimeMap:FindFirstChild(DigConfig.MineName)

		if child then
			for _, part in child:GetChildren() do
				if not self.Active then
					continue
				end

				local parent

				if part.Name == "Rim" and part:IsA("BasePart") then
					local parent2 = part.Parent
					parent = parent2 and parent2.Parent

					if parent2 then
						if parent2.Name == DigConfig.MineName then
							if parent then
								if parent.Name == "RuntimeMap" then
									parent = parent.Parent == workspace
								else
									parent = false
								end
							end
						else
							parent = false
						end
					else
						parent = parent2
					end
				else
					parent = false
				end

				if not (parent and self.Originals[part] == nil) then
					continue
				end

				self.Originals[part] = part.Color
				part.Color = color
			end
		end
	else
		for k in self.Originals do
			restore(self, k) -- inferred equivalent call
		end
	end
end

function FrenzyRim:destroy()
	if not self or self.Destroyed then
		return
	end

	FrenzyRim.setActive(self, false)
	self.Destroyed = true
	self.Added:Disconnect()
	self.Removing:Disconnect()
end

return FrenzyRim