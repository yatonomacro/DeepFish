
SwPressTick() {
	global SwPressK, SwPressQ, SwPressMs, QpcFreq, SwHyb
	if (!SwPressK)
		return
	if (GetKeyState("LButton"))
		{
		DllCall("QueryPerformanceCounter", "Int64*", q)
		rem := SwPressMs - (q - SwPressQ) * 1000.0 / QpcFreq
		if (rem > 20)
			return
		if (rem > 0)
			PreciseSleep(rem)
		SendInput {lbutton up}
		}
	SwPressDone()
}

SwPressEnd() {
	global SwPressK
	if (!SwPressK)
		return
	if (GetKeyState("LButton"))
		SendInput {lbutton up}
	SwPressDone()
}

SwPressDone() {
	global SwPressK, SwPressDecT, SwPressNom, SwPressCx, SwPressCy, SwPressPre, SwPressSx, SwPressSy, SwPressN, SwRetry, SwClicks, SwClickAt, SwClickLit, SwClickTook, SwClickStall, SwPress0At, SwLastClick, SwLastStep
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwPreNudgeAt, SwDwell, SwDwellPN, PrecisionUpAt, MacroRunning, ControlMode, SwPressLit, SwClickSlot
	k := SwPressK
	SwPressK := 0
	SwClickLit := SwPressLit
	SwClickSlot := k
	SwPreX := SwPressSx
	SwPreY := SwPressSy
	SwPreNudge := 1
	SwPreNudgeAt := SwNow()
	SwPreAt := SwPreNudgeAt
	SwPreK := k
	SwDwell := true
	SwDwellPN := 0
	DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
	SwClickAt := SwNow()
	if (!SwPressN)
		SwPress0At := SwClickAt
	SwClickTook := SwClickAt - SwPressDecT
	SwClickStall := SwClickTook - SwPressNom / 1000.0
	if (SwClickStall < 0)
		SwClickStall := 0
	if (!SwRetry and !SwPressN)
		SwClicks++
	SwLastClick := SwClickAt
	SwLastStep := SwClickAt
	SwLog("click slot " . k . " at " . SwPressCx . "," . SwPressCy . " lit " . SwClickLit . " took " . Round(SwClickTook * 1000) . (SwPressPre ? " pre" : "") . (SwPressN ? " repress" : ""))
	if (!MacroRunning or ControlMode = "Manual")
		SwPreEnd("park")
}

SwDwellEnd() {
	global SwDwell, SwPreK, SwClickSlot
	SwDwell := false
	if (!SwPreK or SwPreK != SwClickSlot)
		return
	if (!SwPreNext())
		SwPreEnd("done")
}

SwPreNext() {
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwFastClicks, MacroRunning, ControlMode, SwStop, SwK0, SwClickLit, SwOrder, SwSlotSt, SwClickSlot
	global SwFishX, SwSB, SwFrTop, FishBarTop, RobloxHwnd
	nk := 0
	if (MacroRunning and SwFastClicks and ControlMode != "Manual" and !SwStop and SwK0 >= 0 and SwClickLit < 11 and RobloxHwnd and WinActive("ahk_id " . RobloxHwnd))
		{
		i := SwClickLit - SwK0 + 2
		if (i >= 1 and i <= SwOrder.Length())
			{
			nk := SwOrder[i]
			if (nk = SwClickSlot or SwSlotSt[nk] != 2)
				nk := 0
			}
		}
	if (!nk)
		return false
	cx := Round(SwSlotX(nk))
	if (Abs(SwFishX - cx) < 20 * SwSB)
		cx := cx + ((SwFishX >= cx) ? -Round(22 * SwSB) : Round(22 * SwSB))
	cy := Round(FishBarTop) + SwFrTop + Round(44 * SwSB)
	VarSetCapacity(pt, 8, 0)
	NumPut(cx, pt, 0, "Int")
	NumPut(cy, pt, 4, "Int")
	DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &pt)
	SwPreX := NumGet(pt, 0, "Int")
	SwPreY := NumGet(pt, 4, "Int")
	CoordMode, Mouse, Screen
	MouseMove, %SwPreX%, %SwPreY%, 0
	CoordMode, Mouse, Client
	SwPreK := nk
	SwPreNudge := 0
	SwPreAt := SwNow()
	SwLog("prehover slot " . nk)
	return true
}

SwReactLearn() {
	global SwFrameT, SwClickAt, SwPress0At, SwPressN, SwReactEst
	lat := SwFrameT - SwClickAt
	if (SwPressN and lat < 0.10)
		lat := SwFrameT - SwPress0At
	SwReactEst := Max(lat, 0.8 * SwReactEst)
}

SwPreEnd(why) {
	global SwPreK, RobloxHwnd, SwParkX, SwParkY, SwDwell, SwPressK
	if (SwPressK)
		SwPressEnd()
	if (!SwPreK)
		return
	SwPreK := 0
	SwDwell := false
	if (RobloxHwnd)
		{
		SwParkSet()
		CoordMode, Mouse, Screen
		MouseMove, %SwParkX%, %SwParkY%, 0
		CoordMode, Mouse, Client
		}
	SwLog("prehover ended (" . why . ")")
}

SwParkSet() {
	global RobloxHwnd, LookDownX, LookDownY, SwParkAt, SwParkX, SwParkY, SwParkNudge
	VarSetCapacity(pt, 8, 0)
	NumPut(Round(LookDownX), pt, 0, "Int")
	NumPut(Round(LookDownY), pt, 4, "Int")
	DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &pt)
	SwParkX := NumGet(pt, 0, "Int")
	SwParkY := NumGet(pt, 4, "Int")
	SwParkAt := SwNow()
	SwParkNudge := 0
}

SwParkWait() {
	global SwParkAt, SwParkX, SwParkY, SwParkNudge
	el := SwNow() - SwParkAt
	if (el >= 0.07)
		{
		SwParkAt := 0
		return false
		}
	if (!SwParkNudge and el >= 0.04)
		{
		CoordMode, Mouse, Screen
		MouseMove, % SwParkX + 1, % SwParkY, 0
		CoordMode, Mouse, Client
		SwParkNudge := 1
		}
	return true
}

SwTplOk(k, z) {
	global SwTie, SwLastOnset, SwSlotFirst
	SwTplMask(k, m, kn)
	if (!IsObject(m))
		return 3
	s0 := SwTplScore(m, kn, z)
	s1 := SwTplScore(m, kn, Mod(z + 11, 12))
	s2 := SwTplScore(m, kn, Mod(z + 1, 12))
	SwLog("shape slot " . k . " " . SwZodiac(z) . " " . Round(s0, 3) . " prev " . Round(s1, 3) . " next " . Round(s2, 3))
	if (z < 11 and s2 >= 0.5 and s2 >= s0 + 0.15)
		return 0
	if (s0 < 0.05)
		return 3
	return 1
}
