local ToggleController = {}
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local Controllers = ReplicatedStorage.Client.Controllers
local Packages = ReplicatedStorage.Packages
local Utilities = ReplicatedStorage.Utilities
local DataController = require(Controllers.DataController)
local Janitor = require(Packages.Janitor)
local Signal = require(Packages.Signal)
local GetRemoteEvent = require(Utilities.GetRemoteEvent)
local Sound = require(Utilities.Sound)
local Player = require(Utilities.Player)
local LocalPlayer = Players.LocalPlayer
local colorWindow = Player.GetPlayerGui():WaitForChild("Color Window")
local toggles = colorWindow:WaitForChild("Main"):WaitForChild("Sections"):WaitForChild("Toggles")
local Toggle = ReplicatedStorage.Assets.UI.Templates.Toggle
local Template = Toggle.Template
local Template_Image = Toggle.Template_Image
local Template_SubToggles = Toggle.Template_SubToggles
local Template_SwapToggles = Toggle.Template_SwapToggles
local SelectionMark = Toggle:WaitForChild("SelectionMark")
local remoteEvent = GetRemoteEvent("DressUpToggle")
local maid = Janitor.new()
local maid2 = Janitor.new()
local v = Signal.new()
local v2 = {
	uiGridLayout = Toggle:WaitForChild("OnlySubToggles"),
	uiListLayout = toggles.Extra.SubToggles.UIListLayout,
	padding = toggles.Extra.SubToggles["! Padding"]
}
local v3 = {}
local v4 = {}
local clones = {}
TweenInfo.new(0.5, Enum.EasingStyle.Quint)
local toggleIndex = 0
local v5 = 1
local skinIndex = nil
local v6 = nil

local function FireEvent(p: string) -- 7 equivalent calls inferred from this helper
	remoteEvent:FireServer(p, toggleIndex, v3, nil, nil, v4, skinIndex)
end

local flag = false

local function CheckForDB() -- 6 equivalent calls inferred from this helper
	if flag then
		warn(flag)
		return
	end

	flag = true
	task.delay(0.2, function()
		flag = false
	end)
	return true
end

local function UnlockCheck(p: string, p2: string) -- 2 equivalent calls inferred from this helper
	local myReplica = DataController:GetMyReplica()
	return myReplica and myReplica.Data.Toggles[p] and table.find(myReplica.Data.Toggles[p], p2) and true or false
end

local function ToggleButton(visible: boolean) -- 1 equivalent call inferred from this helper
	colorWindow.Main.SideButtons.Toggles.Visible = visible
end

local function CleanupOldToggles()
	for _, guiObject in toggles:GetDescendants() do
		if not (guiObject.Parent == toggles.Toggles or guiObject.Parent == toggles.Extra.SubToggles or guiObject.Parent == toggles.Extra.SwapToggles or guiObject.Parent == toggles.SkinToggles.Toggles) then
			continue
		end

		if not ((guiObject:IsA("Frame") or guiObject:IsA("TextButton")) and guiObject.Name ~= "! Padding") then
			continue
		end

		guiObject:Destroy()
	end
end

local function SetupLayout(data)
	v2.uiGridLayout.CellSize = UDim2.fromScale(0.483, 0.153)

	if data.Skins then
		toggles.SkinToggles.Visible = true
		toggles.Extra.Visible = false
		toggles.Toggles.Visible = false
	elseif (data.SubToggles or data.SwapToggles) and data.Toggles[2] == nil then
		toggles.Toggles.Visible = false
		toggles.Extra.Visible = true
		toggles.SkinToggles.Visible = false
		toggles.Extra.Size = UDim2.fromScale(0.909, 0.937)
		Template_SubToggles.Size = UDim2.fromScale(0.853, 0.144)
		Template_SwapToggles.Size = UDim2.fromScale(0.853, 0.267)
	elseif (data.SubToggles or data.SwapToggles) and data.Toggles[2] ~= nil then
		toggles.Toggles.Visible = true
		toggles.Extra.Visible = true
		toggles.SkinToggles.Visible = false
		toggles.Toggles.Size = UDim2.fromScale(0.968, 0.49)
		toggles.Extra.Size = UDim2.fromScale(0.968, 0.49)
		Template_SubToggles.Size = UDim2.fromScale(0.907, 0.297)
		Template_SwapToggles.Size = UDim2.fromScale(0.907, 0.549)
	elseif data.SubToggles == nil or data.SwapToggles == nil then
		toggles.Toggles.Visible = true
		toggles.Extra.Visible = false
		toggles.SkinToggles.Visible = false
		toggles.Toggles.Size = UDim2.fromScale(0.909, 0.937)
	end

	toggles.Extra.SubToggles.Visible = data.SubToggles and true or false
	toggles.Extra.SwapToggles.Visible = data.SwapToggles and true or false

	if data.SubToggles and data.SwapToggles == nil and data.Toggles[2] == nil then
		v2.uiGridLayout.Parent = toggles.Extra.SubToggles
		v2.padding.Parent = Toggle
		v2.uiListLayout.Parent = Toggle
		toggles.Extra.SubToggles.Size = UDim2.fromScale(1, 1)
	elseif data.SubToggles and data.SwapToggles == nil and data.Toggles[2] then
		v2.uiGridLayout.Parent = toggles.Extra.SubToggles
		v2.uiGridLayout.CellSize = UDim2.fromScale(0.32, 0.3)
		v2.uiGridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
		v2.padding.Parent = Toggle
		v2.uiListLayout.Parent = Toggle
		toggles.Extra.SubToggles.Size = UDim2.fromScale(1, 1)
	else
		v2.uiGridLayout.Parent = Toggle
		v2.padding.Parent = toggles.Extra.SubToggles
		v2.uiListLayout.Parent = toggles.Extra.SubToggles
		toggles.Extra.SubToggles.Size = UDim2.fromScale(0.5, 1)
	end
