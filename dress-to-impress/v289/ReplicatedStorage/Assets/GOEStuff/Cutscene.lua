local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local CutsceneFolder = script.Parent:WaitForChild("CutsceneFolder")
local count = #CutsceneFolder.Frames:GetChildren()
local renderSteppedConnection = nil
local CurrentCamera = workspace.CurrentCamera
local Cutscene = {}

function Cutscene.Play(_, p, p2)
	local function disable(instance) -- 2 equivalent calls inferred from this helper
		if not instance:GetAttribute("PreviouslyEnabled") then
			instance:SetAttribute("PreviouslyEnabled", instance.Enabled)
		end

		instance.Enabled = false
	end

	for _, screenGui in LocalPlayer.PlayerGui:GetChildren() do
		if screenGui:IsA("ScreenGui") then
			disable(screenGui) -- inferred equivalent call
		end
	end

	for _, blurEffect in Lighting:GetChildren() do
		if blurEffect:IsA("BlurEffect") then
			disable(blurEffect) -- inferred equivalent call
		end
	end

	workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
	local v = p2 - p
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		local v2 = (workspace:GetServerTimeNow() - p) / v
		local v3 = math.round(count * v2)

		if count < v3 then
			renderSteppedConnection:Disconnect()
			renderSteppedConnection = nil
		else
			local child = CutsceneFolder.FOV:FindFirstChild((tostring(v3)))

			if child then
				CurrentCamera.FieldOfView = child.Value
			end

			local child2 = CutsceneFolder.Frames:FindFirstChild((tostring(v3)))

			if child2 then
				CurrentCamera.CFrame = child2.Value
			end
		end
	end)
end

function Cutscene.End(_)
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	local function enable(instance) -- 2 equivalent calls inferred from this helper
		instance.Enabled = instance:GetAttribute("PreviouslyEnabled")
		instance:SetAttribute("PreviouslyEnabled", nil)
	end

	for _, screenGui in LocalPlayer.PlayerGui:GetChildren() do
		if screenGui:IsA("ScreenGui") then
			enable(screenGui) -- inferred equivalent call
		end
	end

	for _, blurEffect in Lighting:GetChildren() do
		if blurEffect:IsA("BlurEffect") then
			enable(blurEffect) -- inferred equivalent call
		end
	end
end

return Cutscene