
;====================================================================================================;

CastChargeCheck:
if (MgCastCharged or WindowHeight < 100)
	return
PCSearchTop := Round(WindowHeight * 0.13)
PCSearchBottom := Round(WindowHeight * 0.90)
PCVerifyOff := false
Loop, 2
	{
	if (A_Index = 2)
		sleep 40
	PCLastGoodY := -1
	PCGreenY := -1
	if (!PerfectAcquireGreen() or PerfectTrackFrame() != 2)
		return
	}
MgCastCharged := true
return

TwigMaybePick:
if (!MacroRunning)
	return
DllCall("QueryPerformanceCounter", "Int64*", TwigNow)
if (TwigLastCheck and ((TwigNow - TwigLastCheck) / QpcFreq) < 0.30)
	return
TwigLastCheck := TwigNow
if (!TwigPrompt(TwigLX, TwigRX, TwigLabY))
	return
tooltip, Action: Splitbranch Twig - choosing a fish, %TooltipX%, %Tooltip8%, 8
MouseGetPos, TwigSaveX, TwigSaveY
TwigIconY := Round(WindowHeight * 0.493)
for TwigI, TwigT in [[TwigLX, TwigIconY], [TwigRX, TwigIconY], [TwigLX, TwigLabY], [TwigRX, TwigLabY]]
	{
	if (!MacroRunning)
		break
	TwigCX := TwigT[1]
	TwigCY := TwigT[2]
	MouseMove, %TwigCX%, %TwigCY%, 0
	sleep 40
	send {lbutton down}
	sleep 40
	send {lbutton up}
	sleep 260
	if (!TwigPrompt(TwigLX, TwigRX, TwigLabY))
		break
	}
MouseMove, %TwigSaveX%, %TwigSaveY%, 0
DllCall("QueryPerformanceCounter", "Int64*", TwigLastCheck)
return

BarCalculationFailsafe:
BarCalcFailsafeCounter++
BarCalcLimit := BarCalculationFailsafe
tooltip, Failsafe: %BarCalcFailsafeCounter%/%BarCalcLimit%, %TooltipX%, %Tooltip10%, 10
if (BarCalcFailsafeCounter >= BarCalcLimit)
	{
	settimer, BarCalculationFailsafe, off
	CastFailCount++
	ForceReEquip := true
	ForceReset := true
	}
return

BarMinigame:
MgInPlay := true
DbX0 := -1
DbSeenQ := 0
DbMoveQ := 0
DbInv := false
if (SpecialRod = "Stellarwave Melody" and ShakeMode == "Disabled")
	SwFightReset()
UiEdgeReset()
BarColRing := []
BarColT := 0
RemBarRing := []
HudWRing := []
HudWMed := 0

CastFailCount := 0
if (SpecialRod = "Tranquility")
	{
	tooltip, Current Task: Playing Notes, %TooltipX%, %Tooltip7%, 7
	tooltip, , , , 8
	tooltip, , , , 10
	ForceReset := false
	MinigameLost := 0
	DllCall("QueryPerformanceCounter", "Int64*", TqNowC)
	TqResetFight(TqNowC / QpcFreq)
	goto BarMinigame2
	}

tooltip, Current Task: Calculating Bar Size, %TooltipX%, %Tooltip7%, 7
tooltip, Bar Size: Not Found, %TooltipX%, %Tooltip8%, 8
tooltip, Failsafe: 0/%BarCalculationFailsafe%, %TooltipX%, %Tooltip10%, 10

ForceReset := false
BarCalcFailsafeCounter := 0
MgFightMode := false
MgOverWhy := ""
settimer, BarCalculationFailsafe, 1000

if (SpecialRod = "Noiseform")
	{
	NoiseWCal := 0
	NoiseWCnt := {}
	NoiseWVote := 0
	NoisePrevC := -1
	NoisePrevT := 0
	NoiseVelC := 0
	NoiseCoastN := 0
	NoiseStillX := -1
	NoiseStillC := 0
	NoiseLostN := 0
	NoiseEHist := []
	NoiseBandT := -99
	NoiseBandB := -99
	NoiseRlW := 0
	NoiseRlN := 0
	NoiseFishPrev := -1
	NoiseFishT := 0
	NoiseFoundStreak := 0
	NoiseJumpHold := 0
	NoiseStuckN := 0
	NoiseStuckRel := 0
	NoiseStaleN := 0
	NoiseStaleBlk := 0
	NoiseOnZoneN := 0
	NoiseLastBarX := -1
	NoiseAltW := 0
	NoiseAltN := 0
	NoiseZSeenT := 0
	NoiseRate := 1
	NoiseRateT := 0
	NoiseN6 := 6
	NoiseN8 := 8
	NoiseN15 := 15
	NoiseN45 := 45
	HudZoneShown := false
	HudDirty := true
	}

BarMinigameRedo:
if (!MacroRunning)
	goto Idle
if (SpecialRod = "Splitbranch Twig")
	gosub, TwigMaybePick
if (ForceReset == true)
	{
	tooltip, , , , 10
	goto RestartMacro
	}
gosub, CaptureFishBar
if (BarPresent() and (SpecialRod = "Stellarwave Melody" or UiStartGate()))
	{
	if (SpecialRod = "Dreambreaker" and !DbSeenQ)
		DllCall("QueryPerformanceCounter", "Int64*", DbSeenQ)
	BarWidthSamples := []
	BarWidthSamples.Push(RunWidth)
	NoiseEntryFish := NoiseFishFresh ? 1 : 0
	Loop, 8
		{
		if (!MacroRunning)
			goto Idle
		sleep 12
		gosub, CaptureFishBar
		if (BarPresent())
			BarWidthSamples.Push(RunWidth)
		if (NoiseFishFresh)
			NoiseEntryFish := NoiseEntryFish + 1
		}
	if (BarWidthSamples.MaxIndex() >= 3 and (SpecialRod != "Noiseform" or NoiseEntryFish >= 2))
		{
		WhiteBarSize := MedianOf(BarWidthSamples)
		BarWCal := WhiteBarSize
		BarWTrust := WhiteBarSize
		goto BarMinigameSingle
		}
	}
sleep 1
goto BarMinigameRedo