end

local function HandleToggleLayout(toggles2, toggles3)
	if toggles3.DisplayImage then
		local v7 = {
			x = #toggles3 >= 9 and 0.3 or #toggles3 >= 7 and 0.459 or #toggles3 >= 3 and 0.31 or 0.93,
			y = #toggles3 >= 9 and 0.29 or #toggles3 >= 7 and 0.19 or #toggles3 >= 4 and 0.634 or #toggles3 == 3 and 0.761 or 0.375
		}
		toggles2.UIGridLayout.CellSize = UDim2.fromScale(v7.x, v7.y)
		local v8 = {
			x = #toggles3 >= 9 and 0.025 or #toggles3 >= 7 and 0.036 or #toggles3 >= 4 and 0.033 or #toggles3 == 3 and 0.016 or 1,
			y = #toggles3 >= 9 and 0.035 or #toggles3 >= 7 and 0.055 or #toggles3 >= 4 and 0.067 or #toggles3 == 3 and 0.04 or 0.07
		}
		toggles2.UIGridLayout.CellPadding = UDim2.fromScale(v8.x, v8.y)
	else
		local v7 = {
			x = #toggles3 >= 9 and 0.3 or #toggles3 >= 4 and 0.459 or 0.93,
			y = #toggles3 >= 9 and 0.29 or #toggles3 >= 7 and 0.19 or #toggles3 >= 5 and 0.26 or #toggles3 == 4 and 0.35 or #toggles3 == 3 and 0.25 or 0.375
		}
		toggles2.UIGridLayout.CellSize = UDim2.fromScale(v7.x, v7.y)
		local v8 = {
			x = #toggles3 >= 9 and 0.025 or #toggles3 >= 4 and 0.036 or 1,
			y = #toggles3 >= 9 and 0.035 or #toggles3 >= 7 and 0.055 or #toggles3 >= 5 and 0.063 or #toggles3 == 4 and 0.08 or 0.07
		}
		toggles2.UIGridLayout.CellPadding = UDim2.fromScale(v8.x, v8.y)
	end
end

local function GenerateToggleButton(flag2: boolean?, item) -- 1 equivalent call inferred from this helper
	local clone = (flag2 and Template_Image or Template):Clone()

	if clone:FindFirstChild("ImageLabel") then
		clone.ImageLabel.Image = item.DisplayText
		return clone
	end

	clone.TextLabel.Text = item.DisplayText
	return clone
end

local function SetupToggles(childName: string, toggles2, displayImage: boolean?)
	for k, item in toggles2 do
		if item.Locked then
			local displayText = item.DisplayText
			local myReplica = DataController:GetMyReplica()

			if not (myReplica and myReplica.Data.Toggles[childName] and table.find(myReplica.Data.Toggles[childName], displayText)) then
				continue
			end
		end

		local parent = GenerateToggleButton(displayImage, item) -- inferred equivalent call
		parent.Parent = toggles.Toggles

		if k == toggleIndex then
			SelectionMark.UICorner.CornerRadius = parent.UICorner.CornerRadius
			SelectionMark.Parent = parent
		end

		local v7 = k
		local v8 = item
		maid:Add(parent.MouseButton1Click:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if not CheckForDB() then -- inferred equivalent call
				return
			end

			SelectionMark.UICorner.CornerRadius = parent.UICorner.CornerRadius
			SelectionMark.Parent = parent
			toggleIndex = v7
			v:Fire()
			FireEvent(childName) -- inferred equivalent call

			if v8.SubToggles then
				for _, frame in toggles.Extra.SubToggles:GetChildren() do
					if frame:IsA("Frame") then
						frame.Visible = table.find(v8.SubToggles, frame.Name) and true or false
					end
				end
			end
		end), "Disconnect")
	end
