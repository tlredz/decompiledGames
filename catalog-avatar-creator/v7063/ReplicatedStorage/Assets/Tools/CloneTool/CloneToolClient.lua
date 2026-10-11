local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = game.Players.LocalPlayer
local parent = script.Parent
local cloneToolGui = parent:WaitForChild("CloneToolGui")
cloneToolGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
cloneToolGui.Enabled = true
local cloneConfig = parent:WaitForChild("CloneConfig")
local CloneManager = require(parent:WaitForChild("CloneManager"))
local CloneScenesClient = require(parent:WaitForChild("CloneScenesClient"))
require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local CloneScenesRemote = game.ReplicatedStorage.Events:WaitForChild("CloneScenesRemote")
local v = nil
local renderSteppedConnection = nil
local v2 = nil
local v3 = false
local fn
local object = setmetatable({}, { __mode = "k" })

local function wireClone(instance)
	if not instance or object[instance] then
		return
	end

	local clickDetector = instance:FindFirstChildOfClass("ClickDetector")

	if not clickDetector then
		return
	end

	object[instance] = true
	clickDetector.MouseClick:Connect(function()
		fn(instance)
	end)
	CloneManager.wireHover(instance)
end

local function buildClone(spawnCFrame) -- 1 equivalent call inferred from this helper
	local v4 = CloneManager.build(spawnCFrame)
	wireClone(v4)
	return v4
end

local function deleteClones(list)
	for _, v4 in ipairs(list) do
		if not v4 then
			continue
		end

		if v4 == v2 then
			v2 = nil
		end

		v4:Destroy()
	end
end

local function getSpawnCFrame() -- 2 equivalent calls inferred from this helper
	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

	if not humanoidRootPart then
		return nil
	end

	local lookVector = humanoidRootPart.CFrame.LookVector
	local v4 = humanoidRootPart.Position + lookVector * cloneConfig:GetAttribute("PREVIEW_DISTANCE")
	return CFrame.lookAt(v4, humanoidRootPart.Position)
end

local function destroyPreview() -- 4 equivalent calls inferred from this helper
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end

	if v then
		v:Destroy()
		v = nil
	end
end

