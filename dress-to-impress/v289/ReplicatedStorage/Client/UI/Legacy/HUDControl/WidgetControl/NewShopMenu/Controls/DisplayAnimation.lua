local DisplayAnimation = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local InventoryUtil = require(ReplicatedStorage.Utilities.InventoryUtil)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local Item = require(ReplicatedStorage.Content.Item.Item)
local Registry2 = require(ReplicatedStorage.Content.Poses.Registry)
local pages = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Shop"):WaitForChild("Background"):WaitForChild("Pages")
local poseRigs = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("PoseRigs")
local v = {
	Female = poseRigs:WaitForChild("FemaleRig"),
	Male = poseRigs:WaitForChild("MaleRig"),
	Mermaid = poseRigs:WaitForChild("MermaidRig")
}
local v2 = DataController:WaitForMyReplica()
local allWithType = Registry:GetAllWithType(Item.Type.WalkPack)
Registry:GetAllWithType(Item.Type.PosePack)
local v3 = nil
DisplayAnimation.ChosenPackType = "PosePack"
DisplayAnimation.ChosenPack = ""
DisplayAnimation.AnimationIndex = 1
DisplayAnimation.AnimationList = {}
DisplayAnimation.OldAnimation = nil

function DisplayAnimation.playAnimation(list)
	if DisplayAnimation.OldAnimation then
		DisplayAnimation.OldAnimation:Stop()
	end

	list[2].Looped = true
	list[2]:Play()
	list[2].Priority = Enum.AnimationPriority.Action4
	DisplayAnimation.OldAnimation = list[2]
end

function DisplayAnimation.displayWalkPackOptions(p: string)
	pages.Packs.Info.WalkOptions.Visible = InventoryUtil.HasItem(v2.Data.Inventory, p)
	pages.Packs.Info.WalkOptions.Idle.Label.Text = v2.Data.EquippedIdle == p and "Unequip Idle" or "Equip Idle"
	pages.Packs.Info.WalkOptions.Walk.Label.Text = v2.Data.EquippedWalk == p and "Unequip Walk" or "Equip Walk"

	if not allWithType[p].Metadata.Animations.Jump then
		pages.Packs.Info.WalkOptions.Jump.Visible = false
		return
	end

	pages.Packs.Info.WalkOptions.Jump.Visible = true
	pages.Packs.Info.WalkOptions.Jump.Label.Text = v2.Data.EquippedJump == p and "Unequip Jump" or "Equip Jump"
end

function DisplayAnimation.SetLabelText(p: string)
	local packs = pages:WaitForChild("Packs")
	packs.Info.PackIndex.Text = (p == "Idle" and 1 or 2) .. "/2 - " .. p
end

function DisplayAnimation:updateAnimLabel()
	if not self:IsA("TextLabel") then
		return
	end

	self.Text = DisplayAnimation.AnimationIndex .. "/" .. #DisplayAnimation.AnimationList .. " - " .. DisplayAnimation.AnimationList[DisplayAnimation.AnimationIndex][1]
end

function DisplayAnimation.display(chosenPack: string, p: string, flag: boolean?, name: string?)
	if p == "WalkPack" and not flag then
		DisplayAnimation.displayWalkPackOptions(chosenPack)
	else
		pages.Packs.Info.WalkOptions.Visible = false
	end

	local v4 = DisplayAnimation
	local chosenPackType

	if flag then
		chosenPackType = DisplayAnimation.ChosenPackType or p
	else
		chosenPackType = p
	end

	v4.ChosenPackType = chosenPackType
	DisplayAnimation.ChosenPack = chosenPack
	local info = (flag and pages:WaitForChild("Featured") or pages:WaitForChild("Packs")).Info
	local packName = info.PackName

	if not name then
		if p == "WalkPack" then
			name = allWithType[chosenPack].Name or chosenPack
		else
			name = chosenPack
		end
	end

	packName.Text = name

	if info:FindFirstChild("PackIndex") then
		info.PackIndex.Visible = p == "PosePack" or p == "WalkPack"
	end

	DisplayAnimation.AnimationIndex = 1

	for _, v5 in DisplayAnimation.AnimationList do
		local v6 = v5[2]
		v6:Stop()
		v6:Destroy()
	end

	table.clear(DisplayAnimation.AnimationList)
	DisplayAnimation.OldAnimation = nil

	if v3 then
		v3.Parent = poseRigs
	end

	local female = v.Female

	if chosenPack == "Masculine Pose Pack" then
		female = v.Male
	elseif chosenPack == "Mermaid Pose Pack" then
		female = v.Mermaid
	end

	female.Parent = info.ViewportFrame.WorldModel
	v3 = female

	if p == "PosePack" then
		for _, v5 in Registry2:GetAll() do
			if not (v5.Metadata and v5.Metadata.PosePack and v5.Metadata.PosePack == chosenPack) then
				continue
			end

			local animation = Instance.new("Animation")
			animation.AnimationId = v5.Animation or v5.Animations.WomanWoman[1].AnimationId
			table.insert(DisplayAnimation.AnimationList, { v5.Name, female.Humanoid:LoadAnimation(animation) })
		end
	elseif p == "WalkPack" then
		local v5 = allWithType[chosenPack]

		if v5.Metadata and v5.Metadata.Animations then
			for k, animation in pairs(v5.Metadata.Animations) do
				local animation2 = Instance.new("Animation")
				animation2.AnimationId = animation
				table.insert(DisplayAnimation.AnimationList, { k, female.Humanoid:LoadAnimation(animation2) })
			end
		end
	end

	DisplayAnimation.playAnimation(DisplayAnimation.AnimationList[1])

	if info:FindFirstChild("PackIndex") and p == "PosePack" then
		DisplayAnimation.updateAnimLabel(info.PackIndex)
	end
end

return DisplayAnimation