end

local function SetupSubToggles(childName: string, data, smallSubToggleTemplate: boolean?, toggleIndex2: number)
	for k, subToggle in data.SubToggles do
		if subToggle.Locked then
			local myReplica = DataController:GetMyReplica()

			if not (myReplica and myReplica.Data.Toggles[childName] and table.find(myReplica.Data.Toggles[childName], k)) then
				continue
			end
		end

		v3[k] = "Off"
		local clone = Template_SubToggles:Clone()
		clone.Size = smallSubToggleTemplate and UDim2.fromScale(0.675, 0.484) or Template_SubToggles.Size
		clone.b.TextLabel.Text = string.gsub(k, "_", " ")
		clone.Name = k
		clone.Parent = toggles.Extra.SubToggles

		if data.Toggles[toggleIndex2].SubToggles then
			clone.Visible = table.find(data.Toggles[toggleIndex2].SubToggles, k) and true or false
		end

		local flag2 = false
		local v7

		if v6:GetAttribute("SubToggle" .. k) then
			v3[k] = v6:GetAttribute("SubToggle" .. k)
			v7 = v3[k] == "On"
			clone.b.Button.Transparency = v7 and 0 or 0.45
		else
			v7 = true
		end

		local v8 = k
		maid:Add(clone.b.Button.MouseButton1Click:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if flag2 then
				return
			end

			flag2 = true
			v7 = not v7
			clone.b.Button.Transparency = v7 and 0 or 0.45
			v3[v8] = v7 and "On" or "Off"
			FireEvent(childName) -- inferred equivalent call
			task.wait(0.15)
			flag2 = false
		end), "Disconnect")
	end
end

local function SetupSwapToggles(childName: string, toggles2)
	v5 = 1

	local function updateVisual(clone, p, p2) -- 2 equivalent calls inferred from this helper
		v4[p].index = v5

		if p2[v5] then
			clone.Ovre.Label.Text = string.split(p2[v5], " ")[1]
		end
	end

	for k, item in toggles2 do
		if not item.SwapToggles then
			continue
		end

		for k2, swapToggle in item.SwapToggles do
			local v7 = {}

			for _, option in swapToggle.options do
				if type(option) == "table" then
					if option.Locked and UnlockCheck(childName, option.Name) then -- inferred equivalent call
						table.insert(v7, option.Name)
					end
				else
					table.insert(v7, option)
				end
			end

			v4[k2] = { ofType = swapToggle.displayName, index = v5 }
			local clone = Template_SwapToggles:Clone()
			clone.Label.Text = swapToggle.displayName

			if v7[toggleIndex] then
				clone.Ovre.Label.Text = string.split(v7[toggleIndex], " ")[1]
			end

			local v8 = k2
			maid:Add(clone.Ovre.Left.MouseButton1Click:Connect(function()
				if not CheckForDB() then -- inferred equivalent call
					return
				end

				v5 = v5 - 1 > 0 and v5 - 1 or #v7
				updateVisual(clone, v8, v7) -- inferred equivalent call
				FireEvent(childName) -- inferred equivalent call
			end), "Disconnect")
			local v9 = k2
			maid:Add(clone.Ovre.Right.MouseButton1Click:Connect(function()
				if not CheckForDB() then -- inferred equivalent call
					return
				end

				v5 = v5 + 1 <= #v7 and v5 + 1 or 1
				updateVisual(clone, v9, v7) -- inferred equivalent call
				FireEvent(childName) -- inferred equivalent call
			end), "Disconnect")
			clones[k] = clone
			clone.Visible = k == toggleIndex
			clone.Parent = toggles.Extra.SwapToggles
		end
	end
end