local function buildPreview()
	destroyPreview() -- inferred equivalent call
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if not (humanoid and character:FindFirstChild("HumanoidRootPart")) then
		return
	end

	local success, result = pcall(function()
		return humanoid:GetAppliedDescription()
	end)

	if not (success and result) then
		return
	end

	local success2, result2 = pcall(function()
		return game.Players:CreateHumanoidModelFromDescription(result, humanoid.RigType)
	end)

	if not (success2 and result2) then
		return
	end

	local humanoid2 = result2:FindFirstChildOfClass("Humanoid")

	if humanoid2 then
		humanoid2.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid2.EvaluateStateMachine = false
		humanoid2:ChangeState(Enum.HumanoidStateType.Physics)
	end

	local highlight = Instance.new("Highlight")
	highlight.FillColor = cloneConfig:GetAttribute("PREVIEW_FILL")
	highlight.FillTransparency = cloneConfig:GetAttribute("PREVIEW_FILL_TRANSPARENCY")
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Parent = result2
	result2.Name = "ClonePreview"
	result2.Parent = workspace.CurrentCamera
	v = result2

	for _, descendant in ipairs(result2:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.Massless = true
			descendant.LocalTransparencyModifier = cloneConfig:GetAttribute("PREVIEW_TRANSPARENCY")
		elseif descendant:IsA("Script") or descendant:IsA("LocalScript") then
			descendant.Enabled = false
		end
	end

	local humanoidRootPart = result2:FindFirstChild("HumanoidRootPart")
	renderSteppedConnection = RunService.RenderStepped:Connect(function()
		if not (v and v.Parent and humanoidRootPart) then
			return
		end

		local spawnCFrame = getSpawnCFrame() -- inferred equivalent call

		if spawnCFrame then
			humanoidRootPart.CFrame = spawnCFrame
		end
	end)
end

local manageClonesButton = cloneToolGui:WaitForChild("ManageClonesButton")
local managePanel = cloneToolGui:WaitForChild("ManagePanel")
local saveLoadPanel = cloneToolGui:WaitForChild("SaveLoadPanel")
local viewClone = cloneToolGui:WaitForChild("ViewClone")
local menu = viewClone:WaitForChild("Menu")
local scrollingFrame = menu:WaitForChild("ScrollingFrame")
local placeHint = cloneToolGui:WaitForChild("PlaceHint")
local exitButton = cloneToolGui:WaitForChild("ExitButton")
exitButton.Activated:Connect(function()
	local character = LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")

	if humanoid then
		humanoid:UnequipTools()
	end
end)
local v4 = script:GetFullName() .. ":PreviewVPF"

local function fillViewport(instance)
	local avatarPreview = menu:FindFirstChild("AvatarPreview")

	if not avatarPreview then
		return
	end

	for _, v5 in ipairs(CollectionService:GetTagged(v4)) do
		v5:Destroy()
	end

	local humanoid = instance and instance:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	task.defer(function()
		local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(
			humanoid:GetAppliedDescription(),
			humanoid.RigType
		)
		CollectionService:AddTag(draggableVPFNPC, v4)
		draggableVPFNPC.Parent = avatarPreview
	end)
end

local function clearPreview() -- 1 equivalent call inferred from this helper
	for _, v5 in ipairs(CollectionService:GetTagged(v4)) do
		v5:Destroy()
	end
end

fn = function(instance)
	if not (instance and instance.Parent) then
		return
	end

	v2 = instance
	managePanel.Visible = false
	viewClone.Visible = true
	fillViewport(instance)
end

scrollingFrame.Rename.Activated:Connect(function()
	if not v2 then
		return
	end

	local humanoid = v2:FindFirstChildOfClass("Humanoid")

	if not humanoid then
		return
	end

	local parent2 = viewClone:FindFirstChild("_RenameBox")

	if not parent2 then
		parent2 = Instance.new("TextBox")
		parent2.Name = "_RenameBox"
		parent2.AnchorPoint = Vector2.new(0.5, 0)
		parent2.Position = UDim2.new(0.5, 0, 0, 70)
		parent2.Size = UDim2.new(1, 0, 0, 44)
		parent2.BackgroundColor3 = Color3.fromRGB(15, 28, 15)
		parent2.TextColor3 = Color3.fromRGB(245, 245, 245)
		parent2.PlaceholderText = "Enter a name (blank to hide)"
		parent2.PlaceholderColor3 = Color3.fromRGB(140, 150, 140)
		parent2.FontFace = menu.Title.FontFace
		parent2.TextSize = 20
		parent2.ClearTextOnFocus = false
		parent2.ZIndex = 10
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0, 8)
		uiCorner.Parent = parent2
		parent2.Parent = viewClone
	end

	parent2.Visible = true
	parent2.Text = humanoid.DisplayName == humanoid.Name and "" or humanoid.DisplayName or ""
	parent2:CaptureFocus()
	parent2.FocusLost:Once(function(p)
		parent2.Visible = false

		if not (p and v2) then
			return
		end

		local humanoid2 = v2:FindFirstChildOfClass("Humanoid")

		if not humanoid2 then
			return
		end

		local displayName = (parent2.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")

		if #displayName > 0 then
			humanoid2.DisplayName = displayName
			humanoid2.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
		else
			humanoid2.DisplayName = humanoid2.Name
			humanoid2.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end
	end)
end)
viewClone.Exit.Activated:Connect(function()
	viewClone.Visible = false
	v2 = nil
	clearPreview() -- inferred equivalent call
end)
scrollingFrame.UpdateAvatar.Activated:Connect(function()
	if v2 then
		CloneManager.update(v2)
	end
end)
scrollingFrame.SyncEmote.Activated:Connect(function()
	if v2 then
		CloneManager.sync({ v2 })
	end
end)
scrollingFrame.Delete.Activated:Connect(function()
	if v2 then
		deleteClones({ v2 })
		viewClone.Visible = false
	end
end)
scrollingFrame.Wear.Activated:Connect(function()
	if not v2 then
		return
	end

	local catalogGuiRemote = game.ReplicatedStorage.Events.CatalogGuiRemote
	local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
	catalogGuiRemote:InvokeServer({
		Action = "CreateAndWearHumanoidDescription",
		Properties = CatalogModule:ToDictionary(v2.Humanoid:GetAppliedDescription())
	})
end)
parent.Activated:Connect(function()
	local spawnCFrame = getSpawnCFrame() -- inferred equivalent call

	if spawnCFrame then
		buildClone(spawnCFrame) -- inferred equivalent call
	end
end)
manageClonesButton.Activated:Connect(function()
	viewClone.Visible = false

	if saveLoadPanel.Visible then
		saveLoadPanel.Visible = false
	else
		managePanel.Visible = not managePanel.Visible
	end
end)
managePanel.Close.Activated:Connect(function()
	managePanel.Visible = false
end)
managePanel.Buttons.UpdateAll.Activated:Connect(function()
	for _, v5 in pairs(CloneManager.getAll()) do
		CloneManager.update(v5)
	end
end)
managePanel.Buttons.SyncAll.Activated:Connect(function()
	CloneManager.sync(CloneManager.getAll())
end)
managePanel.Buttons.DeleteAll.Activated:Connect(function()
	deleteClones(CloneManager.getAll())
end)
local saveAndLoad = managePanel.Buttons:WaitForChild("SaveAndLoad")
local nameBox = saveLoadPanel:WaitForChild("NameBox")
local saveButton = saveLoadPanel:WaitForChild("SaveButton")
local sceneList = saveLoadPanel:WaitForChild("SceneList")
local rowTemplate = saveLoadPanel:WaitForChild("RowTemplate")
local emptyLabel = sceneList:WaitForChild("EmptyLabel")

local function notify(message) -- 4 equivalent calls inferred from this helper
	if not pcall(function()
		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(message, 2)
	end) then
		warn("[CloneScenes] " .. tostring(message))
	end
end

local flag = false

local function invokeScenes(p)
	if flag then
		return nil
	end

	flag = true
	local success, result = pcall(function()
		return CloneScenesRemote:InvokeServer(p)
	end)
	flag = false

	if success then
		return result
	end

	return { Success = false, Message = "Request failed." }
end

local loadSceneByKey
local deleteSceneByKey

local function populateSceneRows(options)
	for _, frame in ipairs(sceneList:GetChildren()) do
		if frame:IsA("Frame") and frame.Name == "SceneRow" then
			frame:Destroy()
		end
	end

	local v5 = options or {}
	emptyLabel.Text = "No saved scenes yet."
	emptyLabel.Visible = #v5 == 0
	table.sort(v5, function(a, b)
		return (a.savedAt or 0) > (b.savedAt or 0)
	end)

	for i, v6 in ipairs(v5) do
		local clone = rowTemplate:Clone()
		clone.Name = "SceneRow"
		clone.LayoutOrder = i
		clone.Visible = true
		local cloneCount = v6.cloneCount or 0
		clone.Label.Text = v6.name or "Untitled"
		clone.CountLabel.Text = string.format("%d clone%s", cloneCount, cloneCount == 1 and "" or "s")
		local v7 = v6
		clone.LoadButton.Activated:Connect(function()
			loadSceneByKey(v7.key)
		end)
		local v8 = v6
		clone.DeleteButton.Activated:Connect(function()
			deleteSceneByKey(v8.key)
		end)
		clone.Parent = sceneList
	end
end

local function refreshSceneList()
	local v5 = invokeScenes({ Action = "ListScenes" })

	if v5 and v5.Success then
		populateSceneRows(v5.Scenes)
		return
	end

	populateSceneRows({})
	emptyLabel.Text = "Couldn't load your saves. Please try again."
	emptyLabel.Visible = true
	notify(v5 and v5.Message or "Could not load your saves. Please try again in a moment.") -- inferred equivalent call
end

loadSceneByKey = function(key)
	local v5 = invokeScenes({ Action = "LoadScene", Key = key })

	if v5 and v5.Success then
		deleteClones(CloneManager.getAll())

		for _, v6 in ipairs(v5.Clones or {}) do
			local v7 = CloneScenesClient.buildFromData(v6)

			if v7 then
				wireClone(v7)
			end
		end

		local v6
		v6 = "Scene loaded."

		if not pcall(function()
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v6, 2)
		end) then
			warn("[CloneScenes] " .. tostring("Scene loaded."))
		end
	else
		notify(v5 and v5.Message or "Failed to load scene.") -- inferred equivalent call
	end
