local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Utilities = ReplicatedStorage.Utilities
local Packages = ReplicatedStorage.Packages
local ui = ReplicatedStorage.Client.UI
local Signal = require(Packages.Signal)
local Maid = require(Utilities.Maid)
local ButtonHandler = require(ReplicatedStorage:WaitForChild("LocalModules"):WaitForChild("ButtonHandler"))
local InputObject2 = require(script.Parent.EditorMenuUtil.InputObject2)
local PlayerListUtil = require(ReplicatedStorage.Utilities.PlayerListUtil)
local InterfaceController = require(ReplicatedStorage.Client.Controllers.InterfaceController)
local LocalPlayer = game.Players.LocalPlayer
TweenInfo.new(0.5)
local controlPanelTemplate = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("UI"):WaitForChild("Templates"):WaitForChild("Editor"):WaitForChild("ControlPanelTemplate")
local PanelMenuUtil = {}
PanelMenuUtil.__index = PanelMenuUtil

function PanelMenuUtil:CheckRequirements(p, p2, visible)
	if not (self.Requirements[p] and self.Requirements[p][p2]) then
		return
	end

	local v = self.Requirements[p][p2]

	for k, v2 in pairs(self.Inputs[p]) do
		if table.find(v, k) then
			v2.Frame.Visible = visible
		end
	end
end

function PanelMenuUtil.CheckIfEdited(p)
	for _, input in pairs(p.Inputs) do
		for k, v in pairs(input) do
			if v:GetValue() == v.Default then
				continue
			end

			warn(k, ": ", v:GetValue(), "~=", v.Default)
			return true
		end
	end

	return false
end

function PanelMenuUtil:SwitchPage(currentOption: string?, _: string?)
	self.CurrentOption = currentOption

	for _, child in self.Pages:GetChildren() do
		child.Visible = child.Name == self.CurrentOption
	end

	for _, button in self.Choices:GetChildren() do
		if not button:IsA("ImageButton") then
			continue
		end

		local selected = button:FindFirstChild("Selected")
		selected.Visible = button.Name == self.CurrentOption
	end
end

function PanelMenuUtil.SwitchSubmenuPage(p, p2: string?)
	for _, child in p.ColorMenu.Sections:GetChildren() do
		child.Visible = child.Name == p2
	end

	for _, button in p.ColorMenu.Choices:GetChildren() do
		if not button:IsA("GuiButton") then
			continue
		end

		local selected = button:FindFirstChild("Selected")
		selected.Visible = button.Name == p2
	end
end

