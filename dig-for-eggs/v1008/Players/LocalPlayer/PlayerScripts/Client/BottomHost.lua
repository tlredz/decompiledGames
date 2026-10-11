local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BottomDisplayConfig = require(ReplicatedStorage.Shared.BottomDisplayConfig)
local BottomHostMessages = require(script.Parent.BottomHostMessages)
local Theme = require(script.Parent.UI.Theme)
local BottomHostNameplate = require(script.Parent.BottomHostNameplate)
local flag = false
return {
	start = function()
		if flag then
			return
		end

		flag = true
		local bubbleChatConfiguration = TextChatService:WaitForChild("BubbleChatConfiguration")
		bubbleChatConfiguration.Enabled = true

		function TextChatService.OnBubbleAdded(_, parent)
			if parent and not parent:IsA("Model") then
				parent = parent.Parent
			end

			if parent and parent:HasTag(BottomDisplayConfig.HostTag) then
				local bubbleChatMessageProperties = Instance.new("BubbleChatMessageProperties")
				bubbleChatMessageProperties.FontFace = Theme.Fonts.SemiBold
				return bubbleChatMessageProperties
			else
				return nil
			end
		end

		local v = {}

		local function add(model) -- 1 equivalent call inferred from this helper
			if model:IsA("Model") and v[model] == nil then
				v[model] = {
					NextBubble = 0,
					MessageIndex = 1,
					Nameplate = BottomHostNameplate(model)
				}
			end
		end

		local function remove(k) -- 1 equivalent call inferred from this helper
			local v2 = v[k]

			if v2 and v2.Nameplate then
				v2.Nameplate:Destroy()
			end

			v[k] = nil
		end

		CollectionService:GetInstanceAddedSignal(BottomDisplayConfig.HostTag):Connect(add)
		CollectionService:GetInstanceRemovedSignal(BottomDisplayConfig.HostTag):Connect(remove)

		for _, v2 in CollectionService:GetTagged(BottomDisplayConfig.HostTag) do
			add(v2) -- inferred equivalent call
		end

		local total = 0
		RunService.Heartbeat:Connect(function(dt)
			total += dt

			if total < 0.5 then
				return
			end

			total = 0
			local character = Players.LocalPlayer.Character
			local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local currentCamera = workspace.CurrentCamera

			if not humanoidRootPart or not humanoid or humanoid.Health <= 0 or not currentCamera then
				return
			end

			for k, v2 in v do
				if k.Parent then
					local head = k:FindFirstChild("Head")

					if head and head:IsA("BasePart") then
						if not v2.Nameplate then
							v2.Nameplate = BottomHostNameplate(k)
						end

						local v3 = math.min(BottomDisplayConfig.BubbleDistance, bubbleChatConfiguration.MaxDistance)

						if not (v3 < (humanoidRootPart.Position - head.Position).Magnitude or v3 < (currentCamera.CFrame.Position - head.Position).Magnitude or os.clock() < v2.NextBubble) then
							v2.NextBubble = os.clock() + math.max(1, bubbleChatConfiguration.BubbleDuration) + 2
							local v4 = BottomHostMessages.get(v2.MessageIndex)

							if not v4 then
								v4 = BottomHostMessages.get(1)
								v2.MessageIndex = 1
							end

							TextChatService:DisplayBubble(head, v4)
							v2.MessageIndex = v2.MessageIndex % #BottomDisplayConfig.Messages + 1
						end
					end
				else
					remove(k) -- inferred equivalent call
				end
			end
		end)
	end
}