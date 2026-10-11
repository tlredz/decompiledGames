local Main = {}
local LocalPlayer = game.Players.LocalPlayer
local caclp = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("CACLP")
local holder = caclp:WaitForChild("Holder")
local frames = holder:WaitForChild("Frames")

function Main:OpenFrame(value)
	for _, guiObject in pairs(frames:GetChildren()) do
		if not guiObject:IsA("GuiObject") then
			continue
		end

		local visible

		if guiObject == value then
			visible = true
		elseif typeof(value) == "string" then
			visible = guiObject.Name == value
		else
			visible = false
		end

		guiObject.Visible = visible
	end
end

function Main.PopupMessage(_, state)
	if state.Message then
		if state.Success then
			state.Message = "<font color=\"#00ff00\">[Success]:</font> " .. state.Message
		elseif state.Success == false then
			state.Message = "<font color=\"#ff0000\">[Error]:</font> " .. state.Message
		end

		game.ReplicatedStorage.Events.ClientPopupMessage:Fire(state.Message)
	end
end

local loyaltyProgramme = LocalPlayer.PlayerGui:WaitForChild("Buttons"):WaitForChild("TopBar"):WaitForChild(
	"LoyaltyProgramme",
	2
)
local v = false

function Main:ToggleOpen(visible, p)
	if visible == nil then
		holder.Visible = not holder.Visible
	else
		holder.Visible = visible
	end

	if holder.Visible then
		v = p
	end

	if holder.Visible then
		game.ReplicatedStorage.Events.ClientOnGuiOpened:Fire(caclp)

		if v then
			game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(false, { loyaltyProgramme.Name }, true)
		end

		if game.PlaceId == 7061415250 then
			local RunService = game:GetService("RunService")

			if not RunService:IsStudio() then
				Main:OpenFrame(frames.NotAvailableOnTestServer)
				return
			end
		end

		Main:OpenFrame(frames.RedeemRewards)
	elseif v then
		game.ReplicatedStorage.Events.ClientToggleUIVisible:Fire(true)
	end
end

if loyaltyProgramme then
	loyaltyProgramme.Activated:Connect(function()
		Main:ToggleOpen(nil, true)
	end)
end

holder.Exit.Activated:Connect(function()
	Main:ToggleOpen(false)
end)
game.ReplicatedStorage.Events.ClientOnGuiOpened.Event:Connect(function(p)
	if holder.Visible and p ~= caclp then
		Main:ToggleOpen(false)
	end
end)
return Main