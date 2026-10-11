local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local WidgetHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("Spring"))
local TweenController = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("TweenController"))
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local InventoryController = require(ReplicatedStorage.Client.Controllers.InventoryController)
local NotificationController = require(ReplicatedStorage.Client.Controllers.NotificationController)
local Player = require(ReplicatedStorage.Utilities.Player)
require(ReplicatedStorage.Utilities.LazyLoadAnimation)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local String = require(ReplicatedStorage.Utilities.String)
local Sound = require(ReplicatedStorage.Utilities.Sound)
local InventoryUtil = require(ReplicatedStorage.Utilities.InventoryUtil)
local Registry = require(ReplicatedStorage.Content.Item.Registry)
local Item = require(ReplicatedStorage.Content.Item.Item)
local Registry2 = require(ReplicatedStorage.Content.Poses.Registry)
require(ReplicatedStorage.Content.Poses.Poses)
local MoonPlayer = require(ReplicatedStorage.LocalModules.MoonPlayer)
local PlayerModule = require(Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
local controls = PlayerModule:GetControls()
local PhotoMode = require(ReplicatedStorage.Client.UI.Legacy.HUDControl.WidgetControl.PhotoMode)
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local Emotes = ReplicatedStorage.Assets.UI.Legacy.Emotes
local emotes = playerGui:WaitForChild("Widgets"):WaitForChild("Emotes")
local poses = emotes:WaitForChild("MenuHolder"):WaitForChild("Poses")
emotes:SetAttribute("Active", false)
local scrollingFrame = poses:WaitForChild("ScrollingFrame")
local sort = poses:WaitForChild("Sort")
local close = emotes:WaitForChild("Close")
local searchbar = emotes:WaitForChild("Searchbar")
local CharacterAnimations = ReplicatedStorage:WaitForChild("CharacterAnimations")
local PackFromPoseTemplate = Emotes:WaitForChild("PackFromPoseTemplate")
local PackTemplate = Emotes:WaitForChild("PackTemplate")
local Template = Emotes:WaitForChild("Template")
local remoteEvent = GetRemoteEvent("PosePlayed")
Emotes:WaitForChild("PosePackIcon")
local remoteEvent2 = GetRemoteEvent("FavoritePose")
local v = DataController:WaitForMyReplica()
local remoteEvent3 = GetRemoteEvent("ChangeGender")
local remoteEvent4 = GetRemoteEvent("ClonePose")
local allWithType = Registry:GetAllWithType(Item.Type.PosePack)
local count = 0
local EmoteMenu = {}

for _, _ in allWithType do
	count += 1
end

GetRemoteEvent("ForcePlayPose")
local remoteEvent5 = GetRemoteEvent("EnableVFX")
local remoteEvent6 = GetRemoteEvent("ForcePlayPose")
local remoteEvent7 = GetRemoteEvent("CloneForceUnweld")
local remoteEvent8 = GetRemoteEvent("AddVFX")
local remoteEvent9 = GetRemoteEvent("RemoveVFX")
local remoteEvent10 = GetRemoteEvent("EmitVFX")
local remoteFunction = GetRemoteFunction("DuoPoseCheck")
local remoteEvent11 = GetRemoteEvent("ForcePose")
local remoteEvent12 = GetRemoteEvent("ForcePoseStop")
local remoteEvent13 = GetRemoteEvent("VFXMovement")
local v2 = { Name = nil, Anim = nil, Index = nil }
local v3 = {}
local name = "Solo"
local favoritePoses = v.Data.FavoritePoses or {}
local all = Registry2:GetAll()
local clones = {}
local dataLoadedChangedConnection = nil
local tweenInfo = TweenInfo.new(0.5)
local count2 = 0
local count3 = 0
local vfx = nil
local flag = false
local v4 = {}
local v5 = { Solo = {}, Duo = {} }
local v6 = {}
local v7 = {}
local v8 = { sort.Buttons.Favs, sort.Buttons.Shop, sort.Types.Duo, sort.Types.Solo }
local v9 = {}

local function getPackName(p)
	if not p then
		return
	end

	local v10

	if not (p.Metadata == nil or p.Metadata.PosePack == nil) then
		return p.Metadata.PosePack
	end

	return v10
end

local function resizeCanvas() -- 1 equivalent call inferred from this helper
	scrollingFrame.CanvasSize = UDim2.fromOffset(0, scrollingFrame.UIListLayout.AbsoluteContentSize.Y + 5)
end

local function cleanConnections() -- 1 equivalent call inferred from this helper
	for _, connection in v6 do
		connection:Disconnect()
	end

	v6 = {}
end

local function select(name2: string) -- 1 equivalent call inferred from this helper
	for _, v10 in v8 do
		local selected = v10:FindFirstChild("Selected")
		selected.Visible = name2 == v10.Name
	end
end

local function initSearchBar() -- 1 equivalent call inferred from this helper
	local textBox = searchbar:FindFirstChild("TextBox")
	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		local text = textBox.Text

		for _, v10 in clones do
			if allWithType[v10.Name] then
				local flag2 = false

				for _, frame in v10.ListHolder.List:GetChildren() do
					if not frame:IsA("Frame") then
						continue
					end

					if String.matchesSearchPattern(frame.Name, text) then
						frame.Visible = true
						flag2 = true
					else
						frame.Visible = false
					end
				end

				if flag2 then
					v10.Visible = true
					local v11 = v7[v10.Name]

					if v11 then
						v11.toggle(false)
						v11.toggle(true)
					end
				else
					v10.Visible = false
				end

				if String.containsOnlySpaces(text) and v7[v10.Name].userToggled == false then
					v7[v10.Name].toggle(false)
				end
			elseif String.matchesSearchPattern(v10.Name, text) then
				v10.Visible = true
			else
				v10.Visible = false
			end
		end
	end)
