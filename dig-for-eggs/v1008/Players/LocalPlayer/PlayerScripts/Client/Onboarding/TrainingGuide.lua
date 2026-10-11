local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TrainingUpgradeConfig = require(ReplicatedStorage.Shared.TrainingUpgradeConfig)
local Owner = require(script.Parent.Parent.TrainingUpgrades.Owner)
local Menu = require(script.Parent.Parent.UI.Menu)
local v = nil
local v2 = nil
local v3 = nil

local function center(surfaceGui, buyWithCash)
	local absoluteSize = surfaceGui.AbsoluteSize
	local absoluteSize2 = buyWithCash.AbsoluteSize

	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 or absoluteSize2.X <= 0 or absoluteSize2.Y <= 0 then
		return nil
	end

	local v4 = buyWithCash.AbsolutePosition + absoluteSize2 * 0.5 - surfaceGui.AbsolutePosition
	local adornee = surfaceGui.Adornee
	return adornee.CFrame:PointToWorldSpace((Vector3.new(
		(0.5 - v4.X / absoluteSize.X) * adornee.Size.X,
		(0.5 - v4.Y / absoluteSize.Y) * adornee.Size.Y,
		-adornee.Size.Z / 2
	)))
end

local function usable(parent, surfaceGui)
	while parent and parent ~= surfaceGui do
		if parent:IsA("GuiObject") and not (parent.Visible and parent.Interactable) then
			return false
		else
			parent = parent.Parent
		end
	end

	return parent == surfaceGui
end

return {
	get = function(instance)
		local tutorialRunId = instance:GetAttribute("TutorialRunId")
		local assignedPlotIndex = instance:GetAttribute("AssignedPlotIndex")

		if tutorialRunId ~= v or assignedPlotIndex ~= v2 then
			v = tutorialRunId
			v2 = assignedPlotIndex
			v3 = nil
		end

		if instance:GetAttribute("TutorialStage") ~= "Done" or instance:GetAttribute("TrainingLevel") ~= 1 then
			v3 = nil
			return nil
		end

		if instance:GetAttribute("CurrenciesReady") ~= true then
			return nil
		end

		local offer = TrainingUpgradeConfig.offer(1)

		if not offer or (instance:GetAttribute("Cash") or 0) < offer.CashCost then
			v3 = nil
			return nil
		end

		if not v3 and instance:GetAttribute("AfkTraining") ~= true or Menu.isAnyOpen() then
			return nil
		end

		local playerGui = instance.PlayerGui
		local offlineMenu = playerGui:FindFirstChild("OfflineMenu")

		if offlineMenu and offlineMenu.Enabled then
			return nil
		end

		for _, surfaceGui in playerGui:GetChildren() do
			if not (surfaceGui:IsA("SurfaceGui") and surfaceGui.Name == TrainingUpgradeConfig.SignTag and surfaceGui.Enabled and surfaceGui.Active) then
				continue
			end

			if surfaceGui.Face ~= Enum.NormalId.Front then
				continue
			end

			local adornee = surfaceGui.Adornee

			if not (adornee and adornee:IsA("BasePart") and Owner.get(adornee) == instance) then
				continue
			end

			local buyWithCash = surfaceGui:FindFirstChild("BuyWithCash", true)

			if not (buyWithCash and buyWithCash:IsA("GuiButton") and usable(buyWithCash, surfaceGui)) then
				continue
			end

			local position = center(surfaceGui, buyWithCash)

			if not position then
				continue
			end

			v3 = { Sign = adornee, Position = position }
			return { Text = "Train faster", Position = position, Highlight = buyWithCash }
		end

		if v3 and not v3.Sign:IsDescendantOf(workspace) then
			return { Text = "Train faster", Position = v3.Position }
		end

		return nil
	end
}