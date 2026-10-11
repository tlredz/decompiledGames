local MobileButtonsPositions = {}
game:GetService("UserInputService")
local Players = game:GetService("Players")
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local hud = PlayerGui:WaitForChild("HUD", 60)
hud:WaitForChild("Backpack", 60)
hud:WaitForChild("PaintButton", 60)

local function waitForChild(instance, childName, value)
	local v = value or 60
	local child = instance:FindFirstChild(childName)

	if child then
		return child
	end

	local lastTime = tick()
	local child2

	repeat
		task.wait(0.1)
		child2 = instance:FindFirstChild(childName)
	until child2 or v <= tick() - lastTime

	return child2
end

function MobileButtonsPositions.Init()
	task.spawn(function()
		local parent = waitForChild(hud, "BackpackPaintButtons")

		if not parent then
			warn("BackpackPaintButtons not found")
			return
		end

		local v = waitForChild(PlayerGui, "BackpackGui")

		if not v then
			warn("BackpackGui not found")
			return
		end

		local v2 = waitForChild(v, "Backpack")

		if not v2 then
			warn("Backpack not found")
			return
		end

		local v3 = waitForChild(v2, "Hotbar")

		if not v3 then
			warn("Hotbar not found")
			return
		end

		local v4 = waitForChild(v3, "2")

		if not v4 then
			warn("Hotbar slot 2 not found")
			return
		end

		repeat
			task.wait(0.1)
		until v3.AbsoluteSize.X > 0

		print("done")
		parent.Size = v3.Size
		parent.Position = v3.Position
		local v5 = nil
		local v6 = nil

		for _, guiObject in ipairs(v3:GetChildren()) do
			if not guiObject:IsA("GuiObject") then
				continue
			end

			if not v5 or guiObject.Position.X.Offset < v5.Position.X.Offset then
				v5 = guiObject
			end

			if not v6 or guiObject.Position.X.Offset > v6.Position.X.Offset then
				v6 = guiObject
			end
		end

		if not (v5 and v6) then
			warn("Could not find both lowest and highest hotbar buttons")
			return
		end

		print(v5, v6)

		local function toHUDSpace(p)
			local absolutePosition = p.AbsolutePosition
			local absoluteSize = p.AbsoluteSize
			local absoluteSize2 = hud.AbsoluteSize
			return
				UDim2.new(absolutePosition.X / absoluteSize2.X, 0, absolutePosition.Y / absoluteSize2.Y, 0),
				UDim2.new(absoluteSize.X / absoluteSize2.X, 0, absoluteSize.Y / absoluteSize2.Y, 0)
		end

		local _, _ = toHUDSpace(v5)
		local _, _ = toHUDSpace(v6)
		local v7 = v4.Position.X.Offset - v5.Position.X.Offset
		local clone = v6:Clone()
		clone.Name = "BackpackButton"
		clone.BackgroundTransparency = 1
		clone.Icon.Image = "rbxassetid://86212822210582"
		clone.Position = UDim2.new(
			v6.Position.X.Scale,
			v6.Position.X.Offset + v7,
			v6.Position.Y.Scale,
			v6.Position.Y.Offset
		)
		clone.Parent = parent

		for _, label in pairs(clone:GetChildren()) do
			if label:IsA("TextLabel") then
				label:Destroy()
			end
		end

		local clone2 = v5:Clone()
		clone2.Name = "PaintButton"
		clone2.BackgroundTransparency = 1
		clone2.Icon.Image = "rbxassetid://73991972397752"
		clone2.Position = UDim2.new(
			v5.Position.X.Scale,
			v5.Position.X.Offset - v7,
			v5.Position.Y.Scale,
			v5.Position.Y.Offset
		)
		clone2.Parent = parent

		for _, label in pairs(clone2:GetChildren()) do
			if label:IsA("TextLabel") then
				label:Destroy()
			end
		end
	end)
end

return MobileButtonsPositions