local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminEventConfig = require(ReplicatedStorage.Shared.AdminEventConfig)
local Billboard = require(script.Parent.Billboard)
local View = require(script.Parent.View)
local Signup = require(script.Parent.Signup)
local Display = {}
Display.__index = Display

function Display.new(playerGui)
	return (setmetatable({ PlayerGui = playerGui, Views = {} }, Display))
end

function Display:destroy()
	if self.Connection then
		self.Connection:Disconnect()
	end

	for _, view in self.Views do
		view.Gui:Destroy()
		view.TimerGui:Destroy()
	end

	if self.Model then
		self.Model:Destroy()
	end

	self.Model = nil
	self.Event = nil
	self.Connection = nil
	self.Prompt = nil
	self.Views = {}
end

function Display:set(event, frame, p)
	if event and not (event.EndsAt <= p) then
		if not self.Model or self.Event.Id ~= event.Id or self.Frame ~= frame then
			self:destroy()
			self.Model = Billboard(frame)
			self.Frame = frame
			self.Prompt = self.Model.PromptAnchor:FindFirstChild(AdminEventConfig.PromptName)

			for _, v in { Enum.NormalId.Front, Enum.NormalId.Back } do
				table.insert(self.Views, View.create(self.Model.Board, self.Model.Countdown, v, self.PlayerGui))
			end

			self.Connection = self.Prompt.Triggered:Connect(function(player)
				if player ~= Players.LocalPlayer then
					return
				end

				self.Prompt.Enabled = false
				Signup.prompt(self.Event)

				if self.Prompt then
					self.Prompt.Enabled = Signup.available(self.Event) and not Signup.Busy
				end
			end)
			self.Model.Parent = workspace
		end

		self.Event = event
		self.Prompt.ObjectText = event.Title
		self.Prompt.Enabled = Signup.available(event) and not Signup.Busy

		for _, view in self.Views do
			View.update(view, p, event)
		end
	elseif self.Model then
		self:destroy()
	end
end

return Display