end

local v10 = nil
local name2 = nil
local v11 = false

local function ResetSelectedFrame()
	if v10 and v10:FindFirstChild("UIStroke") then
		v10.UIStroke.Color = Color3.fromRGB(255, 32, 214)
		v10.BackgroundColor3 = Color3.fromRGB(255, 83, 203)
		v10.UIStroke.UIGradient.Enabled = true
		v10 = nil
	end
end

local function HighlightFrame(p) -- 4 equivalent calls inferred from this helper
	v10 = p
	v10.UIStroke.Color = Color3.fromRGB(255, 255, 255)
	v10.UIStroke.UIGradient.Enabled = false
	v10.BackgroundColor3 = Color3.fromRGB(255, 179, 242)
	name2 = p.Name
end

local function cleanup() -- 2 equivalent calls inferred from this helper
	if vfx ~= nil then
		remoteEvent9:FireServer(vfx)
		vfx = nil
	end

	cleanConnections() -- inferred equivalent call
	ResetSelectedFrame()
end

local function playAnimation(data, flag2: boolean?, p)
	cleanup() -- inferred equivalent call

	if data then
		local index = data.Index

		if workspace.ActiveClones:FindFirstChild(LocalPlayer.Name) or LocalPlayer:GetAttribute("EDIT_MODE") then
			if data.Animations then
				remoteEvent7:FireServer(false)
				local v12, v13, _ = remoteFunction:InvokeServer(index, flag2)

				if not v12 then
					NotificationController:Notify(v13)
				end
			else
				remoteEvent7:FireServer(true)
				remoteEvent4:FireServer(data.Name, false, data.Metadata and data.Metadata.VFX)
				print("fired server!")

				if v11 and name2 ~= p.Name then
					HighlightFrame(p) -- inferred equivalent call
				else
					if not v11 and p then
						HighlightFrame(p) -- inferred equivalent call
					end

					v11 = not v11
				end
			end
		else
			local track = nil

			if data.Animations then
				local v12, v13, v14 = remoteFunction:InvokeServer(index, flag2)

				if v12 then
					if not v3[index] then
						v3[index] = {}
					end

					local v15 = v3[index][v13]

					if not v15 then
						v3[index][v13] = {}

						for i = 1, 2 do
							local track2 = LocalPlayer.Character.Humanoid:LoadAnimation(data.Animations[v13][i])
							track2.Looped = true
							track2.Priority = Enum.AnimationPriority.Action
							v3[index][v13][i] = track2
						end

						v15 = v3[index][v13]
					end

					v15[v14]:Play()
					track = v15[v14]
				else
					NotificationController:Notify(v13)
				end
			elseif data.Animation then
				if LocalPlayer:GetAttribute("PoseIndex") and LocalPlayer:GetAttribute("InPose") then
					remoteEvent12:FireServer()
				end

				track = v3[index]

				if not track then
					track = LocalPlayer.Character.Humanoid:LoadAnimation(data.LoadedAnimation)
					track.Looped = true
					track.Priority = Enum.AnimationPriority.Action
					v3[index] = track
				end
			end

			if track then
				if v2.Anim then
					v2.Anim:Stop()
				end

				if v2.Name == data.Name then
					v2 = {}
					return
				end

				if data.Metadata and data.Metadata.VFX ~= nil then
					remoteEvent8:FireServer(data.Metadata.VFX)
					vfx = data.Metadata.VFX
				end

				v2 = {}
				v2.Name = data.Name
				v2.Index = data.Index
				v2.Anim = track
				v2.Anim:Play()
				remoteEvent:FireServer(data.Name)
				local connection = v2.Anim:GetMarkerReachedSignal("EmitVFX"):Connect(function()
					remoteEvent10:FireServer(vfx)
				end)
				local connection2 = v2.Anim:GetMarkerReachedSignal("BeginVFX"):Connect(function()
					remoteEvent5:FireServer(vfx, true)
				end)
				local connection3 = v2.Anim:GetMarkerReachedSignal("StopVFX"):Connect(function()
					remoteEvent5:FireServer(vfx, false)
				end)
				table.insert(v6, connection)
				table.insert(v6, connection2)
				table.insert(v6, connection3)

				if p then
					HighlightFrame(p) -- inferred equivalent call
					local endedConnection = v2.Anim.Ended:Connect(function()
						ResetSelectedFrame()
					end)
					table.insert(v6, endedConnection)
				end
			end
		end
	else
		if v2.Index then
			for i, v12 in ipairs(v3) do
				v12:Stop()
				v3[i] = nil
			end
		end

		v2 = {}
	end
