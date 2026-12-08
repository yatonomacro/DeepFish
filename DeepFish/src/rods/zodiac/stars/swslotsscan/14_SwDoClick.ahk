
SwDoClick(k, now) {
	global RobloxHwnd, PrecisionDown, PrecisionUpAt, SwFishX, SwSB, SwFrTop, FishBarTop, SwClickLit, SwClickSlot, SwLit, SwLockFail, SwLockN, SwStop, SwStopWhy, SwLastStep, SwFastClicks
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwPreNudgeAt, ControlMode, MacroRunning
	global SwDwell, SwPressN, SwWantK, SwWantT, SwWantNom, SwWantPre, SwWantSx, SwWantSy, SwWantCx, SwWantCy, SwPressK, SwPressQ, SwPressMs, SwPressDecT, SwPressNom, SwPressCx, SwPressCy, SwPressPre, SwPressSx, SwPressSy, SwHov1, SwHov2, SwHyb
	global SwWantStrk, SwPressLit
	if (SwPressK)
		return false
	if (!RobloxHwnd or !WinActive("ahk_id " . RobloxHwnd))
		return false
	wasWant := SwWantK
	atomic := (ControlMode = "Manual" or !MacroRunning)
	nomA := 0
	if (PrecisionDown or GetKeyState("LButton"))
		{
		send {lbutton up}
		PrecisionDown := false
		DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
		}
	if (wasWant = k)
		{
		cx := SwWantCx
		cy := SwWantCy
		sx := SwWantSx
		sy := SwWantSy
		}
	else
		{
		cx := Round(SwSlotX(k))
		if (Abs(SwFishX - cx) < 20 * SwSB)
			cx := cx + ((SwFishX >= cx) ? -Round(22 * SwSB) : Round(22 * SwSB))
		cy := Round(FishBarTop) + SwFrTop + Round(44 * SwSB)
		VarSetCapacity(pt, 8, 0)
		NumPut(cx, pt, 0, "Int")
		NumPut(cy, pt, 4, "Int")
		DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &pt)
		sx := NumGet(pt, 0, "Int")
		sy := NumGet(pt, 4, "Int")
		}
	h1 := SwFastClicks ? SwHov1 : 0.075
	h2 := SwFastClicks ? SwHov2 : 0.075
	CoordMode, Mouse, Screen
	pre := false
	if (SwPreK = k and Abs(sx - SwPreX) <= 3 and Abs(sy - SwPreY) <= 3)
		{
		MouseGetPos, mx, my
		if (Abs(mx - SwPreX - SwPreNudge) <= 2 and Abs(my - SwPreY) <= 2)
			{
			pre := true
			sx := SwPreX
			sy := SwPreY
			}
		}
	if (!pre)
		{
		MouseMove, %sx%, %sy%, 0
		SwPreX := sx
		SwPreY := sy
		SwPreK := k
		SwPreNudge := 0
		SwPreNudgeAt := 0
		SwPreAt := SwNow()
		SwDwell := false
		if (!atomic)
			{
			CoordMode, Mouse, Client
			if (wasWant != k)
				{
				SwWantK := k
				SwWantT := now
				SwWantNom := (h1 + h2) * 1000
				SwWantPre := false
				SwWantSx := sx
				SwWantSy := sy
				SwWantCx := cx
				SwWantCy := cy
				SwWantStrk := 0
				}
			else
				{
				SwWantNom := SwWantNom + (h1 + h2) * 1000
				SwWantPre := false
				}
			return false
			}
		PreciseSleep(h1 * 1000)
		MouseMove, % sx + 1, % sy, 0
		SwPreNudge := 1
		SwPreNudgeAt := SwNow()
		PreciseSleep(h2 * 1000)
		nomA := (h1 + h2) * 1000
		}
	else
		{
		if (!SwPreNudge)
			{
			rem := SwPreAt + h1 - SwNow()
			if (rem > SwHyb and !atomic)
				{
				CoordMode, Mouse, Client
				if (!SwWantK)
					{
					SwWantK := k
					SwWantT := now
					SwWantNom := (rem + h2) * 1000
					SwWantPre := true
					SwWantSx := sx
					SwWantSy := sy
					SwWantCx := cx
					SwWantCy := cy
					SwWantStrk := 0
					}
				return false
				}
			if (rem > 0)
				{
				PreciseSleep(rem * 1000)
				nomA := nomA + rem * 1000
				}
			MouseMove, % sx + 1, % sy, 0
			SwPreNudge := 1
			SwPreNudgeAt := SwNow()
			}
		rem := SwPreNudgeAt + h2 - SwNow()
		if (rem > SwHyb and !atomic)
			{
			CoordMode, Mouse, Client
			if (!SwWantK)
				{
				SwWantK := k
				SwWantT := now
				SwWantNom := rem * 1000
				SwWantPre := true
				SwWantSx := sx
				SwWantSy := sy
				SwWantCx := cx
				SwWantCy := cy
				SwWantStrk := 0
				}
			return false
			}
		if (rem > 0)
			{
			PreciseSleep(rem * 1000)
			nomA := nomA + rem * 1000
			}
		}
	MouseGetPos, mx, my
	CoordMode, Mouse, Client
	if (Abs(mx - sx) > 8 or Abs(my - sy) > 8)
		{
		SwWantK := 0
		SwLockN++
		SwLockFail := true
		SwStop := true
		SwStopWhy := "cursor locked"
		SwLog("stop: cursor locked (" . mx . "," . my . " vs " . sx . "," . sy . ")")
		return false
		}
	pr := SwPressN ? 120 : 90
	SwPressNom := (wasWant ? SwWantNom : nomA) + pr
	SwPressDecT := wasWant ? SwWantT : now
	SwPressPre := wasWant ? SwWantPre : pre
	SwWantK := 0
	SwPreK := 0
	SwDwell := false
	SwPressLit := SwLit
	SwPressCx := cx
	SwPressCy := cy
	SwPressSx := sx
	SwPressSy := sy
	SwPressMs := pr
	SendInput {lbutton down}
	DllCall("QueryPerformanceCounter", "Int64*", SwPressQ)
	SwPressK := k
	SwLastStep := SwNow()
	if (atomic)
		{
		PreciseSleep(pr)
		SwPressEnd()
		}
	return true
}
