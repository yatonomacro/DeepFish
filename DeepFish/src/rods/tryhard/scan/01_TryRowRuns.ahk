
TryRowRuns(p, ByRef prm, ByRef prmI, gap, rr) {
	global CaptureW
	x := 0
	n := 0
	s0 := -1
	e0 := -1
	while (x < CaptureW and n < 40)
		{
		s := PcFind(p + x * 4, CaptureW - x, 4, prm)
		if (s < 0)
			break
		s += x
		e := PcFind(p + (s + 1) * 4, CaptureW - s - 1, 4, prmI)
		e := (e < 0) ? CaptureW - 1 : s + e
		n++
		if (s0 >= 0 and s - e0 - 1 <= gap)
			e0 := e
		else
			{
			if (s0 >= 0)
				rr.Push([s0, e0])
			s0 := s
			e0 := e
			}
		x := e + 1
		}
	if (s0 >= 0)
		rr.Push([s0, e0])
}

TryTrackAt(x) {
	global pCaptureBits, CaptureW, CaptureH
	if (x < 0 or x >= CaptureW)
		return false
	tkN := 0
	for tkI, tkY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		tkPx := NumGet(pCaptureBits + (tkY * CaptureW + x) * 4, 0, "UInt")
		tkB := tkPx & 0xFF
		tkG := (tkPx >> 8) & 0xFF
		tkR := (tkPx >> 16) & 0xFF
		if (tkR + 16 >= tkB and tkR < 70 and tkB < 70 and (tkG < 40 or (tkG < 48 and tkR >= tkG)))
			tkN++
		}
	return (tkN >= 2)
}

TryTrackPx(px) {
	tpB := px & 0xFF
	tpG := (px >> 8) & 0xFF
	tpR := (px >> 16) & 0xFF
	return (tpR + 16 >= tpB and tpR < 70 and tpB < 70 and tpG >= 18 and (tpG < 40 or (tpG < 48 and tpR >= tpG)))
}

TryGapBright(p, a, b) {
	global CaptureW
	if (a > b or b - a + 1 > CaptureW * 0.06)
		return false
	gbN := b - a + 1
	gbHi := 0
	while (a <= b)
		{
		if (((NumGet(p + a * 4, 0, "UInt") >> 16) & 0xFF) >= 140)
			gbHi++
		a++
		}
	return (gbHi = gbN or (gbN <= CaptureW * 0.03 and gbHi >= 2 and gbHi * 5 >= gbN))
}
