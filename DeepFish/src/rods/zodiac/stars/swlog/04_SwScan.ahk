
SwScan() {
	global SwScanned, SwReady, pCaptureBits, CaptureW, CaptureH, pNoteBits, NoteFresh, SwFrameT
	global SwFound, SwBarL, SwBarW, SwFishX, SwPhase, SwPhaseT, SwInvalidT, SwUndarkT, SwStarsValid, SwLit, SwLitPrev, SwLastStep, SwK0, SwClicks, SwStop, SwStopWhy, SwGradOk, SwWRing, SwStarStableT, SwLastClick
	global SwW, SwWMeas, SwMeasN, SwPostT, SwBarHold, SwCleanL, SwCleanW
	if (SwScanned)
		return true
	SwScanned := true
	if (!SwReady)
		SwSetup()
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 40)
		return false
	now := SwNow()
	SwFrameT := now
	SwStarsRead(now)
	SwBarScan(now)
	SwFishScan(now)
	dark := SwDarkTest()
	if (SwPhase = 0)
		{
		if (SwStarsValid and dark and SwFound)
			{
			SwPhase := 1
			SwPhaseT := now
			SwInvalidT := 0
			SwUndarkT := 0
			SwPhaseReset()
			SwWMeas := false
			SwMeasN := 0
			SwLitPrev := SwLit
			SwLog("phase start lit=" . SwLit)
			}
		}
	else
		{
		if (SwStarsValid)
			SwInvalidT := 0
		else if (!SwInvalidT)
			SwInvalidT := now
		if (dark)
			SwUndarkT := 0
		else if (!SwUndarkT and now - SwLastClick >= 1.0 and now - SwPhaseT >= 1.0)
			SwUndarkT := now
		if ((SwInvalidT and now - SwInvalidT > 0.2) or (SwUndarkT and now - SwUndarkT > 1.0))
			{
			SwPhase := 0
			SwWRing := []
			SwPostT := now
			if (SwWMeas)
				SwWRing := [SwW]
			SwWMeas := false
			SwMeasN := 0
			SwLog("phase end" . (SwInvalidT ? " stars" : "") . (SwUndarkT ? " undark" : ""))
			SwPreEnd("phase end")
			}
		if (SwPhase and SwStarsValid and SwLit < SwLitPrev)
			{
			if (SwLit = 0)
				{
				SwLog("lit reset " . SwLitPrev . "->0")
				SwPhaseReset()
				SwWMeas := false
				SwMeasN := 0
				SwPhaseT := now
				}
			else
				SwLog("lit dropped " . SwLitPrev . "->" . SwLit . " ignored")
			}
		if (SwStarsValid)
			SwLitPrev := SwLit
		}
	if (SwPhase and SwFound)
		{
		if (!SwGradOk and !SwZoneLen(SwCleanL, SwCleanL + Round(SwCleanW) - 1))
			SwGradLearn()
		SwSlotsScan(now)
		}
	else if (SwPhase and SwBarHold and SwGradOk)
		SwSlotsScan(now, true)
	if (SwPhase and SwLastStep and now - SwLastStep > 1.0 and !SwStop and SwOrderCount() > 0)
		{
		SwStop := true
		SwStopWhy := "gap " . Round((now - SwLastStep) * 1000)
		SwLog("stop: " . SwStopWhy)
		}
	SwLastStep := now
	SwTip(now)
	return true
}

SwOrderCount() {
	global SwOrder
	return SwOrder.Length()
}