end

local function populate(p: string)
	for _, v12 in clones do
		v12:Destroy()
	end

	table.clear(clones)
	table.clear(v4)
	v10 = nil
	clones = {}
	v4 = {}
	count3 = 0

	local function createTile(p2, p3)
		local posePack

		if p2 then
			if not (p2.Metadata == nil or p2.Metadata.PosePack == nil) then
				posePack = p2.Metadata.PosePack
			end
		end

		local name3 = p2.Name

		if v4[name3] ~= nil then
			return v4[name3]
		end

		count3 += 1
		local v12

		if posePack ~= nil then
			v12 = allWithType[posePack]
		end

		local name4 = p2.Name
		local clone

		if p == "Favs" and posePack then
			clone = PackFromPoseTemplate:Clone()
		else
			clone = Template:Clone()
		end

		clone.AnimName.Text = p2.Metadata and p2.Metadata.DisplayName or p2.Name
		clone.LayoutOrder = p == "Favs" and v12 and v12.Metadata and v12.Metadata.LayoutOrder or count * 1000 + 1
		local posePackIcon = clone:FindFirstChild("PosePackIcon")

		if v12 and posePackIcon then
			posePackIcon.Image = v12.Render[1]
		end

		clone.Name = p2.Name
		clone.Parent = p3 or scrollingFrame
		clone.Button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if flag then
				return
			end

			flag = true
			task.delay(0.05, function()
				flag = false
			end)
			playAnimation(p2, false, clone)
		end)

		if favoritePoses[name4] == true then
			clone.Favorite.Colored.ImageTransparency = 0
			clone:SetAttribute("Favs", true)
		end

		TweenController.ButtonTween_Size(clone.Button, UDim2.fromScale(0.9, 0.9), UDim2.fromScale(0.93, 0.93), clone)
		ButtonHandler(clone.Favorite, function()
			if favoritePoses[name4] then
				remoteEvent2:FireServer(name4, "Delete")
				TweenService:Create(clone.Favorite.Colored, tweenInfo, { ImageTransparency = 1 }):Play()
				favoritePoses[name4] = nil
				clone:SetAttribute("Favs", nil)

				if p == "Favs" then
					if v4[p2.Name] ~= nil then
						v4[p2.Name] = nil
					end

					if v7[p2.Name] then
						v7[p2.Name] = nil
					end

					clone:Destroy()
				end
			else
				remoteEvent2:FireServer(name4, "Save")
				TweenService:Create(clone.Favorite.Colored, tweenInfo, { ImageTransparency = 0 }):Play()
				favoritePoses[name4] = true
				clone:SetAttribute("Favs", true)
			end
		end)
		table.insert(clones, clone)
		v4[name4] = clone

		if clone.Name == name2 then
			HighlightFrame(clone) -- inferred equivalent call
		end

		return clone
	end

	local function drawPackFolder(k: string, _: string)
		count2 += 1
		local v12 = allWithType[k]
		local clone = PackTemplate:Clone()
		clone.Container.PackName.Text = k
		clone.Container.PosePackIcon.Image = v12.Render[1]
		clone.LayoutOrder = v12.Metadata and -v12.Metadata.LayoutOrder or count * 1000 + count2
		local listHolder = clone.ListHolder
		local udim = nil
		local userToggled = false

		local function getUnfoldedSizeY()
			local v13 = scrollingFrame.AbsoluteSize.X * clone.Size.X.Scale / 5.1
			udim = UDim2.new(0.9, 0, 0, v13)

			if userToggled then
				return listHolder.List.ListLayout.AbsoluteContentSize.Y + listHolder.UIPadding.PaddingTop.Offset + udim.Y.Offset + 20
			end

			return udim
		end

		local function toggleList(flag2: boolean?, flag3: boolean)
			local v13

			if flag2 == nil then
				v13 = not userToggled
			else
				v13 = flag2
			end

			userToggled = v13

			if flag2 == nil then
				v7[k].userToggled = userToggled
			end

			clone.Container.ArrowLabel.Text = userToggled and "↑" or "↓"

			if userToggled then
				local tweenInfo2 = TweenInfo.new(flag3 and 0 or 0.5, Enum.EasingStyle.Cubic)
				TweenService:Create(listHolder, tweenInfo2, {
					Size = UDim2.new(1, 0, 0, (getUnfoldedSizeY(listHolder)))
				}):Play()
				TweenService:Create(clone, tweenInfo2, {
					Size = UDim2.new(0.9, 0, 0, (getUnfoldedSizeY(clone)))
				}):Play()
			else
				local tweenInfo2 = TweenInfo.new(flag3 and 0 or 0.25, Enum.EasingStyle.Cubic)
				TweenService:Create(listHolder, tweenInfo2, { Size = UDim2.new(1, 0, 0, 0) }):Play()
				local v14 = scrollingFrame.AbsoluteSize.X * clone.Size.X.Scale / 5.1
				TweenService:Create(clone, tweenInfo2, { Size = UDim2.new(0.9, 0, 0, v14) }):Play()
			end

			listHolder.Position = UDim2.fromOffset(0, clone.Container.AbsoluteSize.Y + 5)
		end

		clone.Container.Button.Activated:Connect(function()
			toggleList()
		end)
		local v13 = {}

		for _, v14 in all do
			local posePack

			if v14 then
				if not (v14.Metadata == nil or v14.Metadata.PosePack == nil) then
					posePack = v14.Metadata.PosePack
				end
			end

			if posePack and posePack == k and v14.Type == p then
				table.insert(v13, (createTile(v14, listHolder.List)))
			end
		end

		if #v13 <= 0 then
			return
		end

		local function windowSizeChanged()
			local unfoldedSizeY = getUnfoldedSizeY()
			listHolder.Position = UDim2.fromOffset(0, clone.Container.AbsoluteSize.Y + 5)

			if userToggled then
				return
			end

			clone.Size = unfoldedSizeY

			for _, v14 in v13 do
				v14.Size = unfoldedSizeY
				v14.Button:SetAttribute("TweenSizeUp", unfoldedSizeY)
				v14.Button:SetAttribute("TweenSizeDown", unfoldedSizeY + UDim2.new(0.03, 0, 0.03, 30))
			end

			udim = unfoldedSizeY

			if userToggled then
				udim += UDim2.fromOffset(0, clone.Container.AbsoluteSize.Y)
			end
		end

		windowSizeChanged()
		local absoluteSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(windowSizeChanged)
		local destroyingConnection = nil
		destroyingConnection = clone.Destroying:Connect(function()
			absoluteSizeChangedConnection:Disconnect()
			absoluteSizeChangedConnection = nil
			destroyingConnection:Disconnect()
			destroyingConnection = nil
		end)
		v7[k] = { toggle = toggleList, userToggled = false }
		clone.Name = k
		table.insert(clones, clone)
		clone.Parent = scrollingFrame
	end

	if p == "Solo" or p == "Duo" then
		for k, _ in allWithType do
			if InventoryUtil.HasItem(v.Data.Inventory, k) then
				drawPackFolder(k, p)
			end
		end
	end

	local count4 = 0

	for _, v12 in all do
		local posePack

		if v12 then
			if not (v12.Metadata == nil or v12.Metadata.PosePack == nil) then
				posePack = v12.Metadata.PosePack
			end
		end

		local v13 = posePack ~= nil
		local _name = v12.Name
		local name3 = v12.Name

		if not (not v13 or p ~= "Solo" and p ~= "Duo") then
			continue
		end

		local _name2 = v12.Name
		local _name3 = v12.Name
		local name4 = v12.Name
		local v14 = v5.Solo[name4]
		local v15 = v5.Duo[name4]
		local v16 = v14 and v5.Solo[name4] or v5.Duo[name4]
		local favoritePos = favoritePoses[name3]

		if not ((p ~= "Favs" or favoritePos) and (p == "Favs" or (v14 and "Solo" or v15 and "Duo") == p)) then
			continue
		end

		if p == "Favs" then
			local v17 = Registry2:Get(name4)

			if
				not v17
				or v17.Metadata and v17.Metadata.PosePack and not InventoryController:HasItem(v17.Metadata.PosePack)
			then
				continue
			end
		end

		count4 += 1

		if count4 % 20 == 0 then
			task.wait()
		end

		createTile(v16)
	end