end

deleteSceneByKey = function(key)
	local v5 = invokeScenes({ Action = "DeleteScene", Key = key })

	if v5 and v5.Success then
		refreshSceneList()
		return
	end

	notify(v5 and v5.Message or "Failed to delete scene.") -- inferred equivalent call
end

local function saveCurrentScene()
	local name = (nameBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")

	if #name == 0 then
		local v5
		v5 = "Enter a scene name first."

		if not pcall(function()
			game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v5, 2)
		end) then
			warn("[CloneScenes] " .. tostring("Enter a scene name first."))
		end
	else
		local serializeAll = CloneScenesClient.serializeAll()

		if #serializeAll == 0 then
			local v5
			v5 = "There are no clones to save."

			if not pcall(function()
				game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v5, 2)
			end) then
				warn("[CloneScenes] " .. tostring("There are no clones to save."))
			end
		else
			if CloneManager.anyPosed() then
				pcall(function()
					local StarterGui = game:GetService("StarterGui")
					StarterGui:SetCore("SendNotification", {
						Title = "Notice",
						Text = "Custom poses applied onto clones do not save.",
						Icon = "rbxassetid://95202921792400",
						Duration = 5
					})
				end)
			end

			local v5 = invokeScenes({ Action = "SaveScene", Name = name, Clones = serializeAll })

			if v5 and v5.Success then
				nameBox.Text = ""
				local v6
				v6 = "Scene saved."

				if not pcall(function()
					game.ReplicatedStorage.Events.ClientPopupMessage:Fire(v6, 2)
				end) then
					warn("[CloneScenes] " .. tostring("Scene saved."))
				end

				refreshSceneList()
			else
				notify(v5 and v5.Message or "Failed to save scene.") -- inferred equivalent call
			end
		end
	end