function PanelMenuUtil:_SetPlayerPage(items)
	if self.PlayerPage then
		self.PlayerPage:Destroy()
		self.PlayerPage = nil
	end

	self.PlayerPage = PlayerListUtil.new()
	local v = { Red = Color3.fromRGB(255, 82, 134), Yellow = Color3.fromRGB(255, 247, 0) }

	local function CreateCommand(name, item)
		local clone = self.PlayerPage.Frame.CommandsFrame.Template:Clone()
		clone:SetAttribute("Command", name)
		clone.Name = name
		clone.TextLabel.Text = item.Alias or name
		clone.ImageColor3 = item.Color and v[item.Color] or clone.ImageColor3
		clone.LayoutOrder = item.LayoutOrder
		clone.Visible = true
		clone.Parent = self.PlayerPage.Frame.CommandsFrame
		ButtonHandler(clone)
		return clone
	end

	local flag = false

	local function ShowPrompt(confirmText, selectedPlayers, alias: string?)
		local v2 = #selectedPlayers ~= 1 and " the selected Players" or selectedPlayers[1].Name
		InterfaceController.CreateConfirmationPrompt:Fire({
			header = confirmText .. "?",
			description = "Are you sure you want to " .. (alias or confirmText) .. " " .. v2 .. "?",
			onConfirm = function()
				flag = false
				self.ValueChanged:Fire("Players", confirmText, selectedPlayers)
			end,
			ConfirmText = confirmText,
			onCancel = function()
				flag = false
			end
		})
	end

	local flag2 = false

	for k, item in pairs(items) do
		local command = CreateCommand(k, item)
		local v2 = item
		local confirmText = k
		command.Activated:Connect(function()
			if flag or flag2 then
				return
			end

			flag2 = true
			task.delay(0.25, function()
				flag2 = false
			end)
			local selectedPlayers = self.PlayerPage:GetSelectedPlayers()
			local index = not v2.AllowSelf and table.find(selectedPlayers, LocalPlayer)

			if index then
				table.remove(selectedPlayers, index)
			end

			if not v2.TwoFactor then
				self.ValueChanged:Fire("Players", command:GetAttribute("Command"), selectedPlayers)
				return
			end

			flag = true
			ShowPrompt(confirmText, selectedPlayers, v2.Alias)
		end)
	end

	local function RefreshCommands(list, p)
		local count = #list
		warn(count, p)
		local v2 = p <= count
		local index = table.find(list, LocalPlayer)

		for _, button in ipairs(self.PlayerPage.Frame.CommandsFrame:GetChildren()) do
			if not (button:IsA("ImageButton") and button.Name ~= "Template") then
				continue
			end

			local command = button:GetAttribute("Command")
			local item = items[command]

			if count == 0 then
				button.Visible = false

				if button.Visible then
					button.TextLabel.Text = item.Alias or command
				end
			elseif count > 0 and count < p then
				button.Visible = true
				button.TextLabel.Text = item.Alias or command

				if item.OnePlayer then
					button.Visible = count == 1
				end
			elseif v2 then
				button.Visible = item.AllPlayers or false

				if button.Visible then
					button.TextLabel.Text = (item.Alias or command) .. " All"
				end
			end

			if not index or (item.AllowSelf or v2) then
				continue
			end

			button.Visible = false
		end
	end

	self._maid:GiveTask(self.PlayerPage.SelectionUpdated:Connect(RefreshCommands))
	RefreshCommands({}, 1)
	self.PlayerPage.Frame.Players.TextButton.Activated:Connect(function()
		self.PlayerPage:ToggleAllFrame(#self.PlayerPage:GetSelectedPlayers() < #Players:GetPlayers())
	end)
	return self.PlayerPage.Frame
end

function PanelMenuUtil:_Load()
	local template = self.Sections.Choices.Template
	local pageTemplate = self.Pages.PageTemplate
	self.Inputs = {}
	local v = nil

	for k, v2 in pairs(self.Config) do
		if v2.Default then
			v = k
		end

		local clone = template:Clone()
		clone.Name = v2.Alias or k

		if v2.Icon then
			clone.Icon.Image = v2.Icon
		elseif v2.ButtonText then
			clone.TextLabel.Text = v2.ButtonText
		end

		local v3 = k
		local v4 = v2
		clone.Activated:Connect(function()
			_G.Sounds.Click:Play()
			self:SwitchPage(v3, v4.Alias)
			self.Pages.ImageTransparency = v4.HidePageImage and 1 or 0
		end)
		clone.LayoutOrder = v2.LayoutOrder

		if v2.IconSize then
			clone.Icon.Size = v2.IconSize
		end

		if v2.ButtonSize then
			clone.Size = v2.ButtonSize
		end

		clone.Parent = self.Choices
		clone.Visible = true
		local clone2

		if v2.Type == "PlayerList" then
			clone2 = self:_SetPlayerPage(v2.Properties)
		else
			local v5 = tostring(k)
			self.Inputs[v5] = {}
			clone2 = pageTemplate:Clone()

			for k2, property in pairs(v2.Properties) do
				local v6 = InputObject2.new(property)
				v6:SetName(property.Alias or k2)
				v6.Frame.Name = k2
				v6.Frame.LayoutOrder = property.LayoutOrder or 1

				if property.Requirement then
					if not self.Requirements[k] then
						self.Requirements[k] = {}
					end

					if not self.Requirements[k][property.Requirement] then
						self.Requirements[k][property.Requirement] = {}
					end

					table.insert(self.Requirements[k][property.Requirement], k2)
				end

				v6.Frame.Parent = clone2
				local v7 = k
				local v8 = k2
				local v9 = property
				v6.Changed:Connect(function(p)
					self.ValueChanged:Fire(v7, v8, p)

					if v9.Type == "Toggle" then
						self:CheckRequirements(v7, v8, p)
					end
				end)
				local v10 = tostring(k2)
				self.Inputs[v5][v10] = v6
			end
		end

		clone2.Name = k
		clone2.Parent = self.Pages
	end

	if v then
		self:SwitchPage(v)
	end
end

function PanelMenuUtil.RestorePreviousSettings(p)
	for k, input in pairs(p.Inputs) do
		for k2, v in pairs(input) do
			if v:GetValue() == v.Default then
				print(k, k2, " is default")
			else
				p.ValueChanged:Fire(k, k2, v:GetValue())
			end
		end
	end
end

function PanelMenuUtil:Destroy()
	self._SubmenuMaid:Destroy()
	self._maid:Destroy()
end

function PanelMenuUtil.new(config)
	local self = setmetatable({}, PanelMenuUtil)
	self.Config = config
	self._maid = Maid.new()
	self._SubmenuMaid = Maid.new()
	self.Requirements = {}
	self.ValueChanged = Signal.new()
	self._maid:GiveTask(self.ValueChanged)
	local clone = controlPanelTemplate:Clone()
	self._maid:GiveTask(clone)
	self.Frame = clone
	self.Frame.Name = "Editor"
	self.Sections = self.Frame:WaitForChild("Menu"):WaitForChild("Sections")
	self.Choices = self.Sections:WaitForChild("Choices")
	self.Pages = self.Sections:WaitForChild("Pages")
	self:_Load()
	self.Edits = {}
	self.Hidden = true
	self.Frame.AnchorPoint = self.Hidden and Vector2.new(1, 0.5) or Vector2.new(0, 0.5)
	return self
end

return PanelMenuUtil