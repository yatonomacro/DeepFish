
UiEdgeTick() {
	global UiState, UiLearnT, UiLearnN, UiAccT, UiAccB, UiEdgeTY, UiEdgeBY, UiPeakT, UiPeakB, UiThr
	global UiGoneT, UiGreenT, UiCallN, UiTopRows, UiBotOff, UiEdgeH, QpcFreq, UiEdgesKnownGood
	global UiCntT, UiCntB, UiEdgeLatch, UiTopStart, UiLatchMs, UiFightT0, UiArmT, UiResumeF, UiLastGone
	global SpecialRod
	if (UiState = 0)
		return "off"
	DllCall("QueryPerformanceCounter", "Int64*", unow)
	UiCallN := UiCallN + 1
	if (UiState = 1)
		{
		if (Mod(UiCallN, 2) = 0)
			{
			UiLearnRot := Mod(UiLearnN, 3)
			r := ((UiTopStart >= 2) ? UiTopStart : 2) + UiLearnRot
			while (r <= UiTopRows - 3)
				{
				UiAccT[r] := (UiAccT.HasKey(r) ? UiAccT[r] : 0) + UiEdgeFrac(r, 8)
				UiCntT[r] := (UiCntT.HasKey(r) ? UiCntT[r] : 0) + 1
				r := r + 3
				}
			r := UiBotOff + 2 + UiLearnRot
			while (r <= UiEdgeH - 3)
				{
				UiAccB[r] := (UiAccB.HasKey(r) ? UiAccB[r] : 0) + UiEdgeFrac(r, 8)
				UiCntB[r] := (UiCntB.HasKey(r) ? UiCntB[r] : 0) + 1
				r := r + 3
				}
			UiLearnN := UiLearnN + 1
			}
		if (UiLearnN >= 9 and ((unow - UiLearnT) / QpcFreq) >= 0.5)
			{
			bT := -1
			bTv := -1
			for k, v in UiAccT
				{
				v := v / UiCntT[k]
				if (v > bTv)
					{
					bTv := v
					bT := k
					}
				}
			bB := -1
			bBv := -1
			for k, v in UiAccB
				{
				v := v / UiCntB[k]
				if (v > bBv)
					{
					bBv := v
					bB := k
					}
				}
			UiPeakT := (bT >= 0) ? bTv : 0
			UiPeakB := (bB >= 0) ? bBv : 0
			if (UiPeakT < 0.4 or UiPeakB < 0.4)
				{
				if (((unow - UiFightT0) / QpcFreq) < 3.0)
					{
					UiEdgeRelearn(unow)
					return "learning"
					}
				UiState := 3
				return "present"
				}
			UiEdgeBandMax(bT - 1, bT + 1, 1, 2, rt)
			UiEdgeBandMax(bB - 1, bB + 1, 1, 2, rb)
			UiEdgeTY := rt
			UiEdgeBY := rb
			UiThr := 0.5 * (UiPeakT + UiPeakB)
			UiState := 2
			UiArmT := unow
			UiEdgesKnownGood := true
			}
		return "learning"
		}
	if (UiState = 2 and Mod(UiCallN, 2) = 0)
		{
		sT := UiEdgeFrac(UiEdgeTY, 3)
		sB := UiEdgeFrac(UiEdgeBY, 3)
		uiRb := (SpecialRod = "Recordbreaker" and RbReelScan())
		if (uiRb or sT >= 0.5 * UiPeakT or (sT >= 0.25 * UiPeakT and sB >= 0.5 * UiPeakB))
			{
			UiLastGone := false
			if (uiRb)
				UiEdgeLatch := false, UiGoneT := 0
			if (!UiEdgeLatch and (!UiGoneT or (sT >= UiResumeF * UiPeakT and sB >= UiResumeF * UiPeakB) or ((unow - UiGoneT) * 1000.0 / QpcFreq) >= 500))
				{
				UiGoneT := 0
				UiGreenT := 0
				}
			}
		else
			{
			UiLastGone := true
			if (!UiGoneT)
				UiGoneT := unow
			else if (((unow - UiGoneT) * 1000.0 / QpcFreq) >= UiLatchMs)
				UiEdgeLatch := true
			if (!UiEdgeLatch and ((unow - UiArmT) / QpcFreq) < 1.5 and (UiEdgeBandMax(UiTopStart, UiTopRows - 3, 1, 8, UiRelearnRow) >= 0.5 * UiPeakT or UiEdgeBandMax(UiBotOff + 2, UiEdgeH - 3, 1, 8, UiRelearnRow) >= 0.5 * UiPeakB))
				{
				UiEdgeRelearn(unow)
				return "learning"
				}
			}
		}
	if ((UiState = 3 and Mod(UiCallN, 10) = 0) or (UiState = 2 and UiGoneT and Mod(UiCallN, 3) = 0))
		{
		if (GreenCornerPresent())
			{
			if (!UiGreenT)
				UiGreenT := unow
			}
		else
			UiGreenT := 0
		}
	goneMs := UiGoneT ? ((unow - UiGoneT) * 1000.0 / QpcFreq) : 0
	greenMs := UiGreenT ? ((unow - UiGreenT) * 1000.0 / QpcFreq) : 0
	if (UiState = 2 and goneMs >= 500 and (UiEdgeLatch or UiLastGone))
		return "gone"
	if (UiState = 2 and goneMs >= 200 and greenMs >= 200)
		return "gone"
	if (UiState = 3 and greenMs >= 800)
		return "gone"
	return "present"
}

UiHandsOff(uhTick) {
	global UiGoneT, UiState, SpecialRod, PrecisionDown, PrecisionUpAt, MaxLeftToggle, MaxRightToggle, BelDown, UiCallN, DarkFlashing
	if (SpecialRod = "Tranquility" or SpecialRod = "Lullaby" or SpecialRod = "Stellarwave Melody")
		return false
	if (uhTick and UiState = 2)
		{
		if (Mod(UiCallN, 2) = 0)
			UiCallN := UiCallN + 1
		UiEdgeTick()
		}
	if (!UiGoneT)
		return false
	if (SpecialRod = "Darkheart" and (DarkFlashing or FrameIsDark()))
		return false
	MaxLeftToggle := false
	MaxRightToggle := false
	if (PrecisionDown or GetKeyState("LButton"))
		{
		send {lbutton up}
		PrecisionDown := false
		DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
		}
	if (SpecialRod = "Bellona's Waraxe" and (BelDown[1] or BelDown[2] or GetKeyState("RButton")))
		BellonaRelease()
	return true
}

UiEdgeRelearn(ut) {
	global UiState, UiLearnT, UiLearnN, UiAccT, UiAccB, UiCntT, UiCntB, UiGoneT, UiGreenT, UiCallN, UiLastGone
	UiState := 1
	UiLastGone := false
	UiLearnT := ut
	UiLearnN := 0
	UiAccT := {}
	UiAccB := {}
	UiCntT := {}
	UiCntB := {}
	UiGoneT := 0
	UiGreenT := 0
	UiCallN := 1
}
