local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AdminAbuseEligibility = require(ReplicatedStorage.Shared.AdminAbuseEligibility)
local HudButtons = require(script.Parent.Parent.UI.HudButtons)
return {
	new = function(object)
		local localPlayer = Players.LocalPlayer
		local frame = Instance.new("Frame")
		frame.Name = "FrenzyDestination"
		frame.BackgroundTransparency = 1
		frame.BorderSizePixel = 0
		local vector = Vector2.new(0.5, 0.5)
		local udim = UDim2.fromScale(0.5, 0.5)
		frame.AnchorPoint = vector
		frame.Position = udim
		frame.Size = UDim2.fromScale(1.05, 1.16)
		frame.Visible = false
		frame.Active = false
		frame.Selectable = false
		frame.Interactable = false
		local zIndex = object.Root.ZIndex + 1
		local root = object.Root
		frame.ZIndex = zIndex
		frame.Parent = root
		local uiCorner = Instance.new("UICorner")
		uiCorner.CornerRadius = UDim.new(0.05, 0)
		uiCorner.Parent = frame
		local uiStroke = Instance.new("UIStroke")
		uiStroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
		uiStroke.Color = Color3.fromRGB(255, 231, 106)
		uiStroke.Thickness = 0.055
		uiStroke.Parent = frame
		local v = false
		local v2 = nil
		local flag = false
		return {
			Update = function(self, p)
				if flag then
					return false
				end

				local serverTimeNow = workspace:GetServerTimeNow()
				local digFrenzyAbuseStartsAt = localPlayer:GetAttribute("DigFrenzyAbuseStartsAt")
				local digFrenzyAbuseUntil = localPlayer:GetAttribute("DigFrenzyAbuseUntil")
				local visible = p and AdminAbuseEligibility.allowed(localPlayer)

				if visible then
					if
						type(digFrenzyAbuseStartsAt) == "number"
						and type(digFrenzyAbuseUntil) == "number"
						and digFrenzyAbuseStartsAt <= serverTimeNow
					then
						visible = serverTimeNow < digFrenzyAbuseUntil
					else
						visible = false
					end
				end

				if visible == v then
					return false
				end

				v = visible
				object.Root:SetAttribute("DigFrenzyDestination", visible)
				object:SetTone(visible and "Gold" or "Blue")
				HudButtons.applyStyle(object)
				frame.Visible = visible

				if v2 then
					v2:Cancel()
					v2:Destroy()
					v2 = nil
				end

				if visible then
					uiStroke.Transparency = 0.05
					v2 = TweenService:Create(
						uiStroke,
						TweenInfo.new(0.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
						{ Transparency = 0.8 }
					)
					v2:Play()
				end

				return true
			end,
			Destroy = function(self)
				if flag then
					return
				end

				self:Update(false)
				flag = true
				frame:Destroy()
			end
		}
	end
}