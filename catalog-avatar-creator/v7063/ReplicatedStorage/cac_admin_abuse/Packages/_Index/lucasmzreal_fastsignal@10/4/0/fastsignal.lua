--!native
local bindableEvent = Instance.new("BindableEvent")
local flag = false
bindableEvent.Event:Connect(function()
	flag = true
end)
bindableEvent:Fire()
bindableEvent:Destroy()
return (flag == false or false) and require(script.Deferred) or require(script.Immediate)