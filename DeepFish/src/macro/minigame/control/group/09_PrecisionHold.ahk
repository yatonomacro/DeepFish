
PrecisionHold:
if (SpecialRod = "Stellarwave Melody" and (SwPressK or SwWantK))
	return
if (!PrecisionDown)
	{
	SwMinRel := (SpecialRod = "Requiem") ? ReelMinRelease : ((SpecialRod = "Stellarwave Melody" and SwPhase) ? ((SwDwell and (SwRetryClicks ? (SwPressN + SwRetry < 3 and SwClickSlot != SwOverS) : !SwPressN)) ? 500 : (SwPreK ? 320 : (SwFastClicks ? 250 : 100))) : 0)
	if (SwMinRel > 0 and PrecisionUpAt)
		{
		DllCall("QueryPerformanceCounter", "Int64*", ReelNow)
		if (((ReelNow - PrecisionUpAt) * 1000.0 / QpcFreq) < SwMinRel)
			return
		}
	if (SwPreK)
		{
		SwPreEnd("reel")
		return
		}
	if (SwParkAt and SwParkWait())
		return
	send {lbutton down}
	PrecisionDown := true
	DllCall("QueryPerformanceCounter", "Int64*", PrecisionDownAt)
	PrecisionResendAt := PrecisionDownAt
	return
	}
DllCall("QueryPerformanceCounter", "Int64*", ReelNow)
if (!GetKeyState("LButton") or ((ReelNow - PrecisionResendAt) * 1000.0 / QpcFreq) >= 400)
	{
	if (SwPreK)
		{
		SwPreEnd("reel")
		return
		}
	if (SwParkAt and SwParkWait())
		return
	send {lbutton down}
	PrecisionResendAt := ReelNow
	}
return

PrecisionRelease:
if (PrecisionDown)
	{
	SwMinHold := (SpecialRod = "Requiem") ? ReelMinHold : ((SpecialRod = "Stellarwave Melody" and SwPhase) ? 250 : 0)
	if (SwMinHold > 0 and PrecisionDownAt)
		{
		DllCall("QueryPerformanceCounter", "Int64*", ReelNow)
		if (((ReelNow - PrecisionDownAt) * 1000.0 / QpcFreq) < SwMinHold)
			return
		}
	send {lbutton up}
	PrecisionDown := false
	DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
	return
	}
if (GetKeyState("LButton") and !SwPressK)
	send {lbutton up}
return

StabilizeBurst:
if (SpecialRod = "Requiem" or (SpecialRod = "Stellarwave Melody" and SwPhase))
	return
gosub, CaptureFishBar
if (!BarPresent() and !FishLineVisible() and FindArrowX() < 0)
	return
if (UiHandsOff(true))
	return
loop, %StabilizerLoop%
	{
	send {lbutton down}
	send {lbutton up}
	}
return

;====================================================================================================;

BarMinigameOver:
if (SwPressK)
	SwPressEnd()
SwWantK := 0
RodKeyEnd()
NoFishAt := 0
BarLiveL := -1
BarLiveR := -1
BarLiveMiss := 0
BarWLive := -1
BarLiveOnlyAt := 0
NoFishAt := 0
if (!MgCastCharged and GetKeyState("LButton"))
	gosub, CastChargeCheck
send {lbutton up}
send {rbutton up}
PrecisionDown := false
MgInPlay := false
WhCatches := WhCatches + 1
KbCatches := KbCatches + 1
WhLastCatchTick := A_TickCount
WhStalled := false
if (WebhookOnCatch)
	WhEvent("catch")
settimer, BarCalculationFailsafe, off
send {lbutton up}
send {rbutton up}
if (MgCastCharged)
	{
	MgCastCharged := false
	if (RodSlotKey != "")
		ForceReEquip := true
	}

tooltip, , , , 10
tooltip, , , , 11
tooltip, , , , 12
tooltip, , , , 13
tooltip, , , , 15
gosub, HideHud
sleep %RestartDelay%
goto RestartMacro
