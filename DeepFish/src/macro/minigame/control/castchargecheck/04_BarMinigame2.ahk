
BarMinigame2:
if (!MacroRunning)
	goto Idle
if (ForceReset == true)
	{
	MgOverWhy := "forcereset"
	goto BarMinigameOver
	}
DllCall("QueryPerformanceCounter", "Int64*", PfA)
PfDt := PfPrev ? Round((PfA - PfPrev) * 1000.0 / QpcFreq, 1) : 0
PfPrev := PfA
sleep 0
if (SwPressK)
	SwPressTick()
RodKeyTick()
DllCall("QueryPerformanceCounter", "Int64*", PfB)
gosub, CaptureFishBar
DllCall("QueryPerformanceCounter", "Int64*", PfC)
PfSleep := Round((PfB - PfA) * 1000.0 / QpcFreq, 1)
PfCap := Round((PfC - PfB) * 1000.0 / QpcFreq, 1)
if (SpecialRod = "Black Fairy" or SpecialRod = "Recordbreaker")
	{
	DllCall("QueryPerformanceCounter", "Int64*", RodNowC)
	if (SpecialRod = "Black Fairy")
		FairyStep(RodNowC / QpcFreq)
	else
		RbStep(RodNowC / QpcFreq)
	}
if (SpecialRod != "Tranquility" and SpecialRod != "Lullaby" and SpecialRod != "Stellarwave Melody" and UiEdgeTick() = "gone")
	{
	MgOverWhy := "uigone"
	goto BarMinigameOver
	}
if (UiHandsOff(false))
	{
	sleep 10
	goto BarMinigame2
	}
if (SpecialRod = "Lullaby")
	{
	if (LullScan())
		{
		send {lbutton down}
		sleep 20
		send {lbutton up}
		LullClicks := LullClicks + 1
		tooltip, Lullaby: %LullSecN% light sector(s)`, hits %LullClicks% (last #%LullHitSec%), %TooltipX%, %Tooltip9%, 9
		}
	if (LullActive)
		{
		LullSeen := true
		LullGoneN := 0
		}
	else if (LullSeen)
		{
		LullGoneN := LullGoneN + 1
		if (LullGoneN >= 25)
			{
			MgOverWhy := "lullaby-done"
			goto BarMinigameOver
			}
		}
	goto BarMinigame2
	}

if (SpecialRod = "Tranquility")
	{
	DllCall("QueryPerformanceCounter", "Int64*", TqNowC)
	if (!ManiaStep(TqNowC / QpcFreq))
		{
		if (TqExpired)
			{
			CastFailCount++
			ForceReEquip := true
			tooltip, , , , 10
			goto RestartMacro
			}
		goto BarMinigameOver
		}
	goto BarMinigame2
	}

if (SpecialRod = "Bellona's Waraxe")
	{
	BelRes := BellonaScan()
	if (BelRes = 2)
		BelNoStrong := 0
	else
		BelNoStrong++
	if (BelRes = 0)
		{
		MinigameLost++
		if (MinigameLost = 1)
			BellonaRelease()
		if (MinigameLost >= 8)
			goto BarMinigameOver
		goto BarMinigame2
		}
	MinigameLost := 0
	if (BelNoStrong >= 150)
		{
		BellonaRelease()
		goto BarMinigameOver
		}
	BellonaDrive(1)
	BellonaDrive(2)
	if (BelOK[1])
		{
		if (BelF[1] >= 0)
			MoveHudFish(FishBarLeft + BelF[1])
		MoveHudBarSpan(FishBarLeft + BelA[1], BelB[1] - BelA[1])
		}
	if (BelOK[2])
		{
		if (BelF[2] >= 0)
			MoveHudFish2(FishBarLeft + BelF[2])
		MoveHudBar2Span(FishBarLeft + BelA[2], BelB[2] - BelA[2])
		}
	if (HudNoteX >= 0)
		MoveHudNote(-1)
	if (HudNote2X >= 0)
		MoveHudNote2(-1)
	if (HudZoneShown)
		{
		HudZoneShown := false
		HudDirty := true
		}
	goto BarMinigame2
	}

FoundBar := BarPresent()
if (FoundBar and (SpecialRod = "None" or SpecialRod = "Splitbranch Twig" or SpecialRod = "Black Fairy" or SpecialRod = "Recordbreaker") and BarWCal > 0 and RunWidth < BarWCal * 0.2)
	{
	FoundBar := false
	}
LineSeen := FishLineVisible()
if (!FoundBar and !LineSeen and SpecialRod != "Remembrance" and SpecialRod != "MiguRod" and SpecialRod != "Halibut Harpoon"
	and SpecialRod != "Tryhard Rod" and SpecialRod != "Stellarwave Melody" and SpecialRod != "Recordbreaker")
	LineSeen := (FindArrowX() >= 0)
if (!FoundBar and !LineSeen)
	{
	NoiseFoundStreak := 0
	MinigameLost++
	if (MinigameLost = 1)
		{
		if (UiState != 2 and !SwPressK)
			gosub, CastChargeCheck
		if (!SwPressK)
			send {lbutton up}
		SwWantK := 0
		PrecisionDown := false
		DllCall("QueryPerformanceCounter", "Int64*", BarLostAt)
		HudLossHidden := false
		}
	DllCall("QueryPerformanceCounter", "Int64*", BarLostNow)
	if (!HudLossHidden and BarLostAt and ((BarLostNow - BarLostAt) * 1000.0 / QpcFreq) > 150)
		{
		gosub, HideHud
		HudLossHidden := true
		}
	if (BarLostAt and ((BarLostNow - BarLostAt) * 1000.0 / QpcFreq) > 750)
		{
		MgOverWhy := "barlost"
		goto BarMinigameOver
		}
	goto BarMinigame2
	}
if (MinigameLost and HudBuilt and HudLossHidden)
	gosub, ShowHud
HudLossHidden := false
MinigameLost := 0
BarLostAt := 0
NoiseFoundStreak := NoiseFoundStreak + 1
