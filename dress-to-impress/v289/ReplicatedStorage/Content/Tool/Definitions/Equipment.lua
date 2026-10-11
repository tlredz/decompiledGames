local parentModule = require(script.Parent.Parent)

local function createAnimation(p: number) -- 1 equivalent call inferred from this helper
	local animation = Instance.new("Animation")
	animation.AnimationId = `rbxassetid://{p}`
	return animation
end

local Equipment = { parentModule.new({
		Name = "Watering Can",
		Type = parentModule.Type.Equipment,
		Icon = 132652163066420,
		Metadata = {
			InstanceProps = { PercentageFull = 100 },
			ComponentProps = { Theme = "GardenOfEden" },
			CannotRemove = true,
			Animation = createAnimation(84425022777248) -- inferred equivalent call
		}
	}) }

for _, v in Equipment do
	v.Metadata.InstanceProps = v.Metadata.InstanceProps or {}
	v.Metadata.InstanceProps.Equipped = false
end

return Equipment