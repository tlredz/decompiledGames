local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local MobileDigConfig = require(ReplicatedStorage.Shared.MobileDigConfig)
local MobileDigEligibility = {
	isMobile = function()
		return UserInputService.TouchEnabled
			and not (UserInputService.KeyboardEnabled or GuiService:IsTenFootInterface())
	end
}

function MobileDigEligibility.enabled()
	local mobile = MobileDigEligibility.isMobile()

	if mobile then
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			mobile = Players.LocalPlayer:GetAttribute(MobileDigConfig.Attribute) == true
		else
			mobile = false
		end
	end

	return mobile
end

function MobileDigEligibility.start()
	local v = false

	local function enroll()
		if v or not MobileDigEligibility.isMobile() then
			return
		end

		v = true
		task.spawn(function()
			local child = ReplicatedStorage:WaitForChild(MobileDigConfig.RemoteName)

			if MobileDigEligibility.isMobile() then
				child:FireServer(true, false, false)
			else
				v = false
			end
		end)
	end

	UserInputService:GetPropertyChangedSignal("TouchEnabled"):Connect(enroll)
	UserInputService:GetPropertyChangedSignal("KeyboardEnabled"):Connect(enroll)

	if not v and MobileDigEligibility.isMobile() then
		v = true
		task.spawn(function()
			local child = ReplicatedStorage:WaitForChild(MobileDigConfig.RemoteName)

			if MobileDigEligibility.isMobile() then
				child:FireServer(true, false, false)
			else
				v = false
			end
		end)
	end
end

return MobileDigEligibility