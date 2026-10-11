local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local CollectionService = game:GetService("CollectionService")
local LocalModules = ReplicatedStorage:WaitForChild("LocalModules")
require(LocalModules:WaitForChild("TweenController"))
local Player = require(ReplicatedStorage.Utilities.Player)
local PopupController = require(ReplicatedStorage.Client.Controllers.PopupController)
local remotes = ReplicatedStorage:WaitForChild("ElimAssets").Remotes
local LocalPlayer = Players.LocalPlayer
local playerGui = Player.GetPlayerGui()
local spectate = playerGui:WaitForChild("Spectate")
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts")
local PlayerModule = require(PlayerScripts:WaitForChild("PlayerModule"))
PlayerModule:GetControls()
local v = {}
local Place = require(ReplicatedStorage.Content.Place)
local v2 = Place.ExperienceType == "Staging" and 122061917549078 or 127076465038391
local CurrentCamera = workspace.CurrentCamera
local v3 = nil

local function displayCharacter(player)
	for _, descendant in (player.Character or player.CharacterAdded:Wait()):GetDescendants() do
		if
			descendant:IsA("Decal")
			or descendant:IsA("Texture")
			or descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" and descendant.Name ~= "Primary"
		then
			if descendant:GetAttribute("DefaultTransparency") then
				descendant.Transparency = descendant:GetAttribute("DefaultTransparency")
			end
		elseif descendant:IsA("BillboardGui") and descendant:GetAttribute("DefaultState") then
			descendant.Enabled = descendant:GetAttribute("DefaultState")
		end
	end
end

local function hideObject(instance)
	if instance:IsA("Decal") or instance:IsA("Texture") or instance:IsA("BasePart") then
		if not instance:GetAttribute("DefaultTransparency") then
			instance:SetAttribute("DefaultTransparency", instance.Transparency)
		end

		instance.Transparency = 1
	elseif instance:IsA("BillboardGui") then
		if not instance:GetAttribute("DefaultState") then
			instance:SetAttribute("DefaultState", instance.Enabled)
		end

		instance.Enabled = false
	end
end

local function init()
	remotes.ActivePlayersUpdated.OnClientEvent:Connect(function(p)
		v = p
	end)
	playerGui:WaitForChild("EliminationMode"):WaitForChild("Dialog")
	local notice = spectate:WaitForChild("Notice")
	local main = spectate:WaitForChild("Main")
	main:WaitForChild("NextButton")
	main:WaitForChild("PreviousButton")
	main:WaitForChild("FocusedPlayerName")
	local v4 = nil

	local function updLabel() -- 2 equivalent calls inferred from this helper
		local eliminated = LocalPlayer:GetAttribute("Eliminated")

		if LocalPlayer:GetAttribute("Exiled") then
			return
		end

		if eliminated then
			if v4 == "Lobby" then
				notice.Visible = true
			elseif v4 == "Dressing" then
				notice.Visible = true
			elseif v4 == "Runway" then
				notice.Visible = false
			end
		else
			notice.Visible = false
		end
	end

	local function updCharacters()
		if LocalPlayer:GetAttribute("Eliminated") then
			for _, v5 in CollectionService:GetTagged("EliminatedCharacter") do
				v5.Parent = workspace
			end
		else
			for _, v5 in CollectionService:GetTagged("EliminatedCharacter") do
				v5.Parent = ReplicatedStorage.EliminatedPlayerHolder
			end
		end
	end

	local function updSingleCharacter(instance)
		if not instance:HasTag("EliminatedCharacter") then
			instance.Parent = workspace
		elseif LocalPlayer:GetAttribute("Eliminated") then
			instance.Parent = workspace
		else
			instance.Parent = ReplicatedStorage.EliminatedPlayerHolder
		end
	end

	LocalPlayer:GetAttributeChangedSignal("Eliminated"):Connect(function()
		if LocalPlayer:GetAttribute("Eliminated") then
			_G.Sounds.Eliminated:Play()
			task.delay(15, function()
				if not LocalPlayer:GetAttribute("Eliminated") then
					return
				end

				v3 = PopupController:Prompt("Return to Lobby?", "Teleport", nil, function()
					TeleportService:Teleport(v2)
				end)
			end)
		elseif v3 then
			PopupController:ClosePopup(v3)
		end

		updCharacters()
		updLabel() -- inferred equivalent call
	end)
	CollectionService:GetInstanceAddedSignal("EliminatedCharacter"):Connect(updSingleCharacter)
	CollectionService:GetInstanceRemovedSignal("EliminatedCharacter"):Connect(updSingleCharacter)
	remotes.PlayersMoved.OnClientEvent:Connect(function(p)
		v4 = p
		updLabel() -- inferred equivalent call
	end)

	function TextChatService.OnBubbleAdded(p, p2)
		if p2 then
			print("is clone")
			return
		end

		local textSource = p.TextSource

		if not textSource then
			return
		end

		local playerByUserId = Players:GetPlayerByUserId(textSource.UserId)

		if not playerByUserId then
			warn("no player")
			return
		end

		if LocalPlayer:GetAttribute("Eliminated") then
			warn("localplayer is eliminated, no hide")
			return
		end

		if not playerByUserId:GetAttribute("Eliminated") then
			return
		end

		warn("hiding this chat")
		local bubbleChatMessageProperties = Instance.new("BubbleChatMessageProperties")
		bubbleChatMessageProperties.BackgroundTransparency = 1
		bubbleChatMessageProperties.TextSize = 0
		return bubbleChatMessageProperties
	end

	TextChatService.OnIncomingMessage = function(p)
		local textChatMessageProperties = Instance.new("TextChatMessageProperties")
		local textSource = p.TextSource

		if not (textSource and Players:GetPlayerByUserId(textSource.UserId):GetAttribute("Eliminated")) then
			return
		end

		textChatMessageProperties.PrefixText = "<font color='#ffffff'>[Eliminated] </font>" .. p.PrefixText
		return textChatMessageProperties
	end
end

repeat
	task.wait()
until workspace:GetAttribute("ServerType")

if workspace:GetAttribute("ServerType") ~= "Showdown" then
	return
end

init()