local v = { SiteMargin = 8, SiteLeaveMargin = 12 }

function v.mode(p, p2, p3, p4, p5)
	if not p2 then
		return nil
	end

	if p then
		return "Surface"
	end

	if not (p3 and p4) then
		return nil
	end

	local siteLeaveMargin

	if p5 == "Plot" then
		siteLeaveMargin = v.SiteLeaveMargin
	else
		siteLeaveMargin = v.SiteMargin
	end

	if
		p2.X >= p3.X - siteLeaveMargin
		and p2.X <= p4.X + siteLeaveMargin
		and p2.Z >= p3.Z - siteLeaveMargin
		and p2.Z <= p4.Z + siteLeaveMargin
	then
		return "Plot"
	end

	return "DigSite"
end

return table.freeze(v)