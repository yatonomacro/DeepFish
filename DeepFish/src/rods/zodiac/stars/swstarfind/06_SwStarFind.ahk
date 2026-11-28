
SwStarFind() {
	global NoteOriginX, NoteOriginY, NoteH, SwS, SwSB, SwStarFound, SwStarY, SwStarX0, SwStarPitch, SwPitch, SwSlotC0, SwStarYRef, SwStarYRefH, SwStarFullT, WindowHeight
	yn := Round(1060 * SwS) - NoteOriginY
	half := Round(10 * SwS)
	best := 0
	bcs := ""
	Loop % 2 * half + 1
		{
		y := yn - half + A_Index - 1
		if (!SwStarRow(y, cs, tot))
			continue
		if (tot > best)
			{
			best := tot
			SwStarY := y
			bcs := cs
			}
		}
	if (best <= 0)
		{
		by := -1
		if (SwStarYRef >= 0 and SwStarYRefH = WindowHeight)
			best := SwStarRows(SwStarYRef - half, SwStarYRef + half, 1, yn, half, by)
		if (by < 0 and (!SwStarFullT or SwNow() - SwStarFullT >= 1.0 or SwDarkTest()))
			{
			SwStarFullT := SwNow()
			st := Round(2 * SwS)
			if (st < 1)
				st := 1
			best := SwStarRows(0, NoteH - 1, st, yn, half, by)
			}
		if (by >= 0)
			{
			SwStarRow(by, bcs, tot)
			SwStarY := by
			}
		}
	if (best <= 0 or !IsObject(bcs))
		return false
	SwStarFound := true
	SwStarSet(bcs)
	SwLog("stars y=" . (NoteOriginY + SwStarY) . " x0=" . Round(SwStarX0) . " pitch=" . Round(SwStarPitch, 2))
	return true
}

SwPitchOk(p) {
	global SwPitchRef, SwPitchRefH, WindowHeight
	nom := 0.0625 * WindowHeight
	if (p >= 0.90 * nom and p <= 1.05 * nom)
		return true
	return (SwPitchRef > 0 and SwPitchRefH = WindowHeight and p >= 0.95 * SwPitchRef and p <= 1.05 * SwPitchRef)
}

SwStarRows(y0, y1, st, yn, half, ByRef by) {
	best := 0
	by := -1
	y := y0
	while (y <= y1)
		{
		if ((y < yn - half or y > yn + half) and SwStarRow(y, cs, tot) and tot > best and SwPitchOk((cs[12] - cs[1]) / 11))
			{
			best := tot
			by := y
			}
		y += st
		}
	if (by >= 0 and st > 1)
		{
		yc := by
		Loop % 2 * st - 1
			{
			y := yc - st + A_Index
			if (SwStarRow(y, cs, tot) and tot >= best and SwPitchOk((cs[12] - cs[1]) / 11))
				{
				best := tot
				by := y
				}
			}
		}
	return best
}

SwStarSet(cs) {
	global NoteOriginX, SwStarX0, SwStarPitch, SwPitch, SwSlotC0, SwStarStableT, SwSX
	np := (cs[12] - cs[1]) / 11
	if (Abs(np - SwStarPitch) > 0.4 or Abs(NoteOriginX + cs[1] - SwStarX0) > 1.5)
		SwStarStableT := SwNow()
	SwStarX0 := NoteOriginX + cs[1]
	SwStarPitch := np
	SwPitch := SwStarPitch * 1.28333
	if (Abs(SwPitch - 115.5 * SwSX) > 0.01 * 115.5 * SwSX)
		SwPitch := 115.5 * SwSX
	SwSlotC0 := SwStarX0 + 5.5 * SwStarPitch - 5.5 * SwPitch
}

SwFrameTop() {
	global pCaptureBits, CaptureW, CaptureH, SwPrmFr, SwPrmFrI, SwS, SwSB, SwLastC, FishBarLeft, FishBarTop, WindowWidth, WindowHeight, SwXBar, SwXBarN
	y0 := Round(WindowHeight * 0.83) - Round(FishBarTop)
	y1 := Round(WindowHeight * 0.89) - Round(FishBarTop)
	if (y0 < 0)
		y0 := 0
	if (y1 > CaptureH - 12)
		y1 := CaptureH - 12
	need := Round(3 * SwSB)
	if (need < 2)
		need := 2
	span := Round(8 * SwSB)
	cx := (SwLastC >= 0) ? SwLastC : WindowWidth / 2
	found := []
	for i, k in [-3, -2, -1, 1, 2, 3]
		{
		x := Round(cx + k * 0.05 * WindowWidth) - Round(FishBarLeft)
		if (x < 0 or x >= CaptureW)
			continue
		y := SwColScan(x, y0, y1, need, span, &SwPrmFr, &SwPrmFrI)
		Loop % SwXBarN
			{
			yy := SwColScan(x, y0, y1, need, span, &SwXBar + (A_Index - 1) * 48, &SwXBar + (A_Index - 1) * 48 + 24)
			if (yy >= 0 and (y < 0 or yy < y))
				y := yy
			}
		if (y >= 0)
			found.Push(y)
		}
	if (!found.Length())
		return -1
	return Round(SwMedian(found))
}
