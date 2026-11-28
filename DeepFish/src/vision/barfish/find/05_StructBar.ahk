
; ---- Color-free structural bar detector -----------------------------------------------------

StructBar() {
	global CaptureW, CaptureH, RunLeft, RunWidth, BarScanRow, BarRowAgreement
	if (CaptureW < 24 or CaptureH < 4)
		return false
	nRows := 9
	if (CaptureH < nRows)
		nRows := CaptureH
	ls := []
	ws := []
	cs := []
	ys := []
	Loop, % nRows
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / (nRows*2))
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		if (!ScanRowBar(y, 8))
			continue
		if (RunWidth < CaptureW * 0.05 or RunWidth > CaptureW * 0.72)
			continue
		ls.Push(RunLeft)
		ws.Push(RunWidth)
		cs.Push(RunLeft + RunWidth/2)
		ys.Push(y)
		}
	cnt := cs.MaxIndex()
	if (!cnt)
		cnt := 0
	if (cnt < 4)
		{
		BarRowAgreement := cnt
		return false
		}
	mc := MedianOf(cs)
	mw := MedianOf(ws)
	agree := 0
	bi := 0
	bd := 999999
	for i, c in cs
		{
		if (Abs(c - mc) <= CaptureW * 0.10 and ws[i] >= mw*0.6 and ws[i] <= mw*1.6)
			{
			agree++
			d := Abs(c - mc)
			if (d < bd)
				{
				bd := d
				bi := i
				}
			}
		}
	BarRowAgreement := agree
	if (agree < 4 or !bi)
		return false
	RunLeft := ls[bi]
	RunWidth := ws[bi]
	BarScanRow := ys[bi]
	return true
}


StripSig() {
	global pCaptureBits, CaptureW, CaptureH
	if (!pCaptureBits or CaptureW < 4 or CaptureH < 1)
		return 0
	sg := 0
	yN := 3
	Loop, % yN
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / (yN*2))
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		off := y * CaptureW * 4
		x := 0
		while (x < CaptureW)
			{
			sg := sg + ((NumGet(pCaptureBits + 0, off + (x*4), "UInt") & 0xFFFFFF) * (x + 1))
			x += 3
			}
		}
	return sg
}

; ---- Minigame presence, scored 0-100 ---------------------------------------------------------

NoteHoldZone(w) {
	z := w * 0.20
	if (z < 10)
		z := 10
	return z
}

MgDetect() {
	global SpecialRod, CaptureW, RunWidth
	global MgSawBar, MgSawFish, MgSawArrow, MgConf
	MgSawBar := false
	MgSawFish := false
	MgSawArrow := false
	if (SpecialRod = "Tranquility")
		{
		MgSawFish := ManiaVisible()
		MgConf := MgSawFish ? 80 : 0
		return MgConf
		}
	sc := 0
	if (FishLineVisible())
		{
		MgSawFish := true
		sc += 55
		}
	if (MinigameVisible(6))
		{
		MgSawBar := true
		sc += 40
		}
	if (sc = 0 and FindArrowX() >= 0)
		{
		MgSawArrow := true
		sc := 30
		}
	if (MgSawBar and RunWidth > 10 and RunWidth < CaptureW * 0.7)
		sc += 5
	if (sc > 100)
		sc := 100
	MgConf := sc
	return sc
}

MgAccumulate() {
	global MgScore
	c := MgDetect()
	if (c >= 90)
		{
		MgScore := 6
		return true
		}
	if (c >= 55)
		MgScore := MgScore + 2
	else if (c >= 30)
		MgScore := MgScore + 1
	else
		MgScore := MgScore - 2
	if (MgScore < 0)
		MgScore := 0
	if (MgScore > 6)
		MgScore := 6
	return (MgScore >= 4)
}

BarByEdges() {
	global RunLeft, RunWidth, LineBarL, LineBarW, LastBarL, LastBarR, CaptureW, MgInPlay
	if (!MgInPlay)
		return false
	if (!LineScan())
		return false
	if (LineBarW < 8 or LineBarW > CaptureW * 0.92)
		return false
	RunLeft := LineBarL
	RunWidth := LineBarW
	LastBarL := LineBarL
	LastBarR := LineBarL + LineBarW - 1
	return true
}

BarSpanFill(lList, rList, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH
	if (y < 0 or y >= CaptureH or xTo <= xFrom)
		return 0
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	n := 0
	m := 0
	x := xFrom
	while (x <= xTo)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		n++
		if (ColorListHitPx(lList, px, tol) or ColorListHitPx(rList, px, tol))
			m++
		x += 3
		}
	return (n > 0) ? (m / n) : 0
}
