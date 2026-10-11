local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SocialService = game:GetService("SocialService")
game:GetService("TweenService")
require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("WidgetHandler"))
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local Place = require(ReplicatedStorage.Content.Place)
local DailyLoginController = require(ReplicatedStorage.Client.Controllers.DailyLoginController)
local widgets = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Widgets")
local updateLog = widgets:WaitForChild("UpdateLog")
local close = updateLog:WaitForChild("Close")
TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true, 0)

local function initUI()
	if Place.This == Place.StyleShowdownLobby or Place.This == Place.StyleShowdownGame then
		return
	end

	for _, uiStroke in updateLog.ScrollingFrame:GetDescendants() do
		if uiStroke:IsA("UIStroke") then
			uiStroke.LineJoinMode = Enum.LineJoinMode.Miter
		end
	end

	updateLog.Visible = true
	ButtonHandler(close, function()
		updateLog:Destroy()
		DailyLoginController.OpenUI:Fire()
	end)
end

local function formatDate(p: number)
	local v = p / 1000
	return os.date("%B %d", v):gsub(" 0", " ")
end

local function formatTime(p: number)
	local v = p / 1000
	return os.date("%I:%M %p", v)
end

local function isRSVP()
	local success, result = pcall(function()
		return SocialService:GetEventRsvpStatusAsync("5540523763810042481")
	end)

	if success then
		return result == Enum.RsvpStatus.Going
	end

	return false
end

local function initSignUp()
	local signUp = widgets:WaitForChild("SignUp")

	local function updateUI()
		local success, result = pcall(function()
			return SocialService:GetEventRsvpStatusAsync("5540523763810042481")
		end)
		local visible

		if success then
			visible = result == Enum.RsvpStatus.Going
		else
			visible = false
		end

		signUp.SignUp.SignUp.Visible = not visible
		signUp.SignUp.AlreadySignedUp.Visible = visible
		signUp.SignUp.Position = visible and UDim2.fromScale(0.936, 0.806) or UDim2.fromScale(0.941, 0.731)
		signUp.Close.Visible = not visible
	end

	signUp.Visible = true
	updateUI()
	signUp.SignUp.Activated:Connect(function()
		local success, result = pcall(function()
			return SocialService:GetEventRsvpStatusAsync("5540523763810042481")
		end)
		local v

		if success then
			v = result == Enum.RsvpStatus.Going
		else
			v = false
		end

		if not v then
			SocialService:PromptRsvpToEventAsync("5540523763810042481")
			return
		end

		signUp.Visible = false
		DailyLoginController.OpenUI:Fire()
	end)
	signUp.Close.Activated:Connect(function()
		signUp.Visible = false
		DailyLoginController.OpenUI:Fire()
	end)
	signUp.Date.Text = [[
There will be a NEW code for the Lana Tutu rework - sign up now so you don’t miss out!!

Update Release: <b>]] .. os.date("%B %d", 1783177200):gsub(" 0", " ") .. ", " .. os.date("%I:%M %p", 1783177200) .. "!</b>"
	task.spawn(function()
		while signUp.Visible do
			updateUI()
			task.wait(1)
		end
	end)
end

task.spawn(initUI)
return updateLog