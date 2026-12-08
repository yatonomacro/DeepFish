
PerfectCastLoop:
if (!MacroRunning)
	{
	tooltip, , , , 8
	gosub, HideCastHud
	return
	}
DllCall("QueryPerformanceCounter", "Int64*", PCNow)
PCElapsed := (PCNow - PCStart) / QpcFreq
if (PCElapsed > PerfectFailTimeout)
	{
	tooltip, Action: Perfect cast timed out - released, %TooltipX%, %Tooltip8%, 8
	gosub, HideCastHud
	return
	}

if (PCGreenY < 0)
	{
	PCVerifyOff := (PCElapsed > 1.5)
	if (!PerfectAcquireGreen())
		{
		tooltip, Action: Looking for cast bar, %TooltipX%, %Tooltip8%, 8
		goto PerfectCastLoop
		}
	PCLostCount := 0
	gosub, ShowCastHud
	}

PCState := PerfectTrackFrame()
if (PCState = 0)
	{
	PCLostCount++
	if (PCLostCount >= 6)
		{
		PCGreenY := -1
		PCLostCount := 0
		}
	goto PerfectCastLoop
	}
PCLostCount := 0
if (PCState = 1)
	{
	tooltip, Action: Perfect cast - bar empty`, waiting, %TooltipX%, %Tooltip8%, 8
	goto PerfectCastLoop
	}

PCTotal := PCWhiteBottom - PCGreenY
if (PCTotal <= 0)
	goto PerfectCastLoop

PCFill := (1 - ((PCWhiteTop - PCGreenY) / PCTotal)) * 100

if (PCFill >= 90)
	PCSawTop := true
if (PCSawTop and PCFill <= 10)
	{
	PCCycles++
	PCSawTop := false
	}

PCOffset := 0.0
if (PCLastFill >= 0)
	{
	PCdt := (PCCapT - PCLastT) / QpcFreq
	if (PCdt > 0.0005)
		{
		PCFrameDt := PCdt
		PCChange := PCFill - PCLastFill
		if (PCChange > 0.5)
			PCDir := 1
		else if (PCChange < -0.5)
			PCDir := -1
		if (PCChange < -50)
			{
			PCSpeedSum := 0.0
			PCSpeedCount := 0
			PCReachedBottom := false
			PCValidFrames := 0
			PCLastFill := -1
			}
		else
			{
			if (PCChange > 0)
				{
				PCSpeedSum += PCChange / PCdt
				PCSpeedCount++
				if (PCSpeedCount > 20)
					{
					PCSpeedSum := PCSpeedSum * 20 / PCSpeedCount
					PCSpeedCount := 20
					}
				}
			if (PCSpeedCount > 0)
				{
				PCAvgSpeed := PCSpeedSum / PCSpeedCount
				PCOffset := 1.5 * Ln(1 + PCAvgSpeed / 25.0)
				if (PerfectReleaseTiming < 0)
					{
					PCBaseMult := 1.0 - (PerfectReleaseTiming / 5.0)
					PCScale := (PCAvgSpeed / 100.0) ** 2
					if (PCScale > 6.0)
						PCScale := 6.0
					PCOffset := PCOffset * (PCBaseMult + (PCBaseMult - 1.0) * PCScale)
					}
				if (PCOffset > 50.0)
					PCOffset := 50.0
				}
			}
		}
	}

PCPredicted := PCFill + PCOffset

if (!PCReachedBottom)
	{
	PCValidFrames++
	if (PCPredicted <= (5.0 + PCOffset) or PCValidFrames >= 3)
		{
		PCReachedBottom := true
		PCLastFill := -1
		PCSpeedSum := 0.0
		PCSpeedCount := 0
		}
	}

if (PerfectReleaseTiming <= 0)
	PCThreshold := 95.5
else
	{
	PCThreshold := 95.5 + (PerfectReleaseTiming / 50.0) * 4.5
	if (PCThreshold > 100)
		PCThreshold := 100
	}

if (PCReachedBottom and PCCycles >= PCWaitN and PCDir > 0 and PCPredicted >= PCThreshold)
	{
	send {lbutton up}
	PCReleased := true
	gosub, HideCastHud
	return
	}

if (PCReachedBottom and PCCycles >= PCWaitN and PCDir > 0 and PCSpeedCount >= 3 and PCAvgSpeed > 1 and PCFrameDt > 0)
	{
	PCLead := ((PCThreshold - PCPredicted) / PCAvgSpeed) + 0.010
	DllCall("QueryPerformanceCounter", "Int64*", PCNowR)
	PCLatency := (PCNowR - PCCapT) / QpcFreq
	if (PCLead < PCFrameDt + PCLatency)
		{
		PCWaitMs := (PCLead - PCLatency) * 1000
		if (PCWaitMs > 250)
			PCWaitMs := 250
		if (PCWaitMs > 0)
			PreciseSleep(PCWaitMs)
		send {lbutton up}
		PCReleased := true
		gosub, HideCastHud
		return
		}
	}

CastHudMark(PCGreenY, Round(PCWhiteTop - (PCOffset / 100.0) * PCTotal), PCWhiteBottom, PCGreenL, PCGreenR)
if ((PCCapT - PCTipT) / QpcFreq >= 0.12)
	{
	PCTipT := PCCapT
	PCFillDbg := Round(PCPredicted)
	PCGateDbg := PCReachedBottom ? "armed" : "arming"
	if (PCCycles < PCWaitN)
		PCGateDbg := "watching swing " . (PCCycles + 1) . "/" . PCWaitN
	tooltip, Action: Perfect %PCFillDbg%`% / %PCThreshold%`% (%PCGateDbg%), %TooltipX%, %Tooltip8%, 8
	}

PCLastFill := PCFill
PCLastT := PCCapT
goto PerfectCastLoop
