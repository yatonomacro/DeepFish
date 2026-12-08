
LineScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global LineList, LineFishX, LineNoteX, LineFound, LineScanned
	global LineBarL, LineBarW, LineBarAge, LineFishSeen, SpecialRod, DarkHoldN, DarkFlashing, DarkAcc
	if (LineScanned)
		return LineFound
	LineScanned := true
	if (SpecialRod = "Darkheart")
		{
		if (FrameIsDark())
			{
			DarkHoldN := DarkHoldN + 1
			if (DarkHoldN <= 45 and LineBarW >= 1)
				{
				if (!DarkFlashing)
					DarkAcc := 0
				DarkFlashing := true
				return LineFound
				}
			}
		else
			{
			DarkHoldN := 0
			DarkFlashing := false
			}
		}
	LineFound := false
	LineFishSeen := false
	LineFishX := -1
	LineNoteX := -1
	LineList := []

	VarSetCapacity(HitBuf, CaptureW * 4, 0)
	pHits := &HitBuf

	pFn := LineHitsFn()
	if (pFn)
		rows := DllCall(pFn, "Ptr", pCaptureBits, "Int", CaptureW, "Int", CaptureH, "Ptr", pHits, "Int")
	else
		rows := LineHitsAhk(pCaptureBits, CaptureW, CaptureH, pHits)

	need := Round(rows * 0.5)
	if (need < 2)
		need := 2

	s := -1
	p := -1
	x := 1
	q := pHits + 4
	while (x < CaptureW)
		{
		if (NumGet(q + 0, 0, "UInt") >= need)
			{
			if (s < 0)
				s := x, p := x
			else if (x - p <= 3)
				p := x
			else
				{
				LineList.Push((s + p) // 2)
				s := x
				p := x
				}
			}
		x++, q += 4
		}
	if (s >= 0)
		{
		LineList.Push((s + p) // 2)
		}
	if (SpecialRod = "Black Fairy")
		{
		LineFound := FairyLines()
		return LineFound
		}

	bestGap := 999
	fi := -1
	i := 1
	while (i < LineList.Length())
		{
		gap := LineList[i+1] - LineList[i]
		if (gap >= 4 and gap <= 20 and gap < bestGap)
			bestGap := gap, fi := i
		i++
		}
	pinCol := false
	if (SpecialRod = "Pinions Aria" and PinMarkerX(fcx))
		{
		pinCol := true
		ci := 1
		while (ci < LineList.Length())
			{
			cg := LineList[ci+1] - LineList[ci]
			if (cg >= 3 and cg <= 20 and Abs(((LineList[ci] + LineList[ci+1]) / 2) - fcx) <= 8)
				{
				fcx := (LineList[ci] + LineList[ci+1]) / 2
				break
				}
			ci++
			}
		}
	else if (fi < 0)
		{
		LineBarAge := LineBarAge + 1
		return false
		}
	else
		fcx := (LineList[fi] + LineList[fi+1]) / 2
	LineFishX := FishBarLeft + fcx
	LineFishSeen := true

	others := []
	i := 1
	while (i <= LineList.Length())
		{
		if (pinCol ? (Abs(LineList[i] - fcx) > 8 and LineList[i] >= 3 and LineList[i] <= CaptureW - 4) : (i != fi and i != fi + 1))
			others.Push(LineList[i])
		i++
		}

	if (others.Length() >= 2)
		{
		expW := (LineBarW >= 40) ? LineBarW : 0
		lo := -1
		hi := -1
		if (pinCol)
			{
			oLft := others[1]
			oRgt := others[others.Length()]
			if (oRgt - oLft >= 40 and oRgt - oLft <= CaptureW * 0.75)
				{
				lo := oLft
				hi := oRgt
				if (expW > 0 and Abs((oRgt - oLft + 1) - expW) > expW * 0.25)
					{
					pi := 1
					while (pi < others.Length())
						{
						pj := pi + 1
						while (pj <= others.Length())
							{
							if (Abs((others[pj] - others[pi] + 1) - expW) <= 6)
								{
								lo := others[pi]
								hi := others[pj]
								pi := others.Length()
								break
								}
							pj++
							}
						pi++
						}
					}
				}
			}
		vgSkip := false
		if (SpecialRod = "Verdant Oath")
			{
			vgSkip := true
			vgo1 := Round(CaptureW * 0.005)
			vgo2 := Round(CaptureW * 0.018)
			vgR := []
			vgL := []
			vgi := 1
			while (vgi <= LineList.Length())
				{
				vgR[vgi] := LineGreenAt(LineList[vgi] + vgo1, LineList[vgi] + vgo2)
				vgL[vgi] := LineGreenAt(LineList[vgi] - vgo1, LineList[vgi] - vgo2)
				vgi++
				}
			vgi := 1
			while (vgi < LineList.Length())
				{
				if (vgR[vgi] and vgi != fi and vgi != fi + 1)
					{
					vgj := vgi + 1
					while (vgj <= LineList.Length())
						{
						if (vgL[vgj] and vgj != fi and vgj != fi + 1 and LineList[vgj] - LineList[vgi] >= 40 and (lo < 0 or LineList[vgj] - LineList[vgi] > hi - lo))
							{
							lo := LineList[vgi]
							hi := LineList[vgj]
							}
						vgj++
						}
					}
				vgi++
				}
			if (lo < 0 and expW > 0)
				{
				vgi := 1
				while (vgi <= LineList.Length())
					{
					vge := LineList[vgi]
					if (vgi != fi and vgi != fi + 1 and vgR[vgi] and LineBrownAt(vge - vgo1))
						{
						lo := vge
						hi := vge + expW - 1
						if (hi > CaptureW - 1)
							hi := CaptureW - 1
						break
						}
					if (vgi != fi and vgi != fi + 1 and vgL[vgi] and LineBrownAt(vge + vgo1))
						{
						hi := vge
						lo := vge - expW + 1
						if (lo < 0)
							lo := 0
						break
						}
					vgi++
					}
				}
			}
		bestScore := 999999
		oi := vgSkip ? others.Length() : 1
		while (lo < 0 and oi < others.Length())
			{
			oj := oi + 1
			while (oj <= others.Length())
				{
				sep := others[oj] - others[oi]
				if (sep >= 40)
					{
					score := (expW > 0) ? Abs(sep - expW) : Abs(sep - 200)
					if (score < bestScore)
						{
						bestScore := score
						lo := others[oi]
						hi := others[oj]
						}
					}
				oj++
				}
			oi++
			}
		if (lo >= 0)
			{
			LineBarL := FishBarLeft + lo
			LineBarW := hi - lo + 1
			LineBarAge := 0
			}
		else
			LineBarAge := LineBarAge + 1
		}
	else if (others.Length() = 1)
		{
		e := others[1]
		lsSide := ""
		ext := (LineBarW >= 40) ? LineBarW : 200
		if (LineBarW >= 40)
			{
			lsHL := e - LineBarW + 1
			lsHR := e + LineBarW - 1
			lsOkL := (lsHL >= -12)
			lsOkR := (lsHR <= CaptureW + 11)
			if (lsOkL and lsOkR)
				{
				if (LineBarAge <= 3)
					{
					lsPrevL := LineBarL - FishBarLeft
					lsSide := (Abs(lsHL - lsPrevL) <= Abs(e - lsPrevL)) ? "L" : "R"
					}
				else if (Abs(lsHL - fcx) <= 14 or lsHL <= 2)
					lsSide := "L"
				else if (Abs(lsHR - fcx) <= 14 or lsHR >= CaptureW - 3)
					lsSide := "R"
				}
			else if (lsOkL)
				lsSide := "L"
			else if (lsOkR)
				lsSide := "R"
			}
		if (lsSide = "")
			{
			spL := ColSpread(e - 120, e - 6, fcx)
			spR := ColSpread(e + 6, e + 120, fcx)
			if (spL > spR and spL > 0)
				lsSide := "L"
			else if (spR > 0)
				lsSide := "R"
			}
		if (lsSide = "L")
			{
			bl := e - ext + 1
			if (bl < 0)
				bl := 0
			LineBarL := FishBarLeft + bl
			LineBarW := e - bl + 1
			LineBarAge := 0
			}
		else if (lsSide = "R")
			{
			br := e + ext - 1
			if (br > CaptureW - 1)
				br := CaptureW - 1
			LineBarL := FishBarLeft + e
			LineBarW := br - e + 1
			LineBarAge := 0
			}
		else
			LineBarAge := LineBarAge + 1
		}
	else
		LineBarAge := LineBarAge + 1

	if (LineBarW < 1 or LineBarAge > 12)
		return false

	LineFound := true
	return true
}
