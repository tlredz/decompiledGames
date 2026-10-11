local parent = script.Parent
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local destroyBlock = ReplicatedStorage:WaitForChild("Events"):WaitForChild("DestroyBlock")
local Blocks = ReplicatedStorage:WaitForChild("Blocks")
local LocalPlayer = game.Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local clone = nil
local renderSteppedConnection = nil

local function withinDistance(position) -- 1 equivalent call inferred from this helper
	return ((LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):WaitForChild("HumanoidRootPart").Position - position).Magnitude <= 30
end

local function isAlive() -- 1 equivalent call inferred from this helper
	return (LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()):FindFirstChild("Humanoid").Health > 0
end

local function removePreview() -- 2 equivalent calls inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if clone then
		clone:Destroy()
		clone = nil
	end
end

local function updatePreview()
	if not clone then
		return
	end

	if isAlive() then -- inferred equivalent call
		local target = mouse.Target

		if target and target:IsDescendantOf(workspace.Built) then
			clone.CFrame = target.CFrame
			clone.Parent = workspace
			local selectionBox = clone:FindFirstChildWhichIsA("SelectionBox")

			if selectionBox then
				selectionBox.Color3 = Color3.fromRGB(255, 0, 0)
			end
		else
			clone.Parent = nil
		end
	else
		removePreview() -- inferred equivalent call
	end
end

local function createPreview() -- 1 equivalent call inferred from this helper
	local previewBlock = Blocks:FindFirstChild("PreviewBlock")

	if previewBlock then
		clone = previewBlock:Clone()
		renderSteppedConnection = RunService.RenderStepped:Connect(updatePreview)
	end
end

parent.Equipped:Connect(function()
	createPreview() -- inferred equivalent call
end)
parent.Unequipped:Connect(function()
	removePreview() -- inferred equivalent call
end)
parent.Activated:Connect(function()
	if
		mouse.Target
		and mouse.Target:IsDescendantOf(workspace.Built)
		and withinDistance(mouse.Target.CFrame.Position) -- inferred equivalent call
	then
		destroyBlock:InvokeServer(mouse.Target)
	end
end)