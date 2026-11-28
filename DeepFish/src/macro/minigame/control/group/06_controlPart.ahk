NoteAt := NoteTarget()
TargetIsNote := false
DllCall("QueryPerformanceCounter", "Int64*", PfF)
PfFish := Round((PfE - PfD) * 1000.0 / QpcFreq, 1)
PfNote := Round((PfF - PfE) * 1000.0 / QpcFreq, 1)
MoveHudNote(DarkFlashing ? FishX : ((SpecialRod = "Pinions Aria" and NoteAt < 0 and NoteBias >= 100) ? NoteHoldX : NoteAt))
if (SpecialRod = "Remembrance")
	MoveHudNote(RemBlackX)
MoveHudNote2((SpecialRod = "Pinions Aria" and !DarkFlashing) ? NoteNextX : -1)
if (FishX >= 0)
	MoveHudFish(FishX)
if (SpecialRod = "Pinions Aria")
	{
	FishX := PinionPlan(FishX, NoteAt, TargetIsNote)
	DllCall("QueryPerformanceCounter", "Int64*", PnTipNow)
	if (!PnTipAt or ((PnTipNow - PnTipAt) / QpcFreq) >= 0.2)
		{
		PnTipAt := PnTipNow
		PnTipTxt := "Pinions: progress "
		if (PnProg >= 0)
			PnTipTxt .= Round(PnProg * 100) . "%"
		else
			PnTipTxt .= "?"
		PnTipTxt .= "  |  " . PnWhy
		tooltip, %PnTipTxt%, %TooltipX%, %Tooltip13%, 13
		}
	}
else if (NoteAt >= 0)
	{
	NoteW2 := NoteBias
	if (SpecialRod = "Noiseform" or SpecialRod = "Halibut Harpoon")
		NoteW2 := 100
	if (NoteW2 < 0)
		NoteW2 := 0
	if (NoteW2 > 100)
		NoteW2 := 100
	if (SpecialRod = "Halibut Harpoon" and FishX >= 0 and RunWidth > 0)
		NoteAt := Min(Max(NoteAt, FishX - RunWidth * 0.42), FishX + RunWidth * 0.42)
	if (FishX >= 0)
		FishX := ((NoteAt * NoteW2) + (FishX * (100 - NoteW2))) / 100
	else if (SpecialRod != "Noiseform" and SpecialRod != "Halibut Harpoon")
		FishX := NoteAt
	if (SpecialRod = "Pinions Aria")
		{
		NoteHoldX := NoteAt
		DllCall("QueryPerformanceCounter", "Int64*", NoteHoldAt)
		}
	TargetIsNote := (NoteW2 >= 60)
	}
else if (SpecialRod = "Pinions Aria" and NoteBias >= 100 and NoteHoldX >= 0)
	{
	DllCall("QueryPerformanceCounter", "Int64*", NoteHoldNow)
	if (NoteHoldAt and ((NoteHoldNow - NoteHoldAt) * 1000.0 / QpcFreq) < 220)
		{
		FishX := NoteHoldX
		TargetIsNote := true
		}
	else
		NoteHoldX := -1
	}
if (DarkFlashing)
	{
	DarkAcc := DarkAcc + DutyAvg
	if (DarkAcc >= 1)
		{
		DarkAcc := DarkAcc - 1
		gosub, PrecisionHold
		}
	else
		gosub, PrecisionRelease
	goto BarMinigame2
	}
if (FishX >= 0 and RunWidth > 0)
	{
	DutyErr := Abs(FishX - (RunLeft + RunWidth / 2))
	DutyNear := TargetIsNote ? NoteHoldZone(RunWidth) : 30
	if (DutyNear < 30)
		DutyNear := 30
	if (DutyErr < DutyNear)
		DutyAvg := DutyAvg * 0.9 + (PrecisionDown ? 0.1 : 0)
	}
if (FishX < 0 and SpecialRod = "Noiseform")
	{
	NoiseLostN := NoiseLostN + 1
	if (NoiseLostN = 1)
		NoiseLostAt := A_TickCount

	gosub, PrecisionRelease
	if (NoiseLostN >= 60 and (A_TickCount - NoiseLostAt) >= 2000)
		{
		MgOverWhy := "nofish60"
		goto BarMinigameOver
		}
	goto BarMinigame2
	}
if (SpecialRod = "Noiseform")
	NoiseLostN := 0
if (FishX >= 0)
	{
	if (ControlMode = "Precision" or ControlMode = "Lines" or SpecialRod = "Requiem")
		goto BarPrecisionControl
	if (FishX < MaxLeftBar)
		{
		if (MaxLeftToggle == false)
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			DirectionalToggle := "Right"
			MaxLeftToggle := true
			send {lbutton up}
			sleep 1
			send {lbutton up}
			sleep %SideDelay%
			AnkleBreakDelay := 0
			SideDelay := 0
			}
		goto BarMinigame2
		}
	else if (FishX > MaxRightBar)
		{
		if (MaxRightToggle == false)
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			DirectionalToggle := "Left"
			MaxRightToggle := true
			send {lbutton down}
			sleep 1
			send {lbutton down}
			sleep %SideDelay%
			AnkleBreakDelay := 0
			SideDelay := 0
			}
		goto BarMinigame2
		}
	MaxLeftToggle := false
	MaxRightToggle := false
	if (FoundBar)
		{
		AtLeastFindWhiteBar := true
		BarX := RunLeft+(RunWidth/2)
		if (BarX > FishX)
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			Difference := (BarX-FishX)*ResolutionScaling*StableLeftMultiplier
			CounterDifference := Difference/StableLeftDivision
			send {lbutton up}
			if (DirectionalToggle == "Right")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*LeftAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/LeftAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Left", false)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX < MaxLeftBar)
				goto BarMinigame2
			send {lbutton down}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Left"
			}
		else
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			Difference := (FishX-BarX)*ResolutionScaling*StableRightMultiplier
			CounterDifference := Difference/StableRightDivision
			send {lbutton down}
			if (DirectionalToggle == "Left")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*RightAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/RightAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Right", false)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX > MaxRightBar)
				goto BarMinigame2
			send {lbutton up}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Right"
			}
		}
	else
		{
		tooltip, Bar NOT FOUND, %TooltipX%, %Tooltip9%, 9
		if (AtLeastFindWhiteBar == false)
			{
			if (FishLineVisible() or FindArrowX() >= 0)
				{
				send {lbutton down}
				send {lbutton up}
				}
			goto BarMinigame2
			}

		ArrowX := FindArrowX()
		if (ArrowX < 0)
			ArrowX := FindColorX(0x878584, ArrowColorTolerance)
		if (ArrowX < 0)
			goto BarMinigame2
		if (ArrowX > FishX)
			{
			MoveHudBarC(ArrowX)
			Difference := HalfBarSize*UnstableLeftMultiplier
			CounterDifference := Difference/UnstableLeftDivision
			send {lbutton up}
			if (DirectionalToggle == "Right")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*LeftAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/LeftAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Left", true)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX < MaxLeftBar)
				goto BarMinigame2
			send {lbutton down}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Left"
			}
		else
			{
			MoveHudBarC(ArrowX)
			Difference := HalfBarSize*UnstableRightMultiplier
			CounterDifference := Difference/UnstableRightDivision
			send {lbutton down}
			if (DirectionalToggle == "Left")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*RightAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/RightAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Right", true)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX > MaxRightBar)
				goto BarMinigame2
			send {lbutton up}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Right"
			}
		}
	goto BarMinigame2
	}