end

local function loadPoses()
	for _, v12 in v8 do
		local selected = v12:FindFirstChild("Selected")
		selected.Visible = v12.Name == "Solo"
	end

	task.wait(1)
	populate(name)
	v:ListenToArrayInsert("Inventory", function(_, p)
		if allWithType[p.Name] then
			name = "Solo"

			for _, v12 in v8 do
				local selected = v12:FindFirstChild("Selected")
				selected.Visible = v12.Name == "Solo"
			end

			populate("Solo")
		end
	end)
end

local function onDataLoad() -- 1 equivalent call inferred from this helper
	if not LocalPlayer:GetAttribute("DataLoaded") then
		return
	end

	if dataLoadedChangedConnection then
		dataLoadedChangedConnection:Disconnect()
		dataLoadedChangedConnection = nil
	end

	loadPoses()
end

local function logAnimation(p: string)
	local allWithType2 = Registry2:GetAllWithType(p)

	for k, v12 in allWithType2 do
		v12.Index = k

		if v12.Animation then
			local animation = Instance.new("Animation")
			animation.AnimationId = v12.Animation
			v12.LoadedAnimation = animation
		elseif v12.Animations then
			for k2, animation in v12.Animations do
				v12.Animations[k2] = {}

				for _, animationId in animation do
					local animation2 = Instance.new("Animation")
					animation2.AnimationId = animationId
					table.insert(v12.Animations[k2], animation2)
				end
			end
		end

		if p == "Solo" then
			v5.Solo[k] = v12
		elseif p == "Duo" then
			v5.Duo[k] = v12
		end
	end
