local CollectionService = game:GetService("CollectionService")
local ScavengerHunt = { END_TIME = 0, ACTIVE = true, TAG = "ScavengerHunt" }

function ScavengerHunt:GetTimeUntilEnd()
	return (math.max(ScavengerHunt.END_TIME - workspace:GetServerTimeNow(), 0))
end

function ScavengerHunt.IsEventActive(_)
	if not ScavengerHunt.ACTIVE then
		return false
	end

	local _ = ScavengerHunt.END_TIME > 0 and ScavengerHunt:GetTimeUntilEnd() > 0
	return true
end

function ScavengerHunt.CleanupEvent(_)
	for _, v in CollectionService:GetTagged(ScavengerHunt.TAG) do
		pcall(v.Destroy, v)
	end
end

return ScavengerHunt