local LiveAdminRules = {
	isActive = function(data, p)
		if
			type(data) == "table"
			and data.released ~= true
			and type(data.id) == "string"
			and type(data.jobId) == "string"
			and type(data.adminUserId) == "number"
			and type(data.adminDisplayName) == "string"
			and type(data.startedAtMs) == "number"
			and type(data.expiresAtMs) == "number"
		then
			return p < data.expiresAtMs
		else
			return false
		end
	end
}

function LiveAdminRules.claim(p, p2, p3)
	if LiveAdminRules.isActive(p, p3) then
		return nil
	end

	return p2
end

function LiveAdminRules.renew(p, data, p2)
	if not LiveAdminRules.isActive(p, p2) or p.id ~= data.id or p.jobId ~= data.jobId then
		return nil
	end

	local clone = table.clone(p)
	clone.expiresAtMs = data.expiresAtMs
	return clone
end

function LiveAdminRules.release(p, p2)
	if type(p) == "table" and p.id == p2.id and p.jobId == p2.jobId then
		return { id = p2.id, jobId = p2.jobId, released = true }
	end

	return nil
end

function LiveAdminRules.emergeAlpha(p, p2, p3, p4)
	return (math.clamp((p2 - p - p3) / p4, 0, 1))
end

return LiveAdminRules