end

local function SetupMenuControls()
	local ovre = emotes:WaitForChild("Ovre")
	local headerTextLabel = ovre:WaitForChild("HeaderTextLabel")
	local v12 = {
		emotes:WaitForChild("MenuHolder"):WaitForChild("Poses"),
		emotes:WaitForChild("MenuHolder"):WaitForChild("Walk Packs")
	}
	local v13 = 1

	local function hideAllFrames() -- 1 equivalent call inferred from this helper
		for _, v14 in ipairs(v12) do
			v14.Visible = false
		end
	end

	local function showFrame(p) -- 3 equivalent calls inferred from this helper
		hideAllFrames() -- inferred equivalent call
		v12[p].Visible = true
		headerTextLabel.Text = v12[p].Name
		headerTextLabel.TextLabel.Text = v12[p].Name
	end

	local function cycleRight()
		v13 = v13 % #v12 + 1
		showFrame(v13) -- inferred equivalent call
	end

	local function cycleLeft()
		v13 = (v13 - 2) % #v12 + 1
		showFrame(v13) -- inferred equivalent call
	end

	ovre.Left.Activated:Connect(cycleLeft)
	ovre.Right.Activated:Connect(cycleRight)
	showFrame(v13) -- inferred equivalent call
end

local function LoadWalkPacks()
	local walkPacks = emotes:WaitForChild("MenuHolder"):WaitForChild("Walk Packs")
	local buttons = walkPacks:WaitForChild("Sort"):WaitForChild("Buttons")
	local allWithType2 = Registry:GetAllWithType(Item.Type.WalkPack)
	local v12 = {}
	local v13 = "Idle"
	local v14 = { Walk = {}, Idle = {} }
	local v15 = { Walk = {}, Idle = {} }

	local function select2(p: string)
		for _, button in buttons:GetChildren() do
			if not button:IsA("GuiButton") then
				continue
			end

			local selected = button:FindFirstChild("Selected")
			selected.Visible = p == button.Name
		end

		for _, frame in ipairs(walkPacks.ScrollingFrame:GetChildren()) do
			if frame:IsA("Frame") then
				frame.Visible = frame:GetAttribute("WalkType") == p
			end
		end

		v13 = p
	end

	local function createTile(data, text, parent)
		local name3 = data.Name
		local name4 = data.Name
		local clone

		if v13 == "Favs" and name3 then
			clone = PackFromPoseTemplate:Clone()
		else
			clone = Template:Clone()
		end

		clone:SetAttribute("WalkType", text)
		clone.AnimName.Text = text
		clone.LayoutOrder = v13 == "Favs" and data and data.Metadata and data.Metadata.LayoutOrder or count * 1000 + 1
		local posePackIcon = clone:FindFirstChild("PosePackIcon")

		if data and posePackIcon then
			posePackIcon.Image = data.Render[1]
		end

		clone.Name = data.Name
		clone.Parent = parent
		clone.Button.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if flag then
				return
			end

			flag = true
			task.delay(0.05, function()
				flag = false
			end)
			GetRemoteEvent("ToggleWalkPacks"):FireServer(name4, text)
		end)

		if v14[text][name4] == true then
			clone.Favorite.Colored.ImageTransparency = 0
			clone:SetAttribute("Favs", true)
		end

		TweenController.ButtonTween_Size(clone.Button, UDim2.fromScale(0.9, 0.9), UDim2.fromScale(0.93, 0.93), clone)
		clone.Favorite.Visible = false
		table.insert(v15[text], clone)
		return clone
	end

	local count4 = 0

	local function drawPackFolder(data)
		count4 += 1
		local v16 = data.Metadata.DisplayName .. " Pack" or data.Name
		local clone = PackTemplate:Clone()
		clone.Container.PackName.Text = v16
		clone.Container.PosePackIcon.Image = data.Render[1]
		clone.LayoutOrder = 100 - allWithType2[data.Name].InsertionOrder
		local listHolder = clone.ListHolder
		local udim = nil
		local userToggled = false

		local function getUnfoldedSizeY()
			local v17 = scrollingFrame.AbsoluteSize.X * clone.Size.X.Scale / 5.1
			udim = UDim2.new(0.9, 0, 0, v17)

			if userToggled then
				return listHolder.List.ListLayout.AbsoluteContentSize.Y + listHolder.UIPadding.PaddingTop.Offset + udim.Y.Offset + 20
			end

			return udim
		end

		local function toggleList(flag2: boolean?, flag3: boolean)
			local v17

			if flag2 == nil then
				v17 = not userToggled
			else
				v17 = flag2
			end

			userToggled = v17

			if flag2 == nil then
				v12[v16].userToggled = userToggled
			end

			clone.Container.ArrowLabel.Text = userToggled and "↑" or "↓"

			if userToggled then
				local tweenInfo2 = TweenInfo.new(flag3 and 0 or 0.5, Enum.EasingStyle.Cubic)
				TweenService:Create(listHolder, tweenInfo2, {
					Size = UDim2.new(1, 0, 0, (getUnfoldedSizeY(listHolder)))
				}):Play()
				TweenService:Create(clone, tweenInfo2, {
					Size = UDim2.new(0.9, 0, 0, (getUnfoldedSizeY(clone)))
				}):Play()
			else
				local tweenInfo2 = TweenInfo.new(flag3 and 0 or 0.25, Enum.EasingStyle.Cubic)
				TweenService:Create(listHolder, tweenInfo2, { Size = UDim2.new(1, 0, 0, 0) }):Play()
				local v18 = scrollingFrame.AbsoluteSize.X * clone.Size.X.Scale / 5.1
				TweenService:Create(clone, tweenInfo2, { Size = UDim2.new(0.9, 0, 0, v18) }):Play()
			end

			listHolder.Position = UDim2.fromOffset(0, clone.Container.AbsoluteSize.Y + 5)
		end

		clone.Container.Button.Activated:Connect(function()
			toggleList()
		end)
		local v17 = {}
		table.insert(v17, (createTile(data, "Idle", listHolder.List)))
		table.insert(v17, (createTile(data, "Walk", listHolder.List)))

		if #v17 <= 0 then
			return
		end

		local function windowSizeChanged()
			local unfoldedSizeY = getUnfoldedSizeY()
			listHolder.Position = UDim2.fromOffset(0, clone.Container.AbsoluteSize.Y + 5)

			if userToggled then
				return
			end

			clone.Size = unfoldedSizeY

			for _, v18 in v17 do
				v18.Size = unfoldedSizeY
				v18.Button:SetAttribute("TweenSizeUp", unfoldedSizeY)
				v18.Button:SetAttribute("TweenSizeDown", unfoldedSizeY + UDim2.new(0.03, 0, 0.03, 30))
			end

			udim = unfoldedSizeY

			if userToggled then
				udim += UDim2.fromOffset(0, clone.Container.AbsoluteSize.Y)
			end
		end

		windowSizeChanged()
		local absoluteSizeChangedConnection = scrollingFrame:GetPropertyChangedSignal("AbsoluteSize"):Connect(windowSizeChanged)
		clone.Destroying:Connect(function()
			absoluteSizeChangedConnection:Disconnect()
			absoluteSizeChangedConnection = nil
		end)
		v12[v16] = { toggle = toggleList, userToggled = false }
		clone.Name = v16
		clone.Parent = walkPacks.ScrollingFrame
	end

	for k, v16 in allWithType2 do
		if InventoryUtil.HasItem(v.Data.Inventory, k) then
			drawPackFolder(v16)
		end
	end

	local function UpdateFrames()
		for _, v16 in pairs(v15.Walk) do
			if v16.Name == v.Data.EquippedWalk then
				v16.UIStroke.Color = Color3.fromRGB(255, 255, 255)
				v16.BackgroundColor3 = Color3.fromRGB(255, 179, 242)
				v16.UIStroke.UIGradient.Enabled = false
			else
				v16.UIStroke.Color = Color3.fromRGB(255, 32, 214)
				v16.BackgroundColor3 = Color3.fromRGB(255, 83, 203)
				v16.UIStroke.UIGradient.Enabled = true
			end
		end

		for _, v16 in pairs(v15.Idle) do
			if v16.Name == v.Data.EquippedIdle then
				v16.UIStroke.Color = Color3.fromRGB(255, 255, 255)
				v16.BackgroundColor3 = Color3.fromRGB(255, 179, 242)
				v16.UIStroke.UIGradient.Enabled = false
			else
				v16.UIStroke.Color = Color3.fromRGB(255, 32, 214)
				v16.BackgroundColor3 = Color3.fromRGB(255, 83, 203)
				v16.UIStroke.UIGradient.Enabled = true
			end
		end
	end

	for _, v16 in { "EquippedIdle", "EquippedWalk" } do
		v:ListenToChange(v16, function()
			UpdateFrames()
		end)
	end

	UpdateFrames()
	print(v12)
