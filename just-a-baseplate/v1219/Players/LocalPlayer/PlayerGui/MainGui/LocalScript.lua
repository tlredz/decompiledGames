local createVector = vector.create
local parent = script.Parent
local dark = parent.dark
local main = parent.main
local shop = parent.shop
local bar = shop.bar
local tools = shop.tools
local setting = main.setting
local baseplate = main.baseplate
local tos = main.tos
local clone = main.Folder.dropsample:Clone()
local scroll = tos.scroll
local clone2 = scroll.sample:Clone()
local scrollingFrame = setting.ScrollingFrame
local clone3 = scrollingFrame.button:Clone()
local clone4 = scrollingFrame.toggle:Clone()
local clone5 = scrollingFrame.drop:Clone()
local clone6 = tools.sample:Clone()
main.Folder.dropsample:Destroy()
scrollingFrame.button:Destroy()
scrollingFrame.toggle:Destroy()
scrollingFrame.drop:Destroy()
scroll.sample:Destroy()
tools.sample:Destroy()
game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local _02_client = ReplicatedStorage:FindFirstChild("02_client")
local ReplicatedStorage2 = game:GetService("ReplicatedStorage")
local _03_client = ReplicatedStorage2:FindFirstChild("03_client")
local ReplicatedStorage3 = game:GetService("ReplicatedStorage")
local _01_server = ReplicatedStorage3:FindFirstChild("01_server")
local Out = Enum.EasingDirection.Out
local Elastic = Enum.EasingStyle.Elastic
local Exponential = Enum.EasingStyle.Exponential
local tweenInfo = TweenInfo.new(0.3, Exponential)
TweenInfo.new(1, Elastic)
game:GetService("Workspace")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Players2 = game:GetService("Players")
local localPlayer = Players2.LocalPlayer
local ReplicatedStorage4 = game:GetService("ReplicatedStorage")
local _01_server2 = ReplicatedStorage4:FindFirstChild("01_server")
local Icon = require(ReplicatedStorage4:FindFirstChild("bar").Icon)
local leaderstats = localPlayer:WaitForChild("leaderstats", 100)
local stat = localPlayer:WaitForChild("stat", 100)
localPlayer:GetMouse()
os.date("*t")
local TouchEnabled = UserInputService.TouchEnabled
local now = 0

local function fn(minutes)
	local v = tostring(minutes)
	local v2 = ""
	local count = 0

	for i = #v, 1, -1 do
		v2 = string.sub(v, i, i) .. v2
		count += 1

		if count % 3 == 0 and i > 1 then
			v2 = "," .. v2
		end
	end

	return v2
end

local v = true
local flag = false

