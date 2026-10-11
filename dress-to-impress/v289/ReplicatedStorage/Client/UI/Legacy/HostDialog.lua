local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
local RichText = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("RichText"))
local Expressions = require(script:WaitForChild("Expressions"))
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local PlayerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local Dialog = script.Parent:WaitForChild("Dialog")
local Speaker = Dialog:WaitForChild("Speaker")
local SpeakerName = Dialog:WaitForChild("SpeakerName")
local dialog = Dialog:WaitForChild("Dialog")
local remoteEvent = GetRemoteEvent("DisplayRoundStartTutorial")
local remoteEvent2 = GetRemoteEvent("HostSpeak")
local v = {}
local v2 = nil
local v3 = nil
local flag = false

local function displayDialog(text: string, p) -- 1 equivalent call inferred from this helper
	local v4 = 1
	local function showTxt()
		Speaker.Image = Expressions[text][p[v4].expression]
		local v5 = RichText:New(dialog, p[v4].text)
		v2 = v5
		v5:Animate(true)

		if flag then
			flag = false
			return
		end

		task.wait(1.5)

		if p[v4 + 1] ~= nil then
			v4 += 1
			showTxt()
		end
	end

	showTxt()
end

local function speak(p, text, p2, callback, childName)
	if not p then
		Dialog.Position = UDim2.fromScale(0.5, 1.913)
		return
	end

	local lastTime = os.clock()

	if callback and typeof(callback) == "function" then
		task.defer(callback)
	end

	if childName then
		local child = SoundService:FindFirstChild(childName, true)
		child:Play()
		v3 = child
	end

	SpeakerName.Text = text
	SpeakerName.TextLabel.Text = text
	Dialog.Position = UDim2.fromScale(0.5, 0.9)
	displayDialog(text, p2) -- inferred equivalent call
	warn("time took: " .. os.clock() - lastTime)
end

remoteEvent2.OnClientEvent:Connect(function(...)
	table.insert(v, { ... })
end)
Dialog.Skip.Activated:Connect(function()
	flag = true

	if v3 then
		v3:Stop()
		v3 = nil
	end

	if v2 then
		v2:Hide()
		v2 = nil
	end

	Dialog.Position = UDim2.fromScale(0.5, 1.913)
end)
local v4 = DataController:WaitForMyReplica()
local v5 = false

for _, v6 in {
	"TanningBooths",
	"SalonChair",
	"MakeupChair",
	"EquippingItems",
	"RoundStart",
	"Toggles",
	"CollectedCash",
	"CompletedRound"
} do
	if not v4.Data.Flags[v6] then
		continue
	end

	v5 = true
	break
end

if not v5 then
	while PlayerGui:FindFirstChild("LoadingScreen") do
		task.wait(0.5)
	end

	task.wait(1)
	table.insert(v, {
		true,
		"Lana",
		{
			{
				expression = 2,
				text = "Welcome to Dress To Impress headquarters! My name is Lana, and I’m the nail technician here."
			},
			{
				expression = 2,
				text = "Nice to meet you! Since you’re new around here, I’ll be your guide!"
			}
		},
		nil,
		"FTUXIntroduction"
	})
end

remoteEvent.OnClientEvent:Connect(function()
	table.insert(v, {
		true,
		"Lana",
		{
			{ expression = 2, text = "At the top of your screen is the round theme." },
			{
				expression = 2,
				text = "Press the bottom right button below the theme for its explanation."
			}
		},
		"placeholder",
		"RoundStart"
	})
	table.insert(v, {
		true,
		"Lana",
		{
			{ expression = 2, text = "Press an item to equip it onto your avatar." },
			{
				expression = 2,
				text = "Select the top right icon above poses to remove or re-edit an item."
			}
		},
		"placeholder",
		"SelectItem"
	})
end)

while task.wait(1) do
	if not v[1] then
		continue
	end

	speak(unpack(v[1]))
	task.wait(1)
	Dialog.Position = UDim2.fromScale(0.5, 1.913)
	task.wait(0.5)
	table.remove(v, 1)
end