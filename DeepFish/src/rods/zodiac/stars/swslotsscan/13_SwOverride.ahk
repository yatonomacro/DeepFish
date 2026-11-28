
SwOverride(i, k, z, now) {
	global SwOverK, SwOverT, SwOverL, SwOverR, SwOverS, SwRecZ
	if (SwOverK != k * 16 + z or now - SwOverL > 0.1)
		{
		SwOverK := k * 16 + z
		SwOverT := now
		}
	SwOverL := now
	if (now - SwOverT < 0.2)
		return
	if (SwOverR != z)
		{
		SwOverR := z
		SwRecZ := -1
		if (SwRecover(i, z))
			return
		}
	SwOverS := k
	SwLog("veto override slot " . k . " for " . SwZodiac(z))
	SwDoClick(k, now)
}

SwCursorGuard() {
	global RobloxHwnd, MacroRunning, FishBarLeft, FishBarRight, FishBarTop, FishBarBottom, WindowHeight, LookDownX, LookDownY
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwPreNudgeAt, SwStop, SwDwell, SwClickSlot, SwClickAt, SwFastClicks
	global SwPressK, SwHov1, SwMoveOn, SwHyb, SwWantK, SwLockN, SwLockFail, SwStopWhy, SwWantStrk
	if (!MacroRunning or !RobloxHwnd or !WinActive("ahk_id " . RobloxHwnd))
		return false
	if (SwPressK)
		return false
	moved := false
	if (SwPreK)
		{
		CoordMode, Mouse, Screen
		MouseGetPos, mx, my
		el := SwNow() - SwPreAt
		if (Abs(mx - SwPreX - SwPreNudge) > 2 or Abs(my - SwPreY) > 2)
			{
			CoordMode, Mouse, Client
			SwPreK := 0
			SwDwell := false
			moved := true
			SwLog("prehover ended (cursor moved)")
			if (SwWantK and (Abs(mx - SwPreX - SwPreNudge) > 8 or Abs(my - SwPreY) > 8))
				{
				SwWantStrk := SwWantStrk + 1
				if (SwWantStrk >= 3)
					{
					SwWantK := 0
					SwLockN++
					SwLockFail := true
					SwStop := true
					SwStopWhy := "cursor locked"
					SwLog("stop: cursor locked (" . mx . "," . my . " vs " . SwPreX . "," . SwPreY . ")")
					}
				}
			}
		else if (SwStop or el >= 0.8)
			{
			CoordMode, Mouse, Client
			SwPreEnd(SwStop ? "stop" : "timeout")
			return true
			}
		else if (SwDwell and SwFastClicks and SwPreK = SwClickSlot and SwNow() - SwClickAt >= SwMoveOn - SwHyb)
			{
			rem := SwMoveOn - (SwNow() - SwClickAt)
			if (rem > 0)
				PreciseSleep(rem * 1000)
			CoordMode, Mouse, Client
			SwPreNext()
			return false
			}
		else
			{
			h1 := SwFastClicks ? SwHov1 : 0.075
			if (!SwPreNudge and el >= h1 - SwHyb)
				{
				rem := h1 - el
				if (rem > 0)
					PreciseSleep(rem * 1000)
				MouseMove, % SwPreX + 1, % SwPreY, 0
				SwPreNudge := 1
				SwPreNudgeAt := SwNow()
				}
			CoordMode, Mouse, Client
			return false
			}
		}
	MouseGetPos, mx, my
	if (my < FishBarTop - 0.03 * WindowHeight or my > FishBarBottom or mx < FishBarLeft or mx > FishBarRight)
		return false
	MouseMove, %LookDownX%, %LookDownY%, 0
	if (moved)
		SwParkSet()
	SwLog("cursor parked from " . mx . "," . my)
	return true
}
