local GroupService = game:GetService("GroupService")
task.wait(60)

if not game.Players.LocalPlayer:IsInGroup(15102943) then
	local bindableFunction = Instance.new("BindableFunction")

	function bindableFunction.OnInvoke(p: string)
		if p == "Yes" then
			GroupService:PromptJoinAsync(15102943)
		end
	end

	local StarterGui = game:GetService("StarterGui")
	StarterGui:SetCore("SendNotification", {
		Title = "Join Group",
		Text = "Would you like to join our Roblox Group?",
		Icon = `rbxthumb://type=GroupIcon&id={15102943}&w=150&h=150`,
		Duration = 7,
		Callback = bindableFunction,
		Button1 = "Yes",
		Button2 = "No"
	})
end