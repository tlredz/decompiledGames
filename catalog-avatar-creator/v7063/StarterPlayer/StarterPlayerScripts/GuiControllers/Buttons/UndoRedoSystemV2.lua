local LocalPlayer = game.Players.LocalPlayer
local topBar = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Buttons"):WaitForChild("TopBar")
local undo = topBar:WaitForChild("Undo")
local redo = topBar:WaitForChild("Redo")
undo.Visible = false
redo.Visible = false
local v = {}
local v2 = 1
local flag = false
game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local Analytics = require(game.ReplicatedStorage.Modules.Analytics)
local v3 = true

function UpdateButtonVisibility()
	undo.Visible = v3 and v2 > 1
	redo.Visible = v3 and v2 < #v

	for _, v4 in pairs(CollectionService:GetTagged("CatalogUndoButton")) do
		v4.Visible = v2 > 1
	end

	for _, v4 in pairs(CollectionService:GetTagged("CatalogRedoButton")) do
		v4.Visible = v2 < #v
	end
end

UpdateButtonVisibility()
undo:GetPropertyChangedSignal("Visible"):Connect(function()
	if undo.Visible then
		UpdateButtonVisibility()
	end
end)
redo:GetPropertyChangedSignal("Visible"):Connect(function()
	if redo.Visible then
		UpdateButtonVisibility()
	end
end)

function AddToHistory(p)
	if p then
		for i = v2 + 1, #v do
			v[i] = nil
		end

		table.insert(v, p)
		v2 = #v
		UpdateButtonVisibility()
	end
end

function GoToIndex(value)
	if flag then
		return
	end

	flag = true
	local v4 = v2
	v2 = math.clamp(value, 1, #v)
	UpdateButtonVisibility()

	if v2 ~= v4 then
		Analytics.Log("UndoRedo", {
			Direction = v2 < v4 and "Undo" or "Redo",
			HistoryDepth = Analytics.Bucket(#v)
		})
	end

	local humanoidDescription = LocalPlayer.Character.Humanoid:FindFirstChildOfClass("HumanoidDescription")
	game.ReplicatedStorage.Events.CatalogGuiRemote:InvokeServer({
		Action = "CreateAndWearHumanoidDescription",
		Properties = CatalogModule:ToDictionary(v[v2])
	})

	repeat
		task.wait(0.2)
	until humanoidDescription.Parent ~= LocalPlayer.Character.Humanoid

	flag = false
end

undo.Activated:Connect(function()
	GoToIndex(v2 - 1)
end)
redo.Activated:Connect(function()
	GoToIndex(v2 + 1)
end)

local function HookExtraButton(p, p2) -- 4 equivalent calls inferred from this helper
	p.Activated:Connect(function()
		GoToIndex(v2 + p2)
	end)
end

for _, v4 in pairs(CollectionService:GetTagged("CatalogUndoButton")) do
	HookExtraButton(v4, -1) -- inferred equivalent call
end

for _, v4 in pairs(CollectionService:GetTagged("CatalogRedoButton")) do
	HookExtraButton(v4, 1) -- inferred equivalent call
end

CollectionService:GetInstanceAddedSignal("CatalogUndoButton"):Connect(function(p)
	HookExtraButton(p, -1) -- inferred equivalent call
	UpdateButtonVisibility()
end)
CollectionService:GetInstanceAddedSignal("CatalogRedoButton"):Connect(function(p)
	HookExtraButton(p, 1) -- inferred equivalent call
	UpdateButtonVisibility()
end)

function OnCharacterAdded(instance)
	instance:WaitForChild("Humanoid").ApplyDescriptionFinished:Connect(function(p)
		if not flag then
			AddToHistory(p)
		end
	end)
	AddToHistory(instance.Humanoid:FindFirstChildOfClass("HumanoidDescription"))
end

OnCharacterAdded(LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait())
LocalPlayer.CharacterAdded:Connect(OnCharacterAdded)
game.ReplicatedStorage.Events.ClientToggleUIVisible.Event:Connect(function(p, options)
	v3 = p or table.find(options or {}, "Undo") ~= nil or table.find(options or {}, "Redo") ~= nil
	UpdateButtonVisibility()
end)