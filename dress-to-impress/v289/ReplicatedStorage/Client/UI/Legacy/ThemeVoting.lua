game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local CustomThemeMenu = require(ReplicatedStorage.Client.UI.Legacy.HUDControl.WidgetControl.CustomThemeMenu)
local GetRemoteEvent = require(ReplicatedStorage.Utilities.GetRemoteEvent)
require(ReplicatedStorage.Utilities.GetRemoteFunction)
local themeVoting = PlayerGui:WaitForChild("ThemeVoting")
local background = themeVoting:WaitForChild("Background")
local openVoting = themeVoting:WaitForChild("OpenVoting")
local close = background:WaitForChild("Close")
local customTheme = background:WaitForChild("CustomTheme")
local pickTheme = PlayerGui:WaitForChild("Widgets"):WaitForChild("PickTheme")
local themes = background:WaitForChild("Themes")
local visible = false
GetRemoteEvent("ToggleThemeVoting").OnClientEvent:Connect(function(p, list)
	visible = p

	if p == false then
		background.Visible = false
		openVoting.Visible = false
	else
		for i = 1, 4 do
			themes[tostring(i)].Theme.Text = list[i]
			themes[tostring(i)]:SetAttribute("Theme", list[i])
		end

		background.Position = UDim2.new(0.5, 0, -0.5, 0)
		TweenService:Create(background, TweenInfo.new(0.5), { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
		background.Visible = true
	end
end)
background:GetPropertyChangedSignal("Visible"):Connect(function()
	if background.Visible == true then
		openVoting.Visible = false

		if pickTheme:GetAttribute("Active") then
			CustomThemeMenu.Toggle()
		end
	else
		openVoting.Visible = visible
	end
end)
close.Activated:Connect(function()
	_G.Sounds.Click:Play()
	background.Visible = false
end)
close.MouseEnter:Connect(function()
	TweenService:Create(close.UIScale, TweenInfo.new(0.2), { Scale = 1.1 }):Play()
end)
close.MouseLeave:Connect(function()
	TweenService:Create(close.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end)
openVoting.Activated:Connect(function()
	_G.Sounds.Click:Play()
	background.Visible = visible
end)
GetRemoteEvent("UpdateThemeVotes").OnClientEvent:Connect(function(list)
	for i = 1, 4 do
		local v = #list[i] == 1 and "" or "s"
		local child = themes:FindFirstChild((tostring(i)))
		child.Votes.Text = #list[i] .. " vote" .. v
		child.Selection.Visible = table.find(list[i], LocalPlayer.Name) and true or false
		child.ZIndex = table.find(list[i], LocalPlayer.Name) and 1 or 0
	end
end)

for i = 1, 4 do
	local child = themes:WaitForChild((tostring(i)))
	local confirm = child:WaitForChild("Confirm")
	local v = i
	confirm.Activated:Connect(function()
		_G.Sounds.Click:Play()
		GetRemoteEvent("VoteTheme"):FireServer(v)
	end)
	confirm.MouseEnter:Connect(function()
		TweenService:Create(child.UIStroke, TweenInfo.new(0.2), { Thickness = 3 }):Play()
	end)
	confirm.MouseLeave:Connect(function()
		TweenService:Create(child.UIStroke, TweenInfo.new(0.2), { Thickness = 1.5 }):Play()
	end)
end

customTheme.Activated:Connect(function()
	_G.Sounds.Click:Play()
	background.Visible = false
	CustomThemeMenu.Toggle()
end)
customTheme.MouseEnter:Connect(function()
	TweenService:Create(customTheme.UIScale, TweenInfo.new(0.2), { Scale = 1.1 }):Play()
end)
customTheme.MouseLeave:Connect(function()
	TweenService:Create(customTheme.UIScale, TweenInfo.new(0.2), { Scale = 1 }):Play()
end)