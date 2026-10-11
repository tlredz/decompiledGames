local LocalPlayer = game.Players.LocalPlayer
local CatalogModule = require(game.ReplicatedStorage.CatalogModule)
local AvatarViewportFactory = require(game.ReplicatedStorage.CatalogModule.AvatarViewportFactory)
local NumbersUtil = require(game.ReplicatedStorage.Modules.Util.NumbersUtil)
local CollectionService = game:GetService("CollectionService")
local likesLeaderboard = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("LikesLeaderboard")
local scriptTemplates = likesLeaderboard:WaitForChild("ScriptTemplates")
local main = likesLeaderboard:WaitForChild("Main")
local scrollingFrame = main:WaitForChild("ScrollingFrame")
local timeDuration = main:WaitForChild("TimeDuration")

function Clear()
	for _, v in pairs(CollectionService:GetTagged(script:GetFullName())) do
		v:Destroy()
	end
end

function UpdateLeaderboard()
	Clear()
	UpdateLikeCount()
	local v = game.ReplicatedStorage.Events.GetMostLikesLeaderboard:InvokeServer({
		TimeDuration = timeDuration:GetAttribute("Value")
	})

	for childName, v2 in pairs(v) do
		local userId = v2.UserId
		local username = v2.Username
		local likeCount = v2.LikeCount

		if childName <= 3 then
			local child = scrollingFrame.Top3:FindFirstChild(childName)
			child.LikeCount.Text = NumbersUtil:addComas(likeCount) .. " Likes"
			child.PlayerName.Text = (childName == 1 and "[🏆]" or childName == 2 and "[🥈]" or childName == 3 and "[🥉]" or false) .. " " .. username
			task.defer(function()
				local humanoidDescriptionFromUserId = game.Players:GetHumanoidDescriptionFromUserId(userId)
				humanoidDescriptionFromUserId.GraphicTShirt = 0
				local v3 = CatalogModule:ValidateHumanDesc(humanoidDescriptionFromUserId)

				if v3.Pants == 0 then
					CatalogModule:ApplyDefaultClothing(v3)
				elseif v3.Shirt == 0 then
					v3.Shirt = 855776103
				end

				local draggableVPFNPC = AvatarViewportFactory:CreateDraggableVPFNPC(v3, Enum.HumanoidRigType.R15)
				draggableVPFNPC.Size = UDim2.fromScale(2, 1)
				draggableVPFNPC:SetAttribute("ZoomingEnabled", false)
				draggableVPFNPC:SetAttribute("CameraOffsettingDisabled", true)
				draggableVPFNPC:SetAttribute("DraggingDisabled", true)
				CollectionService:AddTag(draggableVPFNPC, script:GetFullName())
				draggableVPFNPC.Parent = child
				local humanoid = draggableVPFNPC:FindFirstChildWhichIsA("Humanoid", true)
				local track = (humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator", humanoid)):LoadAnimation(child:FindFirstChildOfClass("Animation"))
				track.Priority = Enum.AnimationPriority.Action4
				track.Looped = true
				track:Play()
			end)
		else
			local clone = scriptTemplates.PlayerCard:Clone()
			clone.PlayerName.Text = username
			clone.LikeCount.Text = "[#" .. childName .. "] " .. NumbersUtil:addComas(likeCount) .. " Likes"
			clone.PlayerImage.Image = "rbxthumb://type=Avatar&id=" .. userId .. "&w=150&h=150"
			clone.LayoutOrder = childName
			CollectionService:AddTag(clone, script:GetFullName())
			clone.Parent = scrollingFrame.Remaining
		end
	end
end

timeDuration:GetAttributeChangedSignal("Value"):Connect(UpdateLeaderboard)
main:GetPropertyChangedSignal("Visible"):Connect(function()
	if main.Visible then
		UpdateLeaderboard()
	end
end)
local visible = false

function ToggleOpen(p)
	if p == nil then
		visible = not visible
	else
		visible = p
	end

	if visible then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(likesLeaderboard)
	end

	main.Visible = visible
	game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(not visible, { "Likes" }, visible)
end

local likes = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild("DropdownMenu"):WaitForChild("List"):WaitForChild("List"):WaitForChild("Likes")
likes.Activated:Connect(function()
	ToggleOpen()
end)
main.Exit.Activated:Connect(function()
	ToggleOpen(false)
end)

function UpdateLikeCount()
	if timeDuration:GetAttribute("Value") == "Weekly" then
		main.MyLikes.Text = NumbersUtil:addComas(LocalPlayer:GetAttribute("LikesThisWeek") or 0) .. " people have liked your outfit this week"
	elseif timeDuration:GetAttribute("Value") == "Monthly" then
		main.MyLikes.Text = NumbersUtil:addComas(LocalPlayer:GetAttribute("LikesThisMonth") or 0) .. " people have liked your outfit this month"
	else
		main.MyLikes.Text = NumbersUtil:addComas(LocalPlayer:GetAttribute("Likes") or 0) .. " people have liked your outfit all time"
	end
end

LocalPlayer:GetAttributeChangedSignal("Likes"):Connect(UpdateLikeCount)
LocalPlayer:GetAttributeChangedSignal("LikesThisWeek"):Connect(UpdateLikeCount)
LocalPlayer:GetAttributeChangedSignal("LikesThisMonth"):Connect(UpdateLikeCount)
UpdateLikeCount()

local function UpdateOpenButtonLabel() -- 1 equivalent call inferred from this helper
	likes.HoverTextLabel.Text = (LocalPlayer:GetAttribute("Likes") or 0) .. " Like" .. (LocalPlayer:GetAttribute("Likes") == 1 and "" or "s")
end

LocalPlayer:GetAttributeChangedSignal("Likes"):Connect(UpdateOpenButtonLabel)
UpdateOpenButtonLabel() -- inferred equivalent call