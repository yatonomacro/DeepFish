
SwTip(now) {
	global SwTipT, SwPhase, SwLit, SwK0, SwOrder, SwClicks, SwStop, SwStopWhy, SwStarsValid, SwStarFound, SwFound, TooltipX, Tooltip13, MgInPlay
	if (now - SwTipT < 0.25)
		return
	SwTipT := now
	if (!MgInPlay)
		return
	if (!SwStarFound)
		txt := "Stellarwave: stars not found"
	else if (!SwPhase)
		txt := "Stellarwave: tracking"
	else if (SwStop)
		txt := "Stellarwave: stopped (" . SwStopWhy . ")"
	else
		txt := "Stellarwave: " . SwLit . "/12 lit, " . SwOrder.Length() . " signs seen, " . SwClicks . " clicked" . ((SwLit < 12) ? ", next " . SwZodiac(SwLit) : "")
	tooltip, %txt%, %TooltipX%, %Tooltip13%, 13
}
