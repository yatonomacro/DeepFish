
TryhardScanX() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, WindowHeight, LastFishX
	global TryScanned, TryFound, TryFishX, TryBarL, TryBarW, TryPrmReady
	global TryPrm1, TryPrm1I, TryPrm2, TryPrm2I, TryPrm3, TryPrm3I, TryPrmF, TryPrmFI, TryPrmT, TryPrmTI
	global TryhardBarColors, TryhardBarTol, TryhardFishColors, TryhardFishTol, TryhardTrackColors, TryXKey, TryXBuf, TryXNB, TryXNF
	if (TryScanned)
		return TryFound
	TryScanned := true
	TryFound := false
	TryFishX := -1
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 6)
		return false
	if (!TryPrmReady)
		{
		PcSetPrm(TryPrm1, "0x33030B", 14, 0, 0)
		PcSetPrm(TryPrm1I, "0x33030B", 14, 0, 1)
		PcSetPrm(TryPrm2, "0x5F020A", 30, 0, 0)
		PcSetPrm(TryPrm2I, "0x5F020A", 30, 0, 1)
		PcSetPrm(TryPrm3, "0xBE0C0E", 66, 0, 0)
		PcSetPrm(TryPrm3I, "0xBE0C0E", 66, 0, 1)
		PcSetPrm(TryPrmF, "0x2F020C", 14, 0, 0)
		PcSetPrm(TryPrmFI, "0x2F020C", 14, 0, 1)
		PcSetPrm(TryPrmT, "0x3A0608", 14, 0, 0)
		PcSetPrm(TryPrmTI, "0x3A0608", 14, 0, 1)
		TryPrmReady := true
		}
	txKey := TryhardBarColors . "|" . TryhardBarTol . "|" . TryhardFishColors . "|" . TryhardFishTol . "|" . TryhardTrackColors
	if (txKey != TryXKey)
		{
		TryXKey := txKey
		txB := ColorListParse(TryhardBarColors)
		txF := ColorListParse(TryhardFishColors)
		txT := ColorListParse(TryhardTrackColors)
		TryXNB := (txB.n > 9) ? 9 : txB.n
		TryXNF := (txF.n > 9) ? 9 : txF.n
		VarSetCapacity(TryXBuf, 48 * (TryXNB + TryXNF + 1), 0)
		Loop, % TryXNB
			PcPrmAt(&TryXBuf + 48 * (A_Index - 1), txB.r[A_Index], txB.g[A_Index], txB.b[A_Index], RodCap(txB, A_Index, txT, RodTol(TryhardBarTol)), 0)
		Loop, % TryXNF
			PcPrmAt(&TryXBuf + 48 * (TryXNB + A_Index - 1), txF.r[A_Index], txF.g[A_Index], txF.b[A_Index], RodTol(TryhardFishTol), 0)
		}
	tfMaxW := Round(CaptureW * 0.02)
	tfNear := Round(CaptureW * 0.003) + 1
	tfC := []
	for tfI, tfO in [Round(WindowHeight * 0.0028), Round(WindowHeight * 0.0049), Round(WindowHeight * 0.0069)]
		{
		if (tfO < 1 or tfO > 17)
			continue
		tfR := []
		TryRowRuns(pCaptureBits - tfO * CaptureW * 4, TryPrmF, TryPrmFI, 1, tfR)
		Loop, % TryXNF
			TryRowRunsAt(pCaptureBits - tfO * CaptureW * 4, &TryXBuf + 48 * (TryXNB + A_Index - 1), 1, tfR)
		if (TryXNF)
			TryRunsMerge(tfR, 1)
		for tfK, tfV in tfR
			{
			if (tfV[2] - tfV[1] + 1 >= 3 and tfV[2] - tfV[1] + 1 <= tfMaxW)
				tfC.Push([(tfV[1] + tfV[2]) / 2, tfI])
			}
		}
	if (TryXNF)
		{
		tvK := Round(CaptureW * 0.012) + 2
		tvC := []
		for tfK, tfV in tfC
			{
			if (TryFishLineAt(Round(tfV[1]), tvK))
				tvC.Push(tfV)
			}
		tfC := tvC
		}
	tfBest := -1
	tfBestD := 999999
	for tfK, tfV in tfC
		{
		tfSeen := 1 << tfV[2]
		for tfK2, tfV2 in tfC
			{
			if (Abs(tfV2[1] - tfV[1]) <= tfNear)
				tfSeen := tfSeen | (1 << tfV2[2])
			}
		if (((tfSeen >> 1) & 1) + ((tfSeen >> 2) & 1) + ((tfSeen >> 3) & 1) >= 2)
			{
			tfD := (LastFishX >= 0) ? Abs(FishBarLeft + tfV[1] - LastFishX) : Abs(tfV[1] - CaptureW / 2)
			if (tfD < tfBestD)
				{
				tfBestD := tfD
				tfBest := tfV[1]
				}
			}
		}
	if (tfBest >= 0)
		{
		TryFishX := FishBarLeft + tfBest
		LastFishX := TryFishX
		}
	tbGap := Round(CaptureW * 0.006)
	tbMinW := Round(CaptureW * 0.02)
	if (tbMinW < 12)
		tbMinW := 12
	tbLs := []
	tbRs := []
	for tbI, tbY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		tbP := pCaptureBits + tbY * CaptureW * 4
		tbR := []
		TryRowRuns(tbP, TryPrm1, TryPrm1I, 0, tbR)
		TryRowRuns(tbP, TryPrm2, TryPrm2I, 0, tbR)
		TryRowRuns(tbP, TryPrm3, TryPrm3I, 0, tbR)
		Loop, % TryXNB
			TryRowRunsAt(tbP, &TryXBuf + 48 * (A_Index - 1), 0, tbR)
		tbJ := 2
		while (tbJ <= tbR.Length())
			{
			tbV := tbR[tbJ]
			tbK := tbJ - 1
			while (tbK >= 1 and tbR[tbK][1] > tbV[1])
				{
				tbR[tbK + 1] := tbR[tbK]
				tbK--
				}
			tbR[tbK + 1] := tbV
			tbJ++
			}
		tbA := -1
		tbB := -1
		tbS := -1
		tbE := -1
		for tbK, tbV in tbR
			{
			if (tbS >= 0 and (tbV[1] - tbE - 1 <= tbGap or TryGapBright(tbP, tbE + 1, tbV[1] - 1)))
				{
				if (tbV[2] > tbE)
					tbE := tbV[2]
				}
			else
				{
				if (tbS >= 0 and tbE - tbS > tbB - tbA)
					{
					tbA := tbS
					tbB := tbE
					}
				tbS := tbV[1]
				tbE := tbV[2]
				}
			}
		if (tbS >= 0 and tbE - tbS > tbB - tbA)
			{
			tbA := tbS
			tbB := tbE
			}
		if (tbA >= 0 and tbB - tbA + 1 >= tbMinW and tbB - tbA + 1 <= CaptureW * 0.6)
			{
			tbLs.Push(tbA)
			tbRs.Push(tbB)
			}
		}
	if (tbLs.Length() < 2)
		return false
	tbA := (tbLs.Length() = 3) ? MedianOf(tbLs) : ((tbLs[1] > tbLs[2]) ? tbLs[1] : tbLs[2])
	tbB := (tbRs.Length() = 3) ? MedianOf(tbRs) : ((tbRs[1] < tbRs[2]) ? tbRs[1] : tbRs[2])
	tbO := Round(CaptureW * 0.006) + 2
	tbTL := TryTrackAtX(tbA - tbO)
	tbTR := TryTrackAtX(tbB + tbO)
	if (!(tbTL or tbA - tbO < 0) or !(tbTR or tbB + tbO >= CaptureW) or !(tbTL or tbTR))
		return false
	if (tfBest >= 0)
		{
		tbP := pCaptureBits + Floor(CaptureH * 0.50) * CaptureW * 4
		tbSum := 0
		Loop, 8
			tbSum += (NumGet(tbP + Round(tbA + (tbB - tbA) * (A_Index + 1) / 10) * 4, 0, "UInt") >> 16) & 0xFF
		if (tbSum <= 8 * 90)
			{
			tbPh := Round(CaptureW * 0.006)
			if (tfBest >= tbA - tbPh and tfBest <= tbA + tbPh + 2)
				tbA := Round(tfBest + tbPh + 1)
			else if (tfBest >= tbB - tbPh - 2 and tfBest <= tbB + tbPh)
				tbB := Round(tfBest - tbPh - 1)
			}
		}
	if (tbB - tbA + 1 < tbMinW)
		return false
	if (tfBest < 0)
		{
		tqC := []
		for tqI, tqY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
			{
			tqP := pCaptureBits + tqY * CaptureW * 4
			tqSum := 0
			tqN := 0
			tqX := tbA + 2
			while (tqX <= tbB - 2)
				{
				tqPx := NumGet(tqP + tqX * 4, 0, "UInt")
				tqR := (tqPx >> 16) & 0xFF
				if (tqR > ((tqPx >> 8) & 0xFF) + 60 and tqR > (tqPx & 0xFF) + 60)
					{
					tqSum += tqR
					tqN++
					}
				tqX++
				}
			if (tqN < 8)
				continue
			tqRef := tqSum / tqN
			if (tqRef < 110)
				continue
			tqS := -1
			tqX := tbA + 2
			while (tqX <= tbB - 1)
				{
				tqPx := (tqX <= tbB - 2) ? NumGet(tqP + tqX * 4, 0, "UInt") : 0xFFFFFF
				tqR := (tqPx >> 16) & 0xFF
				tqD := (tqR < tqRef * 0.72 and ((tqPx >> 8) & 0xFF) < 40 and (tqPx & 0xFF) < 40)
				if (tqD and tqS < 0)
					tqS := tqX
				else if (!tqD and tqS >= 0)
					{
					if (tqX - tqS >= 3 and tqX - tqS <= tfMaxW)
						tqC.Push([(tqS + tqX - 1) / 2, tqI, (tqS <= tbA + 2 or tqX >= tbB - 1) ? 100000 : 0])
					tqS := -1
					}
				tqX++
				}
			}
		tqBestD := 999999
		for tqK, tqV in tqC
			{
			tqSeen := 1 << tqV[2]
			for tqK2, tqV2 in tqC
				{
				if (Abs(tqV2[1] - tqV[1]) <= tfNear)
					tqSeen := tqSeen | (1 << tqV2[2])
				}
			if (((tqSeen >> 1) & 1) + ((tqSeen >> 2) & 1) + ((tqSeen >> 3) & 1) >= 2)
				{
				tqD := (LastFishX >= 0) ? Abs(FishBarLeft + tqV[1] - LastFishX) + tqV[3] : Abs(tqV[1] - (tbA + tbB) / 2) + tqV[3]
				if (tqD < tqBestD)
					{
					tqBestD := tqD
					tfBest := tqV[1]
					}
				}
			}
		if (tfBest >= 0)
			{
			TryFishX := FishBarLeft + tfBest
			LastFishX := TryFishX
			}
		}
	if (tfBest < 0)
		{
		ttC := []
		ttK := Round(CaptureW * 0.003) + 2
		for ttI, ttY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
			{
			ttP := pCaptureBits + ttY * CaptureW * 4
			ttR := []
			TryRowRuns(ttP, TryPrmT, TryPrmTI, 1, ttR)
			for ttJ, ttV in ttR
				{
				if (ttV[2] - ttV[1] + 1 < 2 or ttV[2] - ttV[1] + 1 > tfMaxW)
					continue
				if (ttV[2] >= tbA - tbO and ttV[1] <= tbB + tbO)
					continue
				if (ttV[1] - ttK < 0 or ttV[2] + ttK >= CaptureW)
					continue
				if (TryTrackPx(NumGet(ttP + (ttV[1] - ttK) * 4, 0, "UInt")) and TryTrackPx(NumGet(ttP + (ttV[2] + ttK) * 4, 0, "UInt")))
					ttC.Push([(ttV[1] + ttV[2]) / 2, ttI])
				}
			}
		ttBestD := 999999
		for ttJ, ttV in ttC
			{
			ttSeen := 1 << ttV[2]
			for ttJ2, ttV2 in ttC
				{
				if (Abs(ttV2[1] - ttV[1]) <= tfNear)
					ttSeen := ttSeen | (1 << ttV2[2])
				}
			if (((ttSeen >> 1) & 1) + ((ttSeen >> 2) & 1) + ((ttSeen >> 3) & 1) >= 2)
				{
				ttD := (LastFishX >= 0) ? Abs(FishBarLeft + ttV[1] - LastFishX) : Abs(ttV[1] - (tbA + tbB) / 2)
				if (ttD < ttBestD)
					{
					ttBestD := ttD
					tfBest := ttV[1]
					}
				}
			}
		if (tfBest >= 0)
			{
			TryFishX := FishBarLeft + tfBest
			LastFishX := TryFishX
			}
		}
	TryBarL := FishBarLeft + tbA
	TryBarW := tbB - tbA + 1
	TryFound := true
	return true
}
