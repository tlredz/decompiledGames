local LocalPlayer = game.Players.LocalPlayer
local BuggedAssetsDetector = require(game.ReplicatedStorage.CatalogModule.ItemDetailsFetcher.BuggedAssetsDetector)
local ModalPrompt = require(game.ReplicatedStorage.Modules.UI.ModalPrompt)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local TweenService = game:GetService("TweenService")
local warning = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("BuggedAssetDetector"):WaitForChild("Warning")
local dismiss = warning:WaitForChild("Dismiss")
local v = {}
local v2 = nil
local v3 = nil

local function GetIdsKey(p) -- 2 equivalent calls inferred from this helper
	local clone = table.clone(p)
	table.sort(clone)
	return table.concat(clone, ",")
end

local count = 0

local function UpdateWarningVisibility(p)
	if not game.ReplicatedStorage.Events.ClientGetSetting:Invoke("BuggedAssetNotifications") then
		warning.Visible = false
		return
	end

	count += 1
	local v4 = count
	local buggedAssetIds = BuggedAssetsDetector:GetBuggedAssetIds(p)

	if v4 == count then
		v = buggedAssetIds
		local idsKey = GetIdsKey(buggedAssetIds) -- inferred equivalent call
		warning.Visible = #buggedAssetIds > 0 and idsKey ~= v2

		if warning.Visible and idsKey ~= v3 then
			v3 = idsKey
			Analytics.Log("BuggedAssetDetected", {
				Action = "Detected",
				Count = Analytics.Bucket(#buggedAssetIds)
			})
		end
	end
end

dismiss.Activated:Connect(function()
	v2 = GetIdsKey(v) -- inferred equivalent call
	warning.Visible = false
	Analytics.Log("BuggedAssetDetected", {
		Action = "Dismissed",
		Count = Analytics.Bucket(#v)
	})
end)
local backgroundTransparency = warning.BackgroundTransparency
warning.MouseEnter:Connect(function()
	TweenService:Create(warning, TweenInfo.new(0.15), { BackgroundTransparency = 0.1 }):Play()
end)
warning.MouseLeave:Connect(function()
	TweenService:Create(warning, TweenInfo.new(0.15), {
		BackgroundTransparency = backgroundTransparency
	}):Play()
end)
local v4 = false
warning.Activated:Connect(function()
	local v5 = v[1]

	if not v5 or v4 then
		return
	end

	v4 = true
	ModalPrompt.Prompt({
		Title = "Bugged item",
		Text = "This item is no longer on the Roblox catalog, may not be purchasable or work correctly.\nWould you like to unequip it?",
		Image = `rbxthumb://type=Asset&id={v5}&w=420&h=420`,
		Buttons = {
			{ Text = "Keep" },
			{
				Text = "Unequip",
				OnClick = function()
					local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
					CatalogModule:TakeOffItem(v5, Enum.AvatarItemType.Asset)
					Analytics.Log("BuggedAssetDetected", {
						Action = "Unequipped",
						Count = Analytics.Bucket(#v)
					})
				end
			}
		}
	})
	v4 = false
end)

local function OnCharacterAdded(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.ApplyDescriptionFinished:Connect(function(p)
		UpdateWarningVisibility(p)
	end)
	task.defer(function()
		UpdateWarningVisibility(humanoid:GetAppliedDescription())
	end)
end

LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)

if LocalPlayer.Character then
	OnCharacterAdded(LocalPlayer.Character)
end