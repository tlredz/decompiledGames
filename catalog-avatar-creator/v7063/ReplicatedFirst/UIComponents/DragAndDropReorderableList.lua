local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = game.Players.LocalPlayer

local function CreateGhostElement(button)
	local parent

	if button:IsA("ImageButton") then
		parent = Instance.new("ImageLabel")

		for _, v in pairs({
			"BackgroundTransparency",
			"BackgroundColor3",
			"ImageTransparency",
			"Image",
			"ImageColor3",
			"ScaleType",
			"ClipsDescendants",
			"Position",
			"Size",
			"BorderSizePixel",
			"BorderColor3"
		}) do
			parent[v] = button[v]
		end

		for _, button2 in pairs(button:GetChildren()) do
			if button2:IsA("GuiButton") then
				continue
			end

			local clone = button2:Clone()
			clone.Parent = parent
		end
	else
		parent = button:Clone()
	end

	parent.Size = UDim2.fromOffset(button.AbsoluteSize.X, button.AbsoluteSize.Y)
	parent.Position = UDim2.fromOffset(button.AbsolutePosition.X, button.AbsolutePosition.X)
	parent.Transparency = parent.Transparency == 0 and 0.5 or parent.Transparency

	if parent:IsA("ImageLabel") then
		parent.ImageTransparency = parent.ImageTransparency == 0 and 0.5 or parent.ImageTransparency
	end

	return parent
end

local function Setup(instance)
	local parent = instance.Parent

	local function IsElement(guiObject) -- 2 equivalent calls inferred from this helper
		return guiObject:IsA("GuiObject") and not guiObject:GetAttribute("NotDraggable")
	end

	local function SetupReorderableElement(child) -- 1 equivalent call inferred from this helper
		if IsElement(child) then -- inferred equivalent call
			child.InputBegan:Connect(function(input)
				if
					not instance:GetAttribute("DraggingDisabled")
					and input.UserInputState == Enum.UserInputState.Begin
					and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1)
				then
					parent:SetAttribute("Reordering", child.Name)
					parent.ScrollingEnabled = false
					local mouseLocation = UserInputService:GetMouseLocation()
					local v = child.AbsolutePosition - mouseLocation
					local screenGui = Instance.new("ScreenGui")
					screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
					screenGui.DisplayOrder = 9999999
					screenGui.Name = "DragAndDropHolder"
					screenGui.Parent = LocalPlayer.PlayerGui
					local ghostElement = CreateGhostElement(child)
					ghostElement.Parent = screenGui
					local heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
						local mouseLocation2 = UserInputService:GetMouseLocation()

						if parent.ScrollingDirection == Enum.ScrollingDirection.X then
							if mouseLocation2.X < parent.AbsolutePosition.X + parent.AbsoluteSize.X * 0.075 then
								parent.CanvasPosition -= Vector2.new(parent.AbsoluteSize.X * 1.5 * dt, 0)
							elseif mouseLocation2.X > parent.AbsolutePosition.X + parent.AbsoluteSize.X - parent.AbsoluteSize.X * 0.075 then
								parent.CanvasPosition += Vector2.new(parent.AbsoluteSize.X * 1.5 * dt, 0)
							end
						elseif parent.ScrollingDirection == Enum.ScrollingDirection.Y then
							if mouseLocation2.Y < parent.AbsolutePosition.Y + parent.AbsoluteSize.Y * 0.075 then
								parent.CanvasPosition -= Vector2.new(0, parent.AbsoluteSize.Y * 1.5 * dt)
							elseif mouseLocation2.Y > parent.AbsolutePosition.Y + parent.AbsoluteSize.Y - parent.AbsoluteSize.Y * 0.075 then
								parent.CanvasPosition += Vector2.new(0, parent.AbsoluteSize.Y * 1.5 * dt)
							end
						end
					end)
					local inputChangedConnection = UserInputService.InputChanged:Connect(function(_, _)
						local v2 = UserInputService:GetMouseLocation() + v
						ghostElement.Position = UDim2.fromOffset(v2.X, v2.Y)
					end)
					UserInputService.InputEnded:Once(function(input2, _: boolean)
						if
							input2.UserInputType == Enum.UserInputType.MouseButton1
							or input2.UserInputType == Enum.UserInputType.Touch
							or string.find(input2.UserInputType.Name, "Gamepad")
						then
							heartbeatConnection:Disconnect()
							inputChangedConnection:Disconnect()
							screenGui:Destroy()
							local mouseLocation2 = UserInputService:GetMouseLocation()
							local children = {}
							local v2 = 1e999
							local v3 = nil

							for _, child2 in pairs(parent:GetChildren()) do
								if not IsElement(child2) then -- inferred equivalent call
									continue
								end

								child2.LayoutOrder *= 2
								table.insert(children, child2)
							end

							for _, v4 in pairs(children) do
								local magnitude = (v4.AbsolutePosition + v4.AbsoluteSize / 2 - mouseLocation2).Magnitude

								if not (magnitude < v2) then
									continue
								end

								v3 = v4
								v2 = magnitude
							end

							if instance.FillDirection == Enum.FillDirection.Horizontal then
								if instance:IsA("UIListLayout") then
									if mouseLocation2.X > v3.AbsolutePosition.X + v3.AbsoluteSize.X / 2 then
										child.LayoutOrder = v3.LayoutOrder + 1
									else
										child.LayoutOrder = v3.LayoutOrder - 1
									end

									table.sort(children, function(a, b)
										return a.AbsolutePosition.X < b.AbsolutePosition.X
									end)
								elseif instance:IsA("UIGridLayout") then
									local v4 = child.LayoutOrder < v3.LayoutOrder
									child.LayoutOrder = v3.LayoutOrder

									if v4 then
										v3.LayoutOrder -= 1
									else
										v3.LayoutOrder += 1
									end

									table.sort(children, function(a, b)
										if a.AbsolutePosition.Y == b.AbsolutePosition.Y then
											return a.AbsolutePosition.X < b.AbsolutePosition.X
										end

										return a.AbsolutePosition.Y < b.AbsolutePosition.Y
									end)
								end
							elseif instance.FillDirection == Enum.FillDirection.Vertical then
								if mouseLocation2.Y > v3.AbsolutePosition.Y + v3.AbsoluteSize.Y / 2 then
									child.LayoutOrder = v3.LayoutOrder + 1
								else
									child.LayoutOrder = v3.LayoutOrder - 1
								end

								table.sort(children, function(a, b)
									return a.AbsolutePosition.Y < b.AbsolutePosition.Y
								end)
							end

							for k, v4 in pairs(children) do
								v4.LayoutOrder = k
							end

							parent:SetAttribute("Reordering", nil)
							parent.ScrollingEnabled = true
						end
					end)
				end
			end)
		end
	end

	parent.ChildAdded:Connect(SetupReorderableElement)

	for _, child in pairs(parent:GetChildren()) do
		SetupReorderableElement(child) -- inferred equivalent call
	end
end

CollectionService:GetInstanceAddedSignal("DragAndDropReorderableList"):Connect(Setup)