end

saveAndLoad.Activated:Connect(function()
	managePanel.Visible = false
	viewClone.Visible = false
	saveLoadPanel.Visible = true
	refreshSceneList()
end)
saveLoadPanel.Close.Activated:Connect(function()
	saveLoadPanel.Visible = false
end)
saveButton.Activated:Connect(saveCurrentScene)

for _, v5 in ipairs(CloneManager.getAll()) do
	wireClone(v5)
end

CollectionService:GetInstanceAddedSignal(CloneManager.CLONE_TAG):Connect(function(p)
	wireClone(p)
end)

local function setEquippedControlsVisible(visible) -- 1 equivalent call inferred from this helper
	v3 = visible
	manageClonesButton.Visible = visible
	placeHint.Visible = visible
	exitButton.Visible = visible

	if not visible then
		managePanel.Visible = false
		saveLoadPanel.Visible = false
	end
end

parent.Equipped:Connect(function()
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false)
	setEquippedControlsVisible(true) -- inferred equivalent call
	buildPreview()
end)
parent.Unequipped:Connect(function()
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
	v3 = false
	manageClonesButton.Visible = false
	placeHint.Visible = false
	exitButton.Visible = false
	managePanel.Visible = false
	saveLoadPanel.Visible = false
	destroyPreview() -- inferred equivalent call
end)
v3 = false
manageClonesButton.Visible = false
placeHint.Visible = false
exitButton.Visible = false
managePanel.Visible = false
saveLoadPanel.Visible = false
parent.Destroying:Connect(function()
	destroyPreview() -- inferred equivalent call
	cloneToolGui:Destroy()
end)
LocalPlayer.CharacterRemoving:Connect(function()
	destroyPreview() -- inferred equivalent call
end)
LocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.5)

	if v3 then
		buildPreview()
	end
end)