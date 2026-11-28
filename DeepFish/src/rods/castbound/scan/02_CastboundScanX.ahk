
CastboundScanX() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global CastBarL, CastBarW, CastFishX, CastScanned, CastFound
	global CastPrevL, CastPrevW, CastPrevF, CastSameN, CastSameT, CastStatic, QpcFreq
	global CastboundBarColors, CastboundBarTol, CastboundFishColors, CastboundFishTol, CastboundTrackColors, CastboundTrackTol
	global CbxKey, CbxR, CbxG, CbxB
	cxKey := CastboundBarColors . "|" . CastboundBarTol . "|" . CastboundFishColors . "|" . CastboundFishTol . "|" . CastboundTrackColors . "|" . CastboundTrackTol
	if (cxKey != CbxKey)
		{
		CbxKey := cxKey
		RodLut(CbxR, CbxG, CbxB, CastboundBarColors, CastboundBarTol, CastboundSwordX(), CastboundFishTol, CastboundTrackColors, CastboundTrackTol)
		}
	if (CastScanned)
		return CastFound
	CastScanned := true
	CastFound := false
	CastBarL := -1
	CastBarW := 0
	CastFishX := -1
	if (CaptureW < 80 or CaptureH < 6)
		return false

	row := CaptureH // 2
	rowOffset := row * CaptureW * 4

	; --- is the minigame even on screen? ----------------------------------------------------
	nTrk := 0
	trkFirst := -1
	trkLast := -1
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		tb := px & 0xFF
		tg := (px >> 8) & 0xFF
		tr := (px >> 16) & 0xFF
		tsum := tb + tg + tr
		cxH := CbxR[tr] & CbxG[tg] & CbxB[tb]
		if (((tb - tg) > 20 and (tr - tg) > 5 and tsum >= 180 and tsum <= 340) or (cxH & 0x7FC0000))
			{
			nTrk++
			if (trkFirst < 0)
				trkFirst := x
			trkLast := x
			}
		x++
		}
	if (nTrk < CaptureW * 0.10)
		return false
	if ((trkLast - trkFirst + 1) < CaptureW * 0.45)
		return false

	cbY1 := CaptureH // 3
	cbY2 := CaptureH // 2
	cbY3 := (CaptureH * 2) // 3
	cbGapMax := Round(CaptureW * 0.035)
	if (cbGapMax < 30)
		cbGapMax := 30
	bestL := -1
	bestLen := 0
	runS := -1
	runE := -1
	gap := 0
	cbX := 0
	while (cbX < CaptureW)
		{
		cbHits := 0
		for cbK, cbYY in [cbY1, cbY2, cbY3]
			{
			px := NumGet(pCaptureBits + 0, (cbYY*CaptureW*4) + (cbX*4), "UInt")
			cbB := px & 0xFF
			cbG := (px >> 8) & 0xFF
			cbR := (px >> 16) & 0xFF
			cbSum := cbB + cbG + cbR
			cxH := CbxR[cbR] & CbxG[cbG] & CbxB[cbB]
			cbIsTrk := (((cbB - cbG) > 20 and (cbR - cbG) > 5 and cbSum >= 180 and cbSum <= 340) or (cxH & 0x7FC0000))
			cbIsSw := ((cbG < 90 and cbB > 130 and (cbB - cbG) > 80 and cbR < 160) or (cxH & 0x3FE00))
			if (!cbIsTrk and !cbIsSw and (cbSum >= 110 or (cxH & 0x1FF)))
				cbHits++
			}
		if (cbHits >= 2)
			{
			if (runS < 0)
				runS := cbX
			runE := cbX
			gap := 0
			}
		else if (runS >= 0)
			{
			gap++
			if (gap > cbGapMax)
				{
				if (runE - runS + 1 > bestLen)
					{
					bestLen := runE - runS + 1
					bestL := runS
					}
				runS := -1
				gap := 0
				}
			}
		cbX++
		}
	if (runS >= 0 and (runE - runS + 1) > bestLen)
		{
		bestLen := runE - runS + 1
		bestL := runS
		}
	if (bestL >= 0 and bestLen >= 24 and bestLen <= CaptureW * 0.85)
		{
		CastBarL := FishBarLeft + bestL
		CastBarW := bestLen
		}

	; --- fallback: the gap the bar leaves in the purple track --------------------------------
	if (CastBarW <= 0)
		{
		tGap := Round(CaptureW * 0.02)
		if (tGap < 10)
			tGap := 10
		nTrk := 0
		tBest := -1
		tLen := 0
		tRun := -1
		tEnd := -1
		tG := 0
		x := 0
		while (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
			bb := px & 0xFF
			gg := (px >> 8) & 0xFF
			rr := (px >> 16) & 0xFF
			sum := bb + gg + rr
			cxH := CbxR[rr] & CbxG[gg] & CbxB[bb]
			isTrk := (((bb - gg) > 20 and (rr - gg) > 5 and sum >= 180 and sum <= 340) or (cxH & 0x7FC0000))
			if (isTrk)
				{
				nTrk++
				if (tRun >= 0)
					{
					tG++
					if (tG > tGap)
						{
						if (tEnd - tRun + 1 > tLen)
							{
							tLen := tEnd - tRun + 1
							tBest := tRun
							}
						tRun := -1
						tG := 0
						}
					}
				}
			else
				{
				if (tRun < 0)
					tRun := x
				tEnd := x
				tG := 0
				}
			x++
			}
		if (tRun >= 0 and (tEnd - tRun + 1) > tLen)
			{
			tLen := tEnd - tRun + 1
			tBest := tRun
			}
		if (nTrk >= CaptureW * 0.25 and tBest >= 0 and tLen >= CaptureW * 0.05 and tLen <= CaptureW * 0.9)
			{
			CastBarL := FishBarLeft + tBest
			CastBarW := tLen
			}
		}

	; --- the sword marker: deep violet, almost no green --------------------------------------
	y1 := CaptureH // 6
	y2 := CaptureH // 2
	y3 := (CaptureH * 5) // 6
	sBest := -1
	sLen := 0
	sRun := -1
	sPrev := -1
	sGap := 0
	x := 0
	while (x < CaptureW)
		{
		hits := 0
		for i, yy in [y1, y2, y3]
			{
			px := NumGet(pCaptureBits + 0, (yy*CaptureW*4) + (x*4), "UInt")
			bb := px & 0xFF
			gg := (px >> 8) & 0xFF
			rr := (px >> 16) & 0xFF
			cxH := CbxR[rr] & CbxG[gg] & CbxB[bb]
			if ((cxH & 0x3FE00) or (gg < 90 and bb > 130 and (bb - gg) > 80 and rr < 160))
				hits++
			}
		if (hits >= 2)
			{
			if (sRun < 0)
				sRun := x
			sPrev := x
			sGap := 0
			}
		else if (sRun >= 0)
			{
			sGap++
			if (sGap > 6)
				{
				if ((sPrev - sRun + 1) > sLen)
					{
					sLen := sPrev - sRun + 1
					sBest := (sRun + sPrev) // 2
					}
				sRun := -1
				sGap := 0
				}
			}
		x++
		}
	if (sRun >= 0 and (sPrev - sRun + 1) > sLen)
		{
		sLen := sPrev - sRun + 1
		sBest := (sRun + sPrev) // 2
		}
	if (sBest >= 0 and sLen >= 6)
		CastFishX := FishBarLeft + sBest

	DllCall("QueryPerformanceCounter", "Int64*", csNow)
	if (CastBarW > 0 and CastBarL = CastPrevL and CastBarW = CastPrevW and CastFishX = CastPrevF)
		{
		CastSameN := CastSameN + 1
		if (!CastSameT)
			CastSameT := csNow
		}
	else
		{
		CastSameN := 0
		CastSameT := 0
		}
	CastPrevL := CastBarL
	CastPrevW := CastBarW
	CastPrevF := CastFishX
	CastStatic := (CastSameT and ((csNow - CastSameT) / QpcFreq) >= 0.25)

	CastFound := (CastBarW > 0 and CastFishX >= 0)
	return CastFound
}