local function UpdateSkinSubToggles(p: string, p2)
	local skinToggles = toggles.SkinToggles
	SelectionMark.Parent = Toggle

	for _, button in skinToggles.Toggles:GetChildren() do
		if button:IsA("GuiButton") then
			button:Destroy()
		end
	end

	maid2:Cleanup()
	local toggles2 = p2.Skins[skinIndex].Toggles

	for k, toggle in toggles2 do
		local clone = Template:Clone()

		if clone:FindFirstChild("ImageLabel") then
			clone.ImageLabel.Image = toggle.DisplayText
		else
			clone.TextLabel.Text = toggle.DisplayText
		end

		clone.Parent = skinToggles.Toggles

		if k == toggleIndex then
			SelectionMark.UICorner.CornerRadius = clone.UICorner.CornerRadius
			SelectionMark.Parent = clone
		end

		local v7 = k
		maid2:Add(clone.MouseButton1Click:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if not CheckForDB() then -- inferred equivalent call
				return
			end

			SelectionMark.UICorner.CornerRadius = clone.UICorner.CornerRadius
			SelectionMark.Parent = clone
			toggleIndex = v7
			v:Fire()
			FireEvent(p) -- inferred equivalent call
		end), "Disconnect")
	end

	HandleToggleLayout(skinToggles.Toggles, toggles2)
end

local function SetupSkinToggles(childName: string, data, skinDisplayName: string?)
	local skinToggles = toggles.SkinToggles
	local v7 = {}

	if skinDisplayName then
		skinToggles.SkinControl.Label.Text = skinDisplayName
	else
		skinToggles.SkinControl.Label.Text = "Skins"
	end

	local function updateVisual() -- 3 equivalent calls inferred from this helper
		skinToggles.SkinControl.Ovre.Label.Text = data.Skins[skinIndex].displayName
	end

	for k, skin in data.Skins do
		if skin.Locked then
			if UnlockCheck(childName, skin.displayName) then -- inferred equivalent call
				table.insert(v7, k)
			end
		else
			table.insert(v7, k)
		end
	end

	updateVisual() -- inferred equivalent call
	maid:Add(skinToggles.SkinControl.Ovre.Left.MouseButton1Click:Connect(function()
		if not CheckForDB() then -- inferred equivalent call
			return
		end

		skinIndex = skinIndex - 1 > 0 and skinIndex - 1 or #v7
		updateVisual() -- inferred equivalent call
		UpdateSkinSubToggles(childName, data)
		FireEvent(childName) -- inferred equivalent call
	end), "Disconnect")
	maid:Add(skinToggles.SkinControl.Ovre.Right.MouseButton1Click:Connect(function()
		if not CheckForDB() then -- inferred equivalent call
			return
		end

		skinIndex = skinIndex + 1 <= #v7 and skinIndex + 1 or 1
		updateVisual() -- inferred equivalent call
		UpdateSkinSubToggles(childName, data)
		FireEvent(childName) -- inferred equivalent call
	end), "Disconnect")
	UpdateSkinSubToggles(childName, data)
end

function ToggleController.NewTarget(childName: string, data, p)
	SelectionMark.Parent = Toggle
	table.clear(clones)
	table.clear(v3)
	table.clear(v4)
	maid:Cleanup()
	maid2:Cleanup()
	local skinDisplayName

	if data.SkinDisplayName then
		skinDisplayName = data.SkinDisplayName
	end

	if data.Gendered then
		data = data[LocalPlayer.Character.Gender.Value]

		if data.Ignore then
			ToggleButton(false) -- inferred equivalent call
			return
		end
	end

	SetupLayout(data)
	CleanupOldToggles()
	local toggles2 = data.Toggles
	local subToggles = data.SubToggles
	local swapToggles = data.SwapToggles
	local skins = data.Skins
	local v7 = p or LocalPlayer.Character.EquippedAccessories:WaitForChild(childName)
	v6 = v7
	toggleIndex = v7:GetAttribute("ToggleIndex") or 1

	if subToggles then
		SetupSubToggles(childName, data, data.SmallSubToggleTemplate, toggleIndex)
	end

	if swapToggles then
		SetupSwapToggles(childName, toggles2)
	end

	if skins then
		skinIndex = v7:GetAttribute("SkinIndex") or 1
		SetupSkinToggles(childName, data, skinDisplayName)
	else
		skinIndex = nil
		HandleToggleLayout(toggles.Toggles, toggles2)
		SetupToggles(childName, toggles2, data.DisplayImage)
	end

	maid:Add(v:Connect(function()
		if #clones > 0 then
			for k, v8 in clones do
				v8.Visible = k == toggleIndex
			end
		end
	end), "Destroy")
end

return ToggleController