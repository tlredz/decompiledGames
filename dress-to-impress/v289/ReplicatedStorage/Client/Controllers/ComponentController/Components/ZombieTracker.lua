local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")
local Players = game:GetService("Players")
game:GetService("RunService")
local Component = require(ReplicatedStorage.Packages.Component)
local Janitor = require(ReplicatedStorage.Packages.Janitor)
local LocalPlayer = Players.LocalPlayer
local v = Component.new({
	Tag = "ZombieTracker",
	Ancestors = { workspace },
	Extensions = {}
})

function v:Construct()
	self.Instance = self.Instance
	self.Janitor = Janitor.new()
end

function v:SetHighlight()
	if self.Highlight then
		self.Highlight:Destroy()
	end

	self.Highlight = Instance.new("Highlight")
	self.Highlight.FillTransparency = 1
	self.Highlight.OutlineTransparency = 0
	self.Highlight.OutlineColor = self.Owner == LocalPlayer and Color3.fromRGB(0, 184, 255)
		or Color3.fromRGB(255, 0, 64)
	self.Highlight.Parent = self.InfectedCharacter
end

function v:Start()
	local function onInfectedPlayerChange()
		local child = Players:FindFirstChild((self.Instance:GetAttribute("Owner")))

		if not child then
			warn("no player")
			return
		end

		self.Owner = child
		self.InfectedCharacter = self.Owner.Character

		if self.InfectionConn then
			self.InfectionConn:Disconnect()
		end

		if self.Owner and self.InfectedCharacter then
			self.InfectionConn = self.InfectedCharacter.AncestryChanged:Connect(function()
				if not self.InfectedCharacter.Parent and self.Owner:IsDescendantOf(Players) then
					task.delay(0.1, function()
						onInfectedPlayerChange()
					end)
				end
			end)
			self:SetHighlight()
		else
			warn("NO CHAR for ", self.Owner)
		end
	end

	self.Instance:GetAttributeChangedSignal("Owner"):Connect(function()
		onInfectedPlayerChange()
	end)
	onInfectedPlayerChange()
end

function v.Stop(p)
	p.Janitor:Destroy()

	if p.Highlight then
		p.Highlight:Destroy()
	end
end

function v.HeartbeatUpdate(_, _: number) end

return v