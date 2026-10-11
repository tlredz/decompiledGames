return {
	allowed = function(instance)
		return instance ~= nil
			and instance:GetAttribute("TutorialStage") == "Done"
			and not instance:GetAttribute("DataResetting")
	end
}