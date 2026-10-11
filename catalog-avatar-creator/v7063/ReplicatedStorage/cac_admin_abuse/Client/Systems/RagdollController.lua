local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Import = require(ReplicatedStorage:WaitForChild("cac_admin_abuse").Import)
require = Import(script)
local module = require("@Packages/NetWire")
local client = module.Client
local LocalPlayer = Players.LocalPlayer
local Physics = Enum.HumanoidStateType.Physics
local v = {
	Enum.HumanoidStateType.FallingDown,
	Enum.HumanoidStateType.Ragdoll,
	Enum.HumanoidStateType.Dead,
	Enum.HumanoidStateType.Physics
}
local v2 = { Enum.HumanoidStateType.GettingUp }
local RagdollController = { IsRagdolled = false }

function RagdollController:Ragdoll()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid and humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
		for _, v3 in v2 do
			humanoid:SetStateEnabled(v3, false)
		end

		humanoid:ChangeState(Physics)
		RagdollController.IsRagdolled = true
	end
end

function RagdollController:UnRagdoll()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		for _, v3 in v2 do
			humanoid:SetStateEnabled(v3, true)
		end

		if humanoid:GetState() == Physics then
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end

	RagdollController.IsRagdolled = false
end

function RagdollController.ToggleRagdoll(_)
	if RagdollController.IsRagdolled then
		RagdollController:UnRagdoll()
	else
		RagdollController:Ragdoll()
	end
end

function RagdollController.Init(_) end

function RagdollController.Start(_)
	client("Ragdoll").ClientSetRagdoll:Connect(function(flag: boolean)
		if flag then
			RagdollController:Ragdoll()
		else
			RagdollController:UnRagdoll()
		end
	end)
	UserInputService.InputBegan:Connect(function(_, gameProcessed)
		if not RunService:IsStudio() then
			return
		end

		if gameProcessed then
		end
	end)
	RunService.PreSimulation:Connect(function()
		local character = LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")

		if not (humanoid and animator) then
			return
		end

		local state = humanoid:GetState()
		local enabled = not table.find(v, state)

		for _, v3 in character:QueryDescendants("AnimationConstraint:not(#Root)") do
			v3.Enabled = enabled
		end

		local v3

		if character:FindFirstChild("UpperTorso") == nil then
			v3 = character:FindFirstChild("Torso") ~= nil
		else
			v3 = false
		end

		if v3 then
			for _, descendant in character:GetDescendants() do
				if descendant:IsA("Motor6D") then
					if descendant.Name ~= "RootJoint" then
						descendant.Enabled = enabled
					end
				elseif descendant:IsA("BallSocketConstraint") and descendant.Name == "R6RagdollJoint" then
					descendant.Enabled = not enabled
				end
			end
		end

		if RagdollController.IsRagdolled and humanoid:GetState() ~= Enum.HumanoidStateType.Dead then
			humanoid:ChangeState(Physics)
			humanoid.Jump = false
		end
	end)
end

return RagdollController