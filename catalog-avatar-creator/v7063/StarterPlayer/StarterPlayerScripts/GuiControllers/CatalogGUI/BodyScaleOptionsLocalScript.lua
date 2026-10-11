local LocalPlayer = game.Players.LocalPlayer
local CollectionService = game:GetService("CollectionService")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local catalogGUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CatalogGUI")
local bodyScale = catalogGUI:WaitForChild("Holder"):WaitForChild("Main"):WaitForChild("Catalog"):WaitForChild("MainFrames"):WaitForChild("BodyScale")
local sizeInput = bodyScale:WaitForChild("SizeInput")
local amount = sizeInput:WaitForChild("Amount")
sizeInput.Visible = false
local flag = false

local function PromptSwitchToR15ForScaling() -- 1 equivalent call inferred from this helper
	if flag then
		return
	end

	flag = true
	CatalogModule:EnsureR15("Body scaling only works on R15. Update your body type to R15 to use the scaling options.")
	flag = false
end

local rigChanger = bodyScale:WaitForChild("RigSelectionHolder"):WaitForChild("RigChanger")
rigChanger:GetAttributeChangedSignal("Value"):Connect(function()
	local value = rigChanger:GetAttribute("Value")
	local rigType = Enum.HumanoidRigType[value or "R15"]

	if LocalPlayer.Character.Humanoid.RigType ~= rigType then
		game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
			Action = "ChangeRig",
			RigType = rigType
		})
	end
end)
local scaleLimits = CatalogModule:GetScaleLimits()

for _, child in pairs(bodyScale:GetChildren()) do
	if not child:GetAttribute("PropertyName") then
		continue
	end

	local scaleLimit = scaleLimits[child:GetAttribute("PropertyName")]

	if not scaleLimit then
		continue
	end

	child:SetAttribute("Min", scaleLimit.Min * 100)
	child:SetAttribute("Max", scaleLimit.Max * 100)
	child:SetAttribute("UpdatedLimits", true)
end

local CatalogGuiRemote = game.ReplicatedStorage.Events.CatalogGuiRemote

local function roundTo(p, increment) -- 2 equivalent calls inferred from this helper
	return math.floor(p / increment + 0.5) * increment
end

local function ApplySliderPropertyOnServer(instance)
	if not (LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") and LocalPlayer.Character.Humanoid.RigType ~= Enum.HumanoidRigType.R6) then
		return
	end

	local propertyName = instance:GetAttribute("PropertyName")
	local v = instance:GetAttribute("Value") / 100

	if propertyName == nil or LocalPlayer.Character.Humanoid:GetAppliedDescription()[propertyName] == v then
		return
	end

	CatalogGuiRemote:InvokeServer({
		Action = "UpdateHumanDescProperties",
		Properties = { [propertyName] = v }
	})
end

local v = false

for _, instance in pairs(bodyScale:GetChildren()) do
	if not CollectionService:HasTag(instance, "Slider") then
		continue
	end

	local v2 = instance
	instance:GetAttributeChangedSignal("Value"):Connect(function()
		if
			LocalPlayer.Character
			and LocalPlayer.Character:FindFirstChild("Humanoid")
			and LocalPlayer.Character.Humanoid.RigType == Enum.HumanoidRigType.R6
		then
			if not (v or LocalPlayer:GetAttribute("IsChangingRig")) then
				task.defer(PromptSwitchToR15ForScaling)
			end
		else
			local humanoid = catalogGUI:WaitForChild("Holder"):WaitForChild("AvatarPreview"):WaitForChild("ViewportHolder"):FindFirstChildWhichIsA(
				"Humanoid",
				true
			)

			if humanoid then
				local appliedDescription = humanoid:GetAppliedDescription()
				appliedDescription[v2:GetAttribute("PropertyName")] = v2:GetAttribute("Value") / 100
				humanoid:ApplyDescription(appliedDescription, Enum.AssetTypeVerification.Always)
			end
		end
	end)
	local v3 = instance
	instance:GetAttributeChangedSignal("Dragging"):Connect(function()
		if not (v3:GetAttribute("Dragging") or v) then
			ApplySliderPropertyOnServer(v3)
		end
	end)
	local v4 = instance
	instance:GetAttributeChangedSignal("Value"):Connect(function()
		if not (v4:GetAttribute("Dragging") or v) then
			ApplySliderPropertyOnServer(v4)
		end
	end)
end

local v2 = {
	HeightScale = 1,
	WidthScale = 1,
	DepthScale = 1,
	HeadScale = 1,
	BodyTypeScale = 0,
	ProportionScale = 0
}
bodyScale:WaitForChild("RigSelectionHolder"):WaitForChild("ResetAllScales").Activated:Connect(function()
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		PromptSwitchToR15ForScaling() -- inferred equivalent call
	else
		local appliedDescription = humanoid:GetAppliedDescription()
		local properties = {}
		v = true

		for _, child in pairs(bodyScale:GetChildren()) do
			if not (CollectionService:HasTag(child, "Slider") and v2[child:GetAttribute("PropertyName")]) then
				continue
			end

			local propertyName = child:GetAttribute("PropertyName")
			local v3 = roundTo(v2[propertyName] * 100, child:GetAttribute("Increment") or 1) -- inferred equivalent call
			local min = child:GetAttribute("Min")
			local max = child:GetAttribute("Max")

			if min and max then
				v3 = math.clamp(v3, min, max)
			end

			child:SetAttribute("Value", v3)

			if appliedDescription[propertyName] ~= v3 / 100 then
				properties[propertyName] = v3 / 100
			end
		end

		v = false

		if next(properties) then
			CatalogGuiRemote:InvokeServer({
				Action = "UpdateHumanDescProperties",
				Properties = properties
			})
		end
	end
end)

function UpdateSlidersToNewOutfitScales(p)
	local v3 = p or LocalPlayer.Character:WaitForChild("Humanoid"):WaitForChild("HumanoidDescription", 1)

	if not v3 then
		return
	end

	v = true

	for _, child in pairs(bodyScale:GetChildren()) do
		if CollectionService:HasTag(child, "Slider") then
			child:SetAttribute(
				"Value",
				roundTo(v3[child:GetAttribute("PropertyName")] * 100, child:GetAttribute("Increment")) -- inferred equivalent call
			)
		end
	end

	v = false
end

function OnCharacterAdded(instance)
	instance:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(p)
		UpdateSlidersToNewOutfitScales(p)
	end)
	UpdateSlidersToNewOutfitScales()
	rigChanger:SetAttribute("Value", instance.Humanoid.RigType.Name)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character)
end

task.defer(function()
	if not game.ReplicatedStorage.Events.GetIsVIPServer:InvokeServer() then
		return
	end

	sizeInput.Visible = true
	amount.FocusLost:Connect(function(_)
		if amount.Text == "" then
			return
		end

		local v3 = tonumber(string.match(amount.Text, "%d*%.?%d+"))

		if v3 and v3 > 0 then
			game.ReplicatedStorage.Events.SetCharacterSizeRemoteEvent:FireServer(v3)
		else
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire("<font color=\"#ff0000\">[Error]:</font> Size must be a number greater than 0.")
		end
	end)
end)