local function openclose(p)
	if flag then
		return
	end

	flag = true

	if p then
		v = not v

		if main.Visible then
			TweenService:Create(baseplate, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(baseplate, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.2)
			TweenService:Create(tos, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(tos, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.3)
			TweenService:Create(setting, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(setting, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			TweenService:Create(dark, tweenInfo, { BackgroundTransparency = 1 }):Play()

			for _, guiObject in pairs(main.Folder:GetChildren()) do
				if guiObject:IsA("GuiObject") then
					guiObject.Visible = false
				end
			end

			task.wait(0.2)
			main.Visible = false
		end

		if v then
			TweenService:Create(bar, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(bar, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.2)
			TweenService:Create(tools, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(tools, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.2)
			TweenService:Create(dark, tweenInfo, { BackgroundTransparency = 1 }):Play()
			task.wait(0.2)
			parent.Enabled = false
			shop.Visible = false
		else
			parent.Enabled = true
			shop.Visible = true
			bar.Position = UDim2.new(0.5, 0, 0.5, 0)
			bar.Size = UDim2.new(0, 0, 0, 0)
			tools.Position = UDim2.new(0.5, 0, 0.5, 0)
			tools.Size = UDim2.new(0, 0, 0, 0)
			TweenService:Create(dark, tweenInfo, { BackgroundTransparency = 0.75 }):Play()
			TweenService:Create(bar, tweenInfo, { Position = UDim2.new(0.207, 0, 0.189, 0) }):Play()
			TweenService:Create(bar, tweenInfo, { Size = UDim2.new(0.585, 0, 0.091, 0) }):Play()
			task.wait(0.2)
			TweenService:Create(tools, tweenInfo, { Position = UDim2.new(0.206, 0, 0.296, 0) }):Play()
			TweenService:Create(tools, tweenInfo, { Size = UDim2.new(0.585, 0, 0.569, 0) }):Play()
		end
	else
		v = not v

		if shop.Visible then
			TweenService:Create(bar, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(bar, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.2)
			TweenService:Create(tools, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(tools, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.2)
			shop.Visible = false
		end

		if v then
			TweenService:Create(baseplate, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(baseplate, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.2)
			baseplate.Visible = false
			TweenService:Create(setting, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(setting, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			task.wait(0.3)
			setting.Visible = false
			TweenService:Create(tos, tweenInfo, { Position = UDim2.new(0.5, 0, 0.5, 0) }):Play()
			TweenService:Create(tos, tweenInfo, { Size = UDim2.new(0, 0, 0, 0) }):Play()
			TweenService:Create(dark, tweenInfo, { BackgroundTransparency = 1 }):Play()

			for _, guiObject in pairs(main.Folder:GetChildren()) do
				if guiObject:IsA("GuiObject") then
					guiObject.Visible = false
				end
			end

			task.wait(0.2)
			tos.Visible = false
			parent.Enabled = false
			main.Visible = false
		else
			baseplate.Position = UDim2.new(0.5, 0, 0.5, 0)
			baseplate.Size = UDim2.new(0, 0, 0, 0)
			tos.Position = UDim2.new(0.5, 0, 0.5, 0)
			tos.Size = UDim2.new(0, 0, 0, 0)
			setting.Position = UDim2.new(0.5, 0, 0.5, 0)
			setting.Size = UDim2.new(0, 0, 0, 0)
			main.Visible = true
			parent.Enabled = true
			baseplate.Visible = true
			TweenService:Create(dark, tweenInfo, { BackgroundTransparency = 0.75 }):Play()
			TweenService:Create(baseplate, tweenInfo, { Position = UDim2.new(0.221, 0, 0.262, 0) }):Play()
			TweenService:Create(baseplate, tweenInfo, { Size = UDim2.new(0.291, 0, 0.085, 0) }):Play()
			task.wait(0.2)
			tos.Visible = true
			TweenService:Create(tos, tweenInfo, { Position = UDim2.new(0.521, 0, 0.307, 0) }):Play()
			TweenService:Create(tos, tweenInfo, { Size = UDim2.new(0.291, 0, 0.415, 0) }):Play()
			task.wait(0.2)
			setting.Visible = true
			TweenService:Create(setting, tweenInfo, { Position = UDim2.new(0.221, 0, 0.37, 0) }):Play()
			TweenService:Create(setting, tweenInfo, { Size = UDim2.new(0.291, 0, 0.4, 0) }):Play()
		end
	end

	flag = false
end

if not UserInputService.TouchEnabled then
	tos.MouseEnter:Connect(function()
		TweenService:Create(tos.UIScale, tweenInfo, { Scale = 1.03 }):Play()
	end)
	tos.MouseLeave:Connect(function()
		TweenService:Create(tos.UIScale, tweenInfo, { Scale = 1 }):Play()
	end)
	baseplate.MouseEnter:Connect(function()
		TweenService:Create(baseplate.UIScale, tweenInfo, { Scale = 0.985 }):Play()
		TweenService:Create(baseplate, tweenInfo, { Rotation = -3 }):Play()
	end)
	baseplate.MouseLeave:Connect(function()
		TweenService:Create(baseplate.UIScale, tweenInfo, { Scale = 1 }):Play()
		TweenService:Create(baseplate, tweenInfo, { Rotation = 0 }):Play()
	end)
end

local function addgear(name: string, cost: number, icon: string, eventcolor: Color3)
	local clone7 = clone6:Clone()
	local buy = clone7.buy
	clone7.Parent = tools
	clone7.icon.Image = icon or "http://www.roblox.com/asset/?id=6031265976"
	clone7.label.Text = name or "error"
	buy.Text = cost .. " coins"
	clone7.icon.MouseButton1Click:Connect(function()
		for _, descendant in pairs(tools:GetDescendants()) do
			if descendant.Name == "buy" then
				descendant.Visible = false
			end
		end

		buy.Visible = true
	end)

	if eventcolor then
		clone7.event.Visible = true
		clone7.event.BackgroundColor3 = eventcolor or Color3.fromRGB(255, 255, 255)
	end

	local flag2 = false
	clone7.icon.MouseEnter:Connect(function()
		if os.clock() - (now or 0) < 1.6 or flag2 then
			return
		end

		clone7.UIGradient.Enabled = false
		TweenService:Create(clone7, tweenInfo, { BackgroundColor3 = Color3.fromRGB(255, 255, 255) }):Play()
		TweenService:Create(clone7.label, tweenInfo, { TextColor3 = Color3.fromRGB(0, 0, 0) }):Play()
		TweenService:Create(clone7.icon.UIScale, tweenInfo, { Scale = 1.03 }):Play()

		for _, descendant in pairs(tools:GetDescendants()) do
			if descendant.Name == "buy" then
				descendant.Visible = false
			end
		end

		buy.Visible = true
	end)
	clone7.icon.MouseLeave:Connect(function()
		if flag2 then
			return
		end

		clone7.UIGradient.Enabled = true
		TweenService:Create(clone7.label, tweenInfo, { TextColor3 = Color3.fromRGB(255, 255, 255) }):Play()
		TweenService:Create(clone7.icon.UIScale, tweenInfo, { Scale = 1 }):Play()

		for _, descendant in pairs(tools:GetDescendants()) do
			if descendant.Name == "buy" then
				descendant.Visible = false
			end
		end

		buy.Visible = true
	end)
	buy.MouseButton1Click:Connect(function()
		buy.Visible = false
		flag2 = true
		clone7.UIGradient.Enabled = false

		if cost <= localPlayer:FindFirstChild("coins").Value then
			_01_server:FireServer("item", name, cost)
			clone7.icon.Interactable = false
			buy.Interactable = false
			buy.Name = "offsale"
			now = os.clock()
			TweenService:Create(clone7, tweenInfo, { BackgroundColor3 = Color3.fromRGB(16, 255, 3) }):Play()
			task.wait(0.3)
			TweenService:Create(clone7, tweenInfo, {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			}):Play()
			TweenService:Create(clone7.label, tweenInfo, {
				TextColor3 = Color3.fromRGB(141, 141, 141)
			}):Play()
			clone7.icon.ImageColor3 = Color3.fromRGB(76, 76, 76)
			buy.Text = "sold out"
			buy.BackgroundColor3 = Color3.fromRGB(186, 31, 31)
			buy.Visible = true
		else
			TweenService:Create(clone7, tweenInfo, { BackgroundColor3 = Color3.fromRGB(255, 0, 0) }):Play()
			task.wait(0.3)
			TweenService:Create(clone7, tweenInfo, {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			}):Play()
		end

		task.wait(0.1)
		clone7.UIGradient.Enabled = true
		flag2 = false
	end)
end

local function button(text, fn2)
	local clone7 = clone3:Clone()
	clone7.Parent = scrollingFrame
	clone7.TextButton.Text = text
	clone7.TextButton.MouseButton1Click:Connect(function()
		pcall(fn2)
	end)
	local tween = TweenService:Create(clone7.Frame, tweenInfo, { Size = UDim2.new(1, 0, 1, 0) })
	local tween2 = TweenService:Create(clone7.Frame, tweenInfo, { Size = UDim2.new(0, 0, 1, 0) })
	clone7.MouseEnter:Connect(function()
		tween:Play()
	end)
	clone7.MouseLeave:Connect(function()
		tween2:Play()
	end)
end

local function toggle(text, fn2, value)
	local v2 = {}
	local clone7 = clone4:Clone()
	clone7.Parent = scrollingFrame
	clone7.TextButton.Text = text
	local v3 = false
	clone7.TextButton.MouseButton1Click:Connect(function()
		v3 = not v3

		if v3 then
			clone7.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
			pcall(function()
				fn2(true)
			end)
		else
			clone7.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			pcall(function()
				fn2(false)
			end)
		end
	end)

	if (value or "") == "disabled" then
		clone7.icon.ImageColor3 = Color3.fromRGB(158, 158, 158)
		clone7.TextButton.Interactable = false
	end

	local tween = TweenService:Create(clone7.Frame, tweenInfo, { Size = UDim2.new(1, 0, 1, 0) })
	local tween2 = TweenService:Create(clone7.Frame, tweenInfo, { Size = UDim2.new(0, 0, 1, 0) })
	clone7.MouseEnter:Connect(function()
		tween:Play()
	end)
	clone7.MouseLeave:Connect(function()
		tween2:Play()
	end)

	function v2.switch(_, p)
		v3 = p

		if p then
			clone7.icon.ImageColor3 = Color3.fromRGB(0, 255, 0)
			pcall(function()
				fn2(true)
			end)
		else
			clone7.icon.ImageColor3 = Color3.fromRGB(255, 255, 255)
			pcall(function()
				fn2(false)
			end)
		end
	end

	return v2
end

local function drop(p)
	local clone7 = clone5:Clone()
	clone7.Parent = scrollingFrame
	clone7.TextButton.Text = p
	local clone8 = clone:Clone()
	clone8.Parent = main.Folder
	clone8.Name = p
	local clone9 = clone8.button:Clone()
	local v2 = {}
	clone8.button:Destroy()

	function v2:add(text, callback)
		local clone10 = clone9:Clone()
		clone10.Parent = clone8
		clone10.Visible = true
		clone10.Text = text
		clone10.MouseButton1Click:Connect(function()
			pcall(callback)
		end)
		local tween = TweenService:Create(clone10, tweenInfo, { BackgroundTransparency = 0.7 })
		local tween2 = TweenService:Create(clone10, tweenInfo, { BackgroundTransparency = 1 })
		clone10.MouseEnter:Connect(function()
			tween:Play()
		end)
		clone10.MouseLeave:Connect(function()
			tween2:Play()
		end)
	end

	clone7.TextButton.MouseButton1Click:Connect(function()
		if clone8.Visible then
			clone8.Visible = false
			return
		end

		for _, guiObject in pairs(main.Folder:GetChildren()) do
			if guiObject:IsA("GuiObject") then
				guiObject.Visible = false
			end
		end

		clone8.Visible = true
	end)
	local tween = TweenService:Create(clone7.Frame, tweenInfo, { Size = UDim2.new(1, 0, 1, 0) })
	local tween2 = TweenService:Create(clone7.Frame, tweenInfo, { Size = UDim2.new(0, 0, 1, 0) })
	clone7.MouseEnter:Connect(function()
		tween:Play()
	end)
	clone7.MouseLeave:Connect(function()
		tween2:Play()
	end)
	return v2
end

local function colgroup(folder)
	if not folder then
		return
	end

	for _, part in folder:GetDescendants() do
		if part:IsA("BasePart") then
			part.CollisionGroup = "player"
		end
	end

	folder.DescendantAdded:Connect(function(part)
		if part:IsA("BasePart") then
			part.CollisionGroup = "player"
		end
	end)
end

local playerAddedConnections = {}

function antiflingF(p)
	for _, connection in playerAddedConnections do
		if connection then
			connection:Disconnect()
		end
	end

	playerAddedConnections = {}

	if p then
		local playerAddedConnection = Players.PlayerAdded:Connect(function(player)
			player.CharacterAdded:Connect(colgroup)
		end)
		table.insert(playerAddedConnections, playerAddedConnection)

		for _, v2 in Players:GetPlayers() do
			if v2.Character then
				colgroup(v2.Character)
			end

			v2.CharacterAdded:Connect(colgroup)
		end
	else
		local Players3 = game:GetService("Players")

		for _, v2 in pairs(Players3:GetPlayers()) do
			if v2 == localPlayer then
				continue
			end

			local character = v2.Character

			if not (character and character.Parent) then
				continue
			end

			for _, part in pairs(character:GetDescendants()) do
				if not part:IsA("BasePart") then
					continue
				end

				part.CanCollide = false
				part.Velocity = createVector(0, 0, 0)
				part.RotVelocity = createVector(0, 0, 0)
			end
		end
	end
end

if localPlayer:WaitForChild("coins", 50) then
	bar.Frame.TextLabel.Text = localPlayer:FindFirstChild("coins").Value .. " coins"
	localPlayer:FindFirstChild("coins").Changed:Connect(function()
		bar.Frame.TextLabel.Text = localPlayer:FindFirstChild("coins").Value .. " coins"
	end)
end

bar.help.ImageButton.MouseButton1Click:Connect(function()
	bar.help.Frame.Visible = not bar.help.Frame.Visible
end)
bar["150"].TextButton.MouseButton1Click:Connect(function()
	_01_server:FireServer("150")
end)
local v2 = nil
v2 = Icon.new():setImage("http://www.roblox.com/asset/?id=6031280882"):bindEvent("deselected", function()
	openclose()
	v2:setLabel("")
end):oneClick():setCaption("options"):setLabel("options")

if
	ReplicatedStorage4.game.Value ~= ""
	and ReplicatedStorage4.game:GetAttribute("owner")
	and ReplicatedStorage4.game:GetAttribute("owner") == localPlayer.UserId
then
	Icon.new():setImage("http://www.roblox.com/asset/?id=6034684930"):bindEvent("deselected", function()
		if localPlayer.PlayerGui:FindFirstChild("map") then
			local map = localPlayer.PlayerGui:FindFirstChild("map")
			map.Enabled = not localPlayer.PlayerGui:FindFirstChild("map").Enabled
		else
			_01_server2:FireServer("map")
		end
	end):oneClick():setCaption("maps"):setAlignment("Right")
end

Icon.new():setImage("http://www.roblox.com/asset/?id=6031265976"):bindEvent("deselected", function()
	openclose(true)
end):oneClick():setCaption("shop")
v2.ResetOnSpawn = false
tos.info.MouseButton1Click:Connect(function()
	tos.TextLabel.Visible = not tos.TextLabel.Visible
end)

local function fn2()
	local Workspace = game:GetService("Workspace")

	for _, v3 in pairs(Workspace.Folder:GetChildren()) do
		v3:Destroy()
	end
end

toggle("Anti Exploiter Fling\n", function(p)
	if p then
		antiflingF(true)
		return
	end

	for _, connection in pairs(playerAddedConnections) do
		if connection then
			connection:Disconnect()
		end
	end

	for _, v3 in pairs(Players:GetPlayers()) do
		if not v3.Character then
			continue
		end

		for _, part in pairs(v3.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CollisionGroup = "Default"
			end
		end
	end
end)

if TouchEnabled then
	local clone7 = nil
	button("shiftlock", function()
		if clone7 then
			clone7:Destroy()
		end

		clone7 = script.shift:Clone()
		clone7.Parent = localPlayer.PlayerGui

		for _, Script in next, clone7:GetDescendants() do
			if Script:IsA("Script") then
				Script.Enabled = true
			end
		end

		clone7.Enabled = true
	end)
end

local ReplicatedStorage5 = game:GetService("ReplicatedStorage")

if ReplicatedStorage5:FindFirstChild("game").Value == "" then
	local v3 = drop("maps")
	local folder = game.Workspace.Folder
	local clone7 = nil

	for _, v4 in pairs({ "clear", "restore", "not available" }) do
		local v5 = v4
		v3:add(v4, function()
			if not clone7 then
				clone7 = folder:FindFirstChildOfClass("Folder"):Clone()
			end

			if v5 == "clear" then
				fn2()
			end

			if v5 == "restore" then
				fn2()
				local clone = clone7:Clone()
				clone.Parent = folder
			end
		end)
	end

	local v4 = {
		"nothing",
		"empty",
		"blank",
		"boring",
		"just baseplate",
		"a baseplate",
		"plain",
		"no map",
		"blank",
		"how to play",
		"structure"
	}

	if leaderstats then
		local minutes = leaderstats:FindFirstChild("Minutes")

		if minutes and minutes.Value == 0 and not clone7 then
			clone7 = folder:FindFirstChildOfClass("Folder"):Clone()
			fn2()
			local chattedConnection = nil
			chattedConnection = localPlayer.Chatted:Connect(function(value)
				for _, v5 in pairs(v4) do
					if not string.find(string.lower(value), v5) then
						continue
					end

					fn2()
					local clone = clone7:Clone()
					clone.Parent = folder

					if chattedConnection then
						chattedConnection:Disconnect()
					end

					break
				end
			end)
		end
	end
end

local box = stat and stat:WaitForChild("box", 50)

if box then
	toggle("plain box", function(p)
		box.Value = p
	end, box and box.Value or false)
end

if leaderstats then
	local minutes = leaderstats:FindFirstChild("Minutes")

	if minutes and minutes.Value >= 1000 and stat then
		local tags = stat:FindFirstChild("tags")
		toggle("hide own tags", function(_)
			_01_server:FireServer("tags")
		end, tags and tags.Value or false)
	end
end

local Workspace = game:GetService("Workspace")
local Baseplate = Workspace.Baseplate
local v3 = drop("baseplate")

for _, v4 in pairs({ "default studs", "grass", "snow", "green studs", "blue studs", "sand", "wood" }) do
	local v5 = v4
	v3:add(v4, function()
		if v5 == "default studs" then
			Baseplate.Material = Enum.Material.Plastic
			Baseplate.Color = Color3.fromRGB(99, 95, 98)
		end

		if v5 == "grass" then
			Baseplate.Material = Enum.Material.Grass
			Baseplate.Color = Color3.fromRGB(0, 126, 4)
		end

		if v5 == "snow" then
			Baseplate.Material = Enum.Material.Snow
			Baseplate.Color = Color3.fromRGB(176, 176, 176)
		end

		if v5 == "green studs" then
			Baseplate.Material = Enum.Material.Plastic
			Baseplate.Color = Color3.fromRGB(75, 151, 75)
		end

		if v5 == "blue studs" then
			Baseplate.Material = Enum.Material.Plastic
			Baseplate.Color = Color3.fromRGB(0, 85, 255)
		end

		if v5 == "wood" then
			Baseplate.Material = Enum.Material.Wood
			Baseplate.Color = Color3.fromRGB(121, 113, 74)
		end

		if v5 == "sand" then
			Baseplate.Material = Enum.Material.Sand
			Baseplate.Color = Color3.fromRGB(217, 211, 134)
		end
	end)
end

local v4 = drop("lighting")

for _, v5 in pairs({ "default", "morning", "afternoon", "evening", "night" }) do
	local v6 = v5
	v4:add(v5, function()
		local Lighting = game:GetService("Lighting")

		for _, child in pairs(Lighting:GetChildren()) do
			if not (child:IsA("Atmosphere") or child:IsA("BloomEffect") or child:IsA("ColorCorrectionEffect") or child:IsA("DepthOfFieldEffect") or child:IsA("SunRaysEffect")) then
				continue
			end

			child:Destroy()
		end

		local terrain = workspace:FindFirstChildOfClass("Terrain")
		local clouds = terrain and terrain:FindFirstChildOfClass("Clouds")

		if clouds then
			clouds:Destroy()
		end

		if v6 == "default" then
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.Ambient = Color3.fromRGB(138, 138, 138)
			Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
			Lighting.ColorShift_Top = Color3.fromRGB(0, 0, 0)
			Lighting.ColorShift_Bottom = Color3.fromRGB(0, 0, 0)
			Lighting.EnvironmentDiffuseScale = 0
			Lighting.EnvironmentSpecularScale = 0
			Lighting.GlobalShadows = true
			Lighting.ShadowSoftness = 0.5
			Lighting.ExposureCompensation = 0
		end

		if v6 == "morning" then
			Lighting.Brightness = 1.9
			Lighting.ClockTime = 6.5
			Lighting.Ambient = Color3.fromRGB(102, 107, 200)
			Lighting.OutdoorAmbient = Color3.fromRGB(120, 173, 230)
			Lighting.ColorShift_Top = Color3.fromRGB(255, 240, 210)
			Lighting.ColorShift_Bottom = Color3.fromRGB(200, 220, 255)
			Lighting.EnvironmentDiffuseScale = 1.2
			Lighting.EnvironmentSpecularScale = 1
			Lighting.GlobalShadows = true
			Lighting.ShadowSoftness = 0.5
			Lighting.ExposureCompensation = 0.2
			local atmosphere = Instance.new("Atmosphere")
			atmosphere.Density = 0.32
			atmosphere.Offset = 0.18
			atmosphere.Color = Color3.fromRGB(133, 229, 255)
			atmosphere.Decay = Color3.fromRGB(170, 200, 255)
			atmosphere.Glare = 0.18
			atmosphere.Haze = 1
			atmosphere.Parent = Lighting
			local bloomEffect = Instance.new("BloomEffect")
			bloomEffect.Intensity = 0.95
			bloomEffect.Size = 30
			bloomEffect.Threshold = 0.95
			bloomEffect.Enabled = true
			bloomEffect.Parent = Lighting
			local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
			colorCorrectionEffect.Brightness = 0.15
			colorCorrectionEffect.Contrast = 0.28
			colorCorrectionEffect.Saturation = 0.18
			colorCorrectionEffect.TintColor = Color3.fromRGB(220, 240, 255)
			colorCorrectionEffect.Enabled = true
			colorCorrectionEffect.Parent = Lighting
			local depthOfFieldEffect = Instance.new("DepthOfFieldEffect")
			depthOfFieldEffect.FarIntensity = 0.15
			depthOfFieldEffect.FocusDistance = 0
			depthOfFieldEffect.InFocusRadius = 55
			depthOfFieldEffect.NearIntensity = 0.45
			depthOfFieldEffect.Enabled = true
			depthOfFieldEffect.Parent = Lighting
			local sunRaysEffect = Instance.new("SunRaysEffect")
			sunRaysEffect.Intensity = 0.34
			sunRaysEffect.Spread = 0.75
			sunRaysEffect.Enabled = true
			sunRaysEffect.Parent = Lighting

			if terrain then
				local clouds2 = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
				clouds2.Cover = 0.75
				clouds2.Density = 0.28
				clouds2.Color = Color3.fromRGB(172, 197, 255)
				clouds2.Enabled = true
				clouds2.Parent = terrain
			end
		end

		if v6 == "afternoon" then
			Lighting.Brightness = 1.4
			Lighting.ClockTime = 13.5
			Lighting.Ambient = Color3.fromRGB(180, 173, 172)
			Lighting.OutdoorAmbient = Color3.fromRGB(220, 220, 220)
			Lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255)
			Lighting.ColorShift_Bottom = Color3.fromRGB(130, 191, 210)
			Lighting.EnvironmentDiffuseScale = 0.554
			Lighting.EnvironmentSpecularScale = 0.482
			Lighting.GlobalShadows = true
			Lighting.ShadowSoftness = 0.45
			Lighting.ExposureCompensation = 0.32
			local atmosphere = Instance.new("Atmosphere")
			atmosphere.Density = 0.107
			atmosphere.Offset = 0.143
			atmosphere.Color = Color3.fromRGB(138, 139, 166)
			atmosphere.Decay = Color3.fromRGB(250, 235, 235)
			atmosphere.Glare = 0.89
			atmosphere.Haze = 0.36
			atmosphere.Parent = Lighting
			local bloomEffect = Instance.new("BloomEffect")
			bloomEffect.Intensity = 0.4
			bloomEffect.Size = 12
			bloomEffect.Threshold = 0.95
			bloomEffect.Enabled = true
			bloomEffect.Parent = Lighting
			local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
			colorCorrectionEffect.Brightness = 0.14
			colorCorrectionEffect.Contrast = 0.28
			colorCorrectionEffect.Saturation = 0.18
			colorCorrectionEffect.TintColor = Color3.fromRGB(255, 241, 224)
			colorCorrectionEffect.Enabled = true
			colorCorrectionEffect.Parent = Lighting
			local depthOfFieldEffect = Instance.new("DepthOfFieldEffect")
			depthOfFieldEffect.FarIntensity = 0.238
			depthOfFieldEffect.FocusDistance = 12.7
			depthOfFieldEffect.InFocusRadius = 46.825
			depthOfFieldEffect.NearIntensity = 0.794
			depthOfFieldEffect.Enabled = true
			depthOfFieldEffect.Parent = Lighting
			local sunRaysEffect = Instance.new("SunRaysEffect")
			sunRaysEffect.Intensity = 0.175
			sunRaysEffect.Spread = 0.524
			sunRaysEffect.Enabled = true
			sunRaysEffect.Parent = Lighting

			if terrain then
				local clouds2 = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
				clouds2.Cover = 0.571
				clouds2.Density = 0.22
				clouds2.Color = Color3.fromRGB(255, 240, 210)
				clouds2.Enabled = true
				clouds2.Parent = terrain
			end
		end

		if v6 == "evening" then
			Lighting.Brightness = 1.6
			Lighting.ClockTime = 17.6
			Lighting.Ambient = Color3.fromRGB(140, 90, 70)
			Lighting.OutdoorAmbient = Color3.fromRGB(200, 100, 60)
			Lighting.ColorShift_Top = Color3.fromRGB(255, 150, 100)
			Lighting.ColorShift_Bottom = Color3.fromRGB(120, 70, 50)
			Lighting.EnvironmentDiffuseScale = 1
			Lighting.EnvironmentSpecularScale = 0.9
			Lighting.GlobalShadows = true
			Lighting.ShadowSoftness = 0.4
			Lighting.ExposureCompensation = 0.15
			local atmosphere = Instance.new("Atmosphere")
			atmosphere.Density = 0.45
			atmosphere.Offset = 0.28
			atmosphere.Color = Color3.fromRGB(255, 180, 130)
			atmosphere.Decay = Color3.fromRGB(130, 80, 50)
			atmosphere.Glare = 0.25
			atmosphere.Haze = 1.4
			atmosphere.Parent = Lighting
			local bloomEffect = Instance.new("BloomEffect")
			bloomEffect.Intensity = 1.2
			bloomEffect.Size = 34
			bloomEffect.Threshold = 0.85
			bloomEffect.Enabled = true
			bloomEffect.Parent = Lighting
			local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
			colorCorrectionEffect.Brightness = 0.1
			colorCorrectionEffect.Contrast = 0.4
			colorCorrectionEffect.Saturation = 0.22
			colorCorrectionEffect.TintColor = Color3.fromRGB(255, 190, 130)
			colorCorrectionEffect.Enabled = true
			colorCorrectionEffect.Parent = Lighting
			local depthOfFieldEffect = Instance.new("DepthOfFieldEffect")
			depthOfFieldEffect.FarIntensity = 0.28
			depthOfFieldEffect.FocusDistance = 0
			depthOfFieldEffect.InFocusRadius = 50
			depthOfFieldEffect.NearIntensity = 0.7
			depthOfFieldEffect.Enabled = true
			depthOfFieldEffect.Parent = Lighting
			local sunRaysEffect = Instance.new("SunRaysEffect")
			sunRaysEffect.Intensity = 0.5
			sunRaysEffect.Spread = 1
			sunRaysEffect.Enabled = true
			sunRaysEffect.Parent = Lighting

			if terrain then
				local clouds2 = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
				clouds2.Cover = 0.6
				clouds2.Density = 0.32
				clouds2.Color = Color3.fromRGB(255, 160, 110)
				clouds2.Enabled = true
				clouds2.Parent = terrain
			end
		end

		if v6 == "night" then
			Lighting.Brightness = 0.9
			Lighting.ClockTime = 23
			Lighting.Ambient = Color3.fromRGB(105, 105, 140)
			Lighting.OutdoorAmbient = Color3.fromRGB(78, 78, 117)
			Lighting.ColorShift_Top = Color3.fromRGB(100, 110, 140)
			Lighting.ColorShift_Bottom = Color3.fromRGB(60, 70, 100)
			Lighting.EnvironmentDiffuseScale = 0.625
			Lighting.EnvironmentSpecularScale = 0.5
			Lighting.GlobalShadows = true
			Lighting.ShadowSoftness = 0.6
			Lighting.ExposureCompensation = 0.6
			local atmosphere = Instance.new("Atmosphere")
			atmosphere.Density = 0.38
			atmosphere.Offset = 0.3
			atmosphere.Color = Color3.fromRGB(90, 100, 140)
			atmosphere.Decay = Color3.fromRGB(40, 40, 70)
			atmosphere.Glare = 0
			atmosphere.Haze = 1.4
			atmosphere.Parent = Lighting
			local bloomEffect = Instance.new("BloomEffect")
			bloomEffect.Intensity = 0.6
			bloomEffect.Size = 20
			bloomEffect.Threshold = 1.2
			bloomEffect.Enabled = true
			bloomEffect.Parent = Lighting
			local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
			colorCorrectionEffect.Brightness = -0.02
			colorCorrectionEffect.Contrast = 0.2
			colorCorrectionEffect.Saturation = -0.1
			colorCorrectionEffect.TintColor = Color3.fromRGB(170, 190, 255)
			colorCorrectionEffect.Enabled = true
			colorCorrectionEffect.Parent = Lighting
			local depthOfFieldEffect = Instance.new("DepthOfFieldEffect")
			depthOfFieldEffect.FarIntensity = 0.1
			depthOfFieldEffect.FocusDistance = 0
			depthOfFieldEffect.InFocusRadius = 70
			depthOfFieldEffect.NearIntensity = 0.3
			depthOfFieldEffect.Enabled = true
			depthOfFieldEffect.Parent = Lighting

			if terrain then
				local clouds2 = terrain:FindFirstChildOfClass("Clouds") or Instance.new("Clouds")
				clouds2.Cover = 0.55
				clouds2.Density = 0.35
				clouds2.Color = Color3.fromRGB(110, 120, 160)
				clouds2.Enabled = true
				clouds2.Parent = terrain
			end
		end
	end)
end

task.spawn(function()
	local success, result = pcall(function()
		return _03_client:InvokeServer("tools")
	end)

	if success and result then
		for _, v5 in ipairs(result) do
			local v6 = v5
			task.spawn(function()
				addgear(v6.name, v6.cost, v6.icon, v6.eventcolor or nil)
			end)
		end
	end
end)

local function filterString(value)
	return string.sub(value, 1, 2) .. string.rep("#", (math.max(0, #value - 2)))
end

task.spawn(function()
	local success, result = pcall(function()
		return _02_client:InvokeServer("topminute")
	end)

	if success and result then
		for i, v5 in ipairs(result) do
			local v6 = v5
			local v7 = i
			task.spawn(function()
				local clone7 = clone2:Clone()
				clone7.Parent = scroll
				clone7.Visible = true
				local success2, _ = pcall(function()
					local name = v6.name
					clone7.name.Text = "#" .. v7 .. " " .. name
				end)

				if not success2 then
					clone7.name.Text = "error"
				end

				clone7.minute.Text = fn(v6.minutes) .. " minutes"
				local success3, result2 = pcall(function()
					return Players:GetUserThumbnailAsync(
						v6.id,
						Enum.ThumbnailType.HeadShot,
						Enum.ThumbnailSize.Size48x48
					)
				end)

				if success3 and result2 then
					clone7.icon.Image = result2
				end
			end)
			task.wait(0.2)
		end
	end
end)