end

local function initUI()
	WidgetHandler.register(emotes, close, {
		start = UDim2.fromScale(0.805, 0.85),
		open = UDim2.fromScale(0.805, 0.562),
		ignore = true,
		damp = 1,
		frequency = 3,
		onClose = true
	})

	for _, v12 in { "Solo", "Duo" } do
		logAnimation(v12)
	end

	initSearchBar() -- inferred equivalent call
	resizeCanvas() -- inferred equivalent call
	scrollingFrame.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(resizeCanvas)
	onDataLoad() -- inferred equivalent call
	dataLoadedChangedConnection = LocalPlayer:GetAttributeChangedSignal("DataLoaded"):Connect(onDataLoad)

	for _, v12 in { sort.Types.Solo, sort.Types.Duo, sort.Buttons.Favs } do
		local v13 = v12
		v12.Activated:Connect(function()
			Sound.byName("Click")({ Parent = workspace })

			if name ~= v13.Name then
				name = v13.Name
				select(v13.Name) -- inferred equivalent call
				populate(name)
			end
		end)
	end

	remoteEvent11.OnClientEvent:Connect(function(p: string)
		playAnimation(v5.Duo[p], true)
	end)
	remoteEvent12.OnClientEvent:Connect(function()
		local v12 = Registry2:Get(v2.Name)

		if v12 and v12.Animations ~= nil then
			cleanup() -- inferred equivalent call
			v2.Anim:Stop()
			v2 = {}
		end
	end)
	LocalPlayer:GetAttributeChangedSignal("PoseIndex"):Connect(function()
		if LocalPlayer:GetAttribute("PoseIndex") == nil then
			controls:Enable(true)
		elseif LocalPlayer:GetAttribute("PoseIndex") == 2 then
			controls:Enable(false)
		end
	end)
	LocalPlayer.CharacterAdded:Connect(function(_)
		playAnimation()
	end)
	PhotoMode.PhotoModeChanged:Connect(function(_)
		for _, v12 in pairs(v7) do
			if not v12.userToggled then
				continue
			end

			v12.toggle(nil, true)
			v12.toggle(nil, true)
		end
	end)
	LoadWalkPacks()
	SetupMenuControls()
end

function EmoteMenu.Toggle()
	emotes:SetAttribute("Active", not emotes:GetAttribute("Active"))

	if emotes:GetAttribute("Active") then
		WidgetHandler.openUI(emotes)
	else
		WidgetHandler.closeUI(emotes)
	end
end

task.spawn(initUI)
remoteEvent3.OnClientEvent:Connect(function()
	for _, v12 in v3 do
		if typeof(v12) == "table" then
			for _, v13 in v12 do
				for _, v14 in v13 do
					v14:Destroy()
				end
			end
		else
			v12:Destroy()
		end
	end

	table.clear(v3)
	v3 = {}
end)
remoteEvent13.OnClientEvent:Connect(function(player, vfxName: string, flag2: boolean)
	if flag2 then
		if v9[player.Name] then
			if v9[player.Name].vfxName == vfxName then
				return
			end

			v9[player.Name].anim:Stop()
			v9[player.Name] = nil
		end

		local character

		if player:IsA("Player") then
			character = player.Character or player
		else
			character = player
		end

		if not character:FindFirstChild("RootTrail", true) then
			return
		end

		local anim = MoonPlayer.new(CharacterAnimations[vfxName])
		anim:ReplaceElementByPath("RootTrail", character:FindFirstChild("RootTrail", true))
		anim:Play()
		v9[player.Name] = { vfxName = vfxName, anim = anim }
	elseif v9[player.Name] then
		v9[player.Name].anim:Stop()
		v9[player.Name] = nil
	end
end)
remoteEvent6.OnClientEvent:Connect(function(p: string)
	local v12 = Registry2:Get(p)

	if v12 then
		playAnimation(v12)
	end
end)
ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(function()
	if
		ReplicatedStorage:GetAttribute("RoundState") == "Runway"
		or ReplicatedStorage:GetAttribute("RoundState") == "Winners"
	then
		ResetSelectedFrame()
		v11 = false
	end
end)
return EmoteMenu