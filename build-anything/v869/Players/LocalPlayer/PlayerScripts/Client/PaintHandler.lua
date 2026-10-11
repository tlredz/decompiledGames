local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local hud = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("HUD")
local paint = hud:WaitForChild("Paint")
local colors = paint:WaitForChild("Colors")
local exit = paint:WaitForChild("Exit")
local check = colors:WaitForChild("Pink"):WaitForChild("Check")
local Events = ReplicatedStorage:WaitForChild("Events")
local v = false
local backpackPaintButtons = hud:WaitForChild("BackpackPaintButtons", 20)
task.spawn(function()
	local childAddedConnection = nil
	childAddedConnection = backpackPaintButtons.ChildAdded:Connect(function(child)
		if child.Name == "PaintButton" then
			child.MouseButton1Down:Connect(function()
				local playerValues = LocalPlayer:WaitForChild("PlayerValues", 20)

				if not playerValues then
					return
				end

				if playerValues:FindFirstChild("PaintTool") then
					v = not v
					changePaintVisible(v)
				else
					Events:WaitForChild("RequestGamepass"):FireServer("PaintTool")
				end

				childAddedConnection:Disconnect()
			end)
		end
	end)
end)

local function withinDistance(position) -- 1 equivalent call inferred from this helper
	return ((LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart").Position - position).Magnitude <= 30
end

function changePaintVisible(visible)
	local character = visible and LocalPlayer.Character

	if character then
		local humanoid = character:FindFirstChild("Humanoid")

		if humanoid and humanoid.Health <= 0 then
			return
		end
	end

	paint.Visible = visible
end

local function onCharacterAdded(character) -- 1 equivalent call inferred from this helper
	character:WaitForChild("Humanoid").Died:Connect(function()
		v = false
		changePaintVisible(false)
	end)
end

local function paint2()
	local target = LocalPlayer:GetMouse().Target

	if target and target:IsDescendantOf(workspace:WaitForChild("Built")) then
		if withinDistance(target.Position) then -- inferred equivalent call
			if target:GetAttribute("CantPaint") then
				return
			else
				Events.Paint:FireServer("PaintBlock", target)
			end
		else
			warn("Too far away to paint block")
		end
	end
end

if LocalPlayer.Character then
	onCharacterAdded(LocalPlayer.Character) -- inferred equivalent call
end

LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
exit.MouseButton1Down:Connect(function()
	v = false
	changePaintVisible(false)
end)

if UserInputService.TouchEnabled then
	UserInputService.TouchTap:Connect(function(_, p)
		if not p and v then
			paint2()
		end
	end)
else
	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if not gameProcessed and v then
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				paint2()
			elseif input.KeyCode == Enum.KeyCode.ButtonR2 then
				paint2()
			end
		end
	end)
end

for _, button in ipairs(colors:GetChildren()) do
	if not button:IsA("ImageButton") then
		continue
	end

	local parent = button
	button.MouseButton1Down:Connect(function()
		Events.Paint:FireServer("ChangeSelectedColor", parent.ImageColor3)
		check.Parent = parent
	end)
end

return {}