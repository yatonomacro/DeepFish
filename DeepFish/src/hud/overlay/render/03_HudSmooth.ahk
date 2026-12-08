
;====================================================================================================;

HudSmooth:
if (!HudBuilt or !HudGpOk)
	return
DllCall("QueryPerformanceCounter", "Int64*", HudNowT)
HudDt := HudPrevT ? ((HudNowT - HudPrevT) / QpcFreq) : 0.008
HudPrevT := HudNowT
if (HudDt > 0.1)
	HudDt := 0.1
HudEase := 1 - Exp(-HudDt / 0.030)
if (HudFishTgt >= 0)
	{
	if (HudFishCur < 0)
		HudFishCur := HudFishTgt
	else
		HudFishCur := HudFishCur + ((HudFishTgt - HudFishCur) * HudEase)
	}
if (HudBarTgt >= 0)
	{
	if (HudBarCur < 0)
		HudBarCur := HudBarTgt
	else
		HudBarCur := HudBarCur + ((HudBarTgt - HudBarCur) * HudEase)
	}
if (HudFish2Tgt >= 0)
	{
	if (HudFish2Cur < 0)
		HudFish2Cur := HudFish2Tgt
	else
		HudFish2Cur := HudFish2Cur + ((HudFish2Tgt - HudFish2Cur) * HudEase)
	}
if (HudBar2Tgt >= 0)
	{
	if (HudBar2Cur < 0)
		HudBar2Cur := HudBar2Tgt
	else
		HudBar2Cur := HudBar2Cur + ((HudBar2Tgt - HudBar2Cur) * HudEase)
	}
HudKey := Round(HudFishCur) . "|" . Round(HudBarCur) . "|" . Round(HudNoteX) . "|" . Round(HudNote2X)
	. "|" . Round(RunWidth) . "|" . (HudZoneShown ? Round(MaxLeftBar) . "," . Round(MaxRightBar) : "-")
	. "|" . Round(HudFish2Cur) . "|" . Round(HudBar2Cur) . "|" . Round(HudBar2W)
if (!HudDirty and HudKey = HudLastKey)
	return
HudLastKey := HudKey
HudDirty := false
DllCall("QueryPerformanceCounter", "Int64*", HudR0)
HudRender()
DllCall("QueryPerformanceCounter", "Int64*", HudR1)
HudRenderMs := (HudR1 - HudR0) * 1000.0 / QpcFreq
HudRenderAvg := (HudRenderAvg > 0) ? ((HudRenderAvg * 0.9) + (HudRenderMs * 0.1)) : HudRenderMs
HudTickN := HudTickN + 1
if (Mod(HudTickN, 30) = 0)
	{
	HudWant := (HudRenderAvg > 4.0) ? 50 : ((HudRenderAvg > 2.0) ? 33 : 16)
	if (HudWant != HudTickMs)
		{
		HudTickMs := HudWant
		settimer, HudSmooth, %HudTickMs%
		}
	}
return

MoveHudFish(wx) {
	global HudBuilt, HudFishTgt, HudFishCur
	if (!HudBuilt or wx < 0)
		return
	HudFishTgt := wx
	if (HudFishCur < 0 or Abs(wx - HudFishCur) > 150)
		HudFishCur := wx
}

MoveHudFish2(wx) {
	global HudBuilt, HudFish2Tgt, HudFish2Cur
	if (!HudBuilt or wx < 0)
		return
	HudFish2Tgt := wx
	if (HudFish2Cur < 0 or Abs(wx - HudFish2Cur) > 150)
		HudFish2Cur := wx
}

MoveHudBar2Span(l, w) {
	global HudBuilt, HudBar2Tgt, HudBar2Cur, HudBar2W
	if (!HudBuilt or l < 0 or w <= 0)
		return
	HudBar2W := w
	HudBar2Tgt := l + (w / 2)
	if (HudBar2Cur < 0)
		HudBar2Cur := HudBar2Tgt
}

MoveHudNote(wx) {
	global HudBuilt, HudNoteX, HudDirty
	if (!HudBuilt)
		return
	nv := (wx < 0) ? -1 : wx
	if (nv >= 0 and HudNoteX >= 0 and Abs(nv - HudNoteX) < 2)
		return
	HudNoteX := nv
	HudDirty := true
}

MoveHudNote2(wx) {
	global HudBuilt, HudNote2X, HudDirty
	if (!HudBuilt)
		return
	nv := (wx < 0) ? -1 : wx
	if (nv >= 0 and HudNote2X >= 0 and Abs(nv - HudNote2X) < 2)
		return
	HudNote2X := nv
	HudDirty := true
}

MoveHudBarSpan(l, w) {
	global WhiteBarSize, FishX, HudWMed
	if (l < 0 or w <= 0)
		return
	HudWPush(w)
	if (HudWMed > 0 and Abs(w - HudWMed) > (HudWMed * 0.6))
		return
	MoveHudBarC(l + (w / 2))
}

MoveHudBarC(wx) {
	global HudBuilt, HudBarTgt, HudBarCur, FishBarLeft, FishBarRight, RunWidth, WhiteBarSize, TrackLeft, TrackRight
	if (!HudBuilt or wx < 0)
		return
	bw := HudBarW()
	lo := TrackLeft + (bw / 2)
	hi := TrackRight - (bw / 2)
	if (hi < lo)
		hi := lo
	if (wx < lo)
		wx := lo
	else if (wx > hi)
		wx := hi
	if (HudBarCur >= 0)
		{
		maxStep := (TrackRight - TrackLeft) * 0.15
		if (maxStep > 8)
			{
			if (wx > HudBarCur + maxStep)
				wx := HudBarCur + maxStep
			else if (wx < HudBarCur - maxStep)
				wx := HudBarCur - maxStep
			}
		}
	HudBarTgt := wx
	if (HudBarCur < 0)
		HudBarCur := wx
}

UpdateHud:
if (!HudBuilt)
	return
HudDirty := true
return

RobloxClientRect(hwnd, ByRef rcx, ByRef rcy, ByRef rcw := "", ByRef rch := "") {
	VarSetCapacity(rcr, 16, 0)
	VarSetCapacity(rcp, 8, 0)
	if (!hwnd or !DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &rcr) or !DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", &rcp))
		{
		WinGetPos, rcx, rcy, rcw, rch, ahk_id %hwnd%
		return false
		}
	rcx := NumGet(rcp, 0, "Int")
	rcy := NumGet(rcp, 4, "Int")
	rcw := NumGet(rcr, 8, "Int")
	rch := NumGet(rcr, 12, "Int")
	return true
}
