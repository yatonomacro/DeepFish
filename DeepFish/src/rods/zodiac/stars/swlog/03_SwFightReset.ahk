
SwFightReset() {
	global SwPreK, SwParkAt, SwFrStillRef, SwFrStillT, SwFrameT, SwReactEst, SwFoundT, SwBarHold, SwGlowX, SwGlowT, SwZL, SwZH, SwFishHeld
	global SwPressK, SwPressQ, SwPressMs, SwPressDecT, SwPressNom, SwPressCx, SwPressCy, SwPressPre, SwPressSx, SwPressSy, SwWantK, SwWantT, SwWantNom, SwWantPre, SwWantSx, SwWantSy, SwWantCx, SwWantCy
	global SwLitFastT, SwLitFastV, SwHov1, SwHov2, SwMoveOn, SwHyb, SwWantStrk, SwPressLit, SwLitRawN
	global SwReady, SwS, SwSB, SwSX, SwPitch, SwSlotC0, SwFrTop, SwFrMiss, SwLastC, SwLastL, SwW, SwWSign, SwWRing, SwFound, SwBarL, SwBarW, SwFishX, SwFrRef, SwFrRefT, SwFrMoveT
	global SwFishAt, SwFishLast, SwPhase, SwPhaseT, SwInvalidT, SwUndarkT, SwStarsValid, SwLit, SwLitPrev, SwLitRaw, SwLitRawT, SwStarFound, SwStarY, SwStarX0, SwStarPitch, SwStarRetryT, SwStarOkT
	global SwGradOk, SwGrad, SwDarkR, SwDarkG, SwDarkB, SwFrLearned, SwLastStep, SwPiano, SwPianoDis, SwTipT, SwScanned, SwStarStableT, SwStarPitch, SwStarX0, SwLockFail, SwLockN
	global WindowWidth, WindowHeight, FishBarTop, FishBarLeft, RobloxHwnd, MacroRunning, LookDownX, LookDownY, SwWMeas, SwMeasN, SwMeasT, SwPostT
	global SwSM, SwSB, SwFrH, SwFrHC, SwFrT, SwFrTC, SwFrHT, SwFrBad, SwFrOk, SwStarFullT, SwCacheW, SwCacheH, SwCacheSB, SwCacheFrH, SwCacheFrT
	if (!SwReady)
		SwSetup()
	SwApplyColours()
	SwWMeas := false
	SwMeasN := 0
	SwMeasT := 0
	SwPostT := 0
	SwS := WindowHeight / 1440.0
	SwSX := WindowWidth / 2560.0
	SwSM := (SwS < SwSX) ? SwS : SwSX
	SwSB := SwSM
	SwFrH := -1
	SwFrHC := -1
	SwFrT := -1
	SwFrTC := -1
	SwFrHT := 0
	SwFrBad := 0
	SwFrOk := false
	SwStarFullT := 0
	if (SwCacheH = WindowHeight and SwCacheW = WindowWidth)
		{
		SwSB := SwCacheSB
		SwFrH := SwCacheFrH
		SwFrT := SwCacheFrT
		SwFrOk := true
		}
	SwPitch := 115.5 * SwSX
	SwSlotC0 := WindowWidth / 2 - 5.5 * SwPitch
	SwFrTop := Round(1208 * SwS) - Round(FishBarTop)
	SwFrMiss := 0
	SwFrRef := -1
	SwFrRefT := 0
	SwFrMoveT := 0
	SwFrStillRef := -1
	SwFrStillT := 0
	SwLastC := -1
	SwLastL := -1
	SwW := Round(WindowHeight * 0.625)
	SwWRing := []
	SwFound := false
	SwBarL := -1
	SwBarW := 0
	SwFishX := -1
	SwFishAt := 0
	SwFishLast := -1
	SwPhase := 0
	SwPhaseT := 0
	SwInvalidT := 0
	SwUndarkT := 0
	SwStarsValid := false
	SwLit := 0
	SwLitPrev := 0
	SwLitRaw := -1
	SwLitRawT := 0
	SwStarFound := false
	SwStarRetryT := 0
	SwStarOkT := 0
	SwStarStableT := 0
	SwStarPitch := 0
	SwStarX0 := 0
	SwGradOk := false
	VarSetCapacity(SwGrad, 192, 0)
	SwDarkR := 22
	SwDarkG := 8
	SwDarkB := 22
	SwFrLearned := false
	SwLastStep := 0
	SwPiano := -1
	SwPianoDis := 0
	SwTipT := 0
	SwScanned := false
	SwLockFail := (SwLockN >= 3)
	SwFrameT := 0
	SwReactEst := 0.12
	SwFoundT := 0
	SwBarHold := false
	SwGlowX := []
	SwGlowT := []
	SwZL := []
	SwZH := []
	SwFishHeld := false
	SwPreK := 0
	SwParkAt := 0
	SwPressK := 0
	SwPressQ := 0
	SwPressMs := 90
	SwPressDecT := 0
	SwPressNom := 0
	SwPressCx := 0
	SwPressCy := 0
	SwPressPre := false
	SwPressSx := 0
	SwPressSy := 0
	SwWantK := 0
	SwWantT := 0
	SwWantNom := 0
	SwWantPre := false
	SwWantSx := 0
	SwWantSy := 0
	SwWantCx := 0
	SwWantCy := 0
	SwLitFastT := 0
	SwLitFastV := 0
	SwWantStrk := 0
	SwPressLit := 0
	SwLitRawN := 0
	SwHov1 := 0.025
	SwHov2 := 0.03
	SwMoveOn := 0.06
	SwHyb := 0.012
	SwPhaseReset()
	if (MacroRunning and RobloxHwnd and WinActive("ahk_id " . RobloxHwnd))
		MouseMove, %LookDownX%, %LookDownY%, 0
}

