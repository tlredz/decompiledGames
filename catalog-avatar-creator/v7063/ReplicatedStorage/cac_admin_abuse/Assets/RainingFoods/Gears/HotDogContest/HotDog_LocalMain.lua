local parent = script.Parent
local button1DownConnection = nil

function onButton1Down(p)
	script.Parent.Opponent.Value = nil

	if p ~= nil and p.Target ~= nil and p.Target.Parent ~= nil then
		local humanoid = p.Target.Parent:FindFirstChild("Humanoid")

		if humanoid ~= nil then
			local playerFromCharacter = game.Players:GetPlayerFromCharacter(humanoid.Parent)

			if playerFromCharacter ~= nil then
				script.Parent.Opponent.Value = playerFromCharacter
			end
		end
	end
end

function onEquippedLocal(p)
	if p == nil then
		print("Mouse not found")
	else
		button1DownConnection = p.Button1Down:connect(function()
			onButton1Down(p)
		end)
	end
end

function onUnequippedLocal()
	button1DownConnection:disconnect()
end

parent.Unequipped:connect(onUnequippedLocal)
parent.Equipped:connect(onEquippedLocal)