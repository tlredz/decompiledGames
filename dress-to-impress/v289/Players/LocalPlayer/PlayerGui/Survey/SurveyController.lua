game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local Signal = require(ReplicatedStorage.Packages.Signal)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
local GetRemoteFunction = require(ReplicatedStorage.Utilities.GetRemoteFunction)
local DataController = require(ReplicatedStorage.Client.Controllers.DataController)
require(ReplicatedStorage.Client.Controllers.NotificationController)
local AutoUIScale = require(ReplicatedStorage.Client.UI.Common.AutoUIScale)
local WidgetHandler = require(ReplicatedStorage.LocalModules.WidgetHandler)
local clone = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("SurveyBlock"):Clone()
local remoteFunction = GetRemoteFunction("WickedSurveyCheck")
local remoteEvent = GetRemoteEvent("StartWickedSurvey")
local remoteEvent2 = GetRemoteEvent("SubmitWickedSurvey")
local Template = script:WaitForChild("Template")
local v = { Grid = Template.Grid, MultipleChoice = Template.MultipleChoice }
local Background = script.Parent:WaitForChild("Background")
local Canvas = Background:WaitForChild("Canvas")
local Continue = Background:WaitForChild("Continue")
local Question = Background:WaitForChild("Question")
local Close = Background:WaitForChild("Close")
local v2 = {}
local v3 = {}
local v4 = {}
local v5 = {}
local v6 = 0
local v7 = 0
local flag = false
local maid = Janitor.new()
DataController:WaitForMyReplica()
WidgetHandler.register(Background, nil, {
	start = UDim2.fromScale(0.5, -1.5),
	open = UDim2.fromScale(0.5, 0.5),
	ignore = true
})

local function fullReset(flag2: boolean?)
	table.clear(v3)
	table.clear(v2)
	table.clear(v5)
	v6 = 0

	for _, v8 in v4 do
		v8.Frame:Destroy()
	end

	table.clear(v4)
	flag = false
	maid:Cleanup()

	if flag2 then
		clone:Destroy()
	end
end

local function didAnswer(p: number)
	if type(v2[p]) ~= "table" then
		return v2[p] ~= "N/A"
	end

	for k, v8 in pairs(v2[p]) do
		if not table.find(v5, k) and v8 == "N/A" then
			return false
		end
	end

	return true
end

local function toggleContinueButton(autoButtonColor: boolean)
	Continue.AutoButtonColor = autoButtonColor
	Continue.ImageTransparency = autoButtonColor and 0 or 0.5

	for _, descendant in Continue:GetDescendants() do
		if descendant:IsA("UIStroke") then
			descendant.Transparency = autoButtonColor and 0 or 0.5
		elseif descendant:IsA("TextLabel") then
			descendant.TextTransparency = autoButtonColor and 0 or 0.5
		end
	end
end

local function ChangeQuestion(p: number)
	toggleContinueButton(false)

	if v3[p].Metadata.CheckPrevious then
		local answerHide = v3[p].Metadata.AnswerHide
		local v8 = p - 1

		for k, v9 in pairs(v2[v8]) do
			if table.find(answerHide, (tostring(v9))) then
				table.insert(v5, k)
			end
		end
	end

	if #v5 >= 5 then
		flag = false
		remoteEvent2:FireServer(v2)
		WidgetHandler.closeUI(Background)
		fullReset(true)
	else
		for _, frame in v4[p].Frame:GetChildren() do
			if frame:IsA("Frame") and frame.Name ~= "Template" and frame.Name ~= "Options" then
				frame.Visible = not table.find(v5, frame.Name)
			end
		end

		if v3[p].Metadata.WickedFocused and table.find(v5, "Wicked: For Good") then
			v2[v6] = "N/A"
			v6 += 1
			ChangeQuestion(v6)
		else
			Question.Text = v4[p].Question

			for k, v8 in v4 do
				v8.Frame.Visible = k == p
			end
		end
	end
end

local function SetupQuestions(list)
	v6 = 1
	v7 = #list
	v3 = list

	local function generateChoices(options, clone2)
		for k, item in options do
			local clone3 = clone2.Options.Choices.Choice:Clone()
			clone3.LayoutOrder = k
			clone3.Text = item
			clone3.Visible = true
			clone3.Parent = clone2.Options.Choices
		end
	end

	local function generateAnswers(data, options, clone2, k: number, randomOrder: boolean?)
		if not options then
			v2[k] = "N/A"
		end

		for k2, text in data do
			local v8 = Signal.new()
			local clone3 = clone2.Template:Clone()
			clone3.LayoutOrder = k2
			clone3.Name = options and text or k2
			clone3.Visible = true
			clone3.Option.Text = text
			clone3.LayoutOrder = randomOrder and math.random(1, #data) or clone3.LayoutOrder

			if options then
				v2[k][text] = "N/A"
			end

			if options then
				for k3, _ in options do
					local clone4 = clone3.Choices.Template:Clone()
					clone4.Name = tostring(k3)
					clone4.Visible = true
					clone4.Parent = clone3.Choices
				end
			end

			for _, button in clone3.Choices:GetChildren() do
				if not (button:IsA("GuiButton") and button.Name ~= "Template") then
					continue
				end

				local v9 = button
				maid:Add(button.Activated:Connect(function()
					v8:Fire(options and tonumber(v9.Name) or tonumber(v9.Parent.Parent.Name))

					if didAnswer(k) then
						toggleContinueButton(true)
					end
				end), "Disconnect")
			end

			local v9 = text
			maid:Add(v8:Connect(function(p: number)
				for _, button in (options ~= nil and clone3.Choices or clone2):GetDescendants() do
					if not (button:IsA("GuiButton") and button.Name ~= "Template") then
						continue
					end

					button.Chosen.Visible = tonumber(button.Name) == p or tonumber(button.Parent.Parent.Name) == p

					if options then
						if button.Chosen.Visible then
							v2[k][v9] = p
						elseif
							v2[k][v9] == tonumber(button.Name)
							or v2[k][v9] == tonumber(button.Parent.Parent.Name)
						then
							v2[k][v9] = "N/A"
						end
					elseif button.Chosen.Visible then
						v2[k] = p
					elseif v2[k] == tonumber(button.Name) or v2[k] == tonumber(button.Parent.Parent.Name) then
						v2[k] = "N/A"
					end
				end
			end), "Disconnect")
			clone3.Parent = clone2
		end
	end

	for k, v8 in list do
		v2[k] = {}
		local clone2 = v[v8.OfType]:Clone()
		clone2.Name = k
		clone2.Visible = false

		if v8.Options then
			generateChoices(v8.Options, clone2)
		end

		generateAnswers(v8.Data, v8.Options, clone2, k, v8.Metadata.RandomOrder)
		clone2.Parent = Canvas
		v4[k] = { Question = v8.Question, Frame = clone2 }
	end

	maid:Add(Continue.Activated:Connect(function()
		if not didAnswer(v6) then
			return
		end

		if v6 + 1 <= v7 then
			v6 += 1
			ChangeQuestion(v6)
		else
			flag = false
			remoteEvent2:FireServer(v2)
			WidgetHandler.closeUI(Background)
			fullReset(true)
		end
	end), "Disconnect")
	ChangeQuestion(1)
	WidgetHandler.openUI(Background)
end

if remoteFunction:InvokeServer() then
	clone.Parent = workspace
	clone:WaitForChild("ProximityPrompt", 30).Triggered:Connect(function()
		remoteEvent:FireServer()
	end)
	remoteEvent.OnClientEvent:Connect(function(p)
		if flag then
			return
		end

		flag = true
		SetupQuestions(p)
	end)
	Close.Activated:Connect(function()
		WidgetHandler.closeUI(Background)
		fullReset()
	end)
	local _, _ = AutoUIScale({ parent = script.Parent, resolution = Vector2.new(1280, 720) })
else
	script.Parent:Destroy()
end