SwPhaseReset() {
	global SwVetoM, SwVetoZ, SwRecZ, SwDwell, SwDwellPN, SwPressN, SwClickStall, SwPress0At, SwUnsureK, SwUnsureT, SwUnsureR
	global SwSlotSt, SwSlotFirst, SwSlotHits, SwSlotLvl, SwSlotGone, SwOrder, SwK0, SwClicks, SwClickAt, SwClickLit, SwClickSlot, SwRetry, SwSlotBlind
	global SwStop, SwStopWhy, SwLastClick, SwTie, SwLastOnset, SwGradOk, SwPurpleN, SwClickTook, SwTieWas, SwWantK, SwWantStrk
	global SwOverK, SwOverT, SwOverL, SwOverR, SwOverS, SwTryAt
	SwPreEnd("reset")
	SwDwell := false
	SwWantK := 0
	SwWantStrk := 0
	SwSlotSt := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotFirst := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotHits := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotLvl := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotGone := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotBlind := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwTie := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwTieWas := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwVetoM := 0
	SwVetoZ := -1
	SwRecZ := -1
	SwOrder := []
	SwK0 := -1
	SwClicks := 0
	SwClickAt := 0
	SwClickLit := 0
	SwClickSlot := 0
	SwRetry := 0
	SwPurpleN := 0
	SwClickTook := 0
	SwDwellPN := 0
	SwPressN := 0
	SwClickStall := 0
	SwPress0At := 0
	SwUnsureK := 0
	SwUnsureT := 0
	SwUnsureR := 0
	SwOverK := 0
	SwOverT := 0
	SwOverL := 0
	SwOverR := -1
	SwOverS := 0
	SwTryAt := 0
	SwStop := false
	SwStopWhy := ""
	SwLastClick := 0
	SwLastOnset := 0
	SwGradOk := false
}

SwSlotX(k) {
	global SwSlotC0, SwPitch
	return SwSlotC0 + (k - 1) * SwPitch
}
