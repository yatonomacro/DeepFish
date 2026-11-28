
SwDarkTest() {
	global pCaptureBits, CaptureW, SwS, SwSB, SwFrTop, FishBarLeft, WindowWidth, SwZL
	y := SwFrTop - Round(12 * SwSB)
	if (y < 0)
		return false
	n := 0
	d := 0
	p := pCaptureBits + y * CaptureW * 4
	Loop 24
		{
		x := Round(WindowWidth * (0.225 + 0.55 * (A_Index - 0.5) / 24)) - Round(FishBarLeft)
		if (x < 0 or x >= CaptureW or SwInZone(x, 0))
			continue
		px := NumGet(p + x * 4, 0, "UInt")
		b := px & 0xFF
		g := (px >> 8) & 0xFF
		r := (px >> 16) & 0xFF
		mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
		n++
		if (mx < 50)
			d++
		}
	return (n >= (SwZL.Length() ? 8 : 12) and d >= 0.85 * n)
}

SwGradLearn() {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwCleanL, SwCleanW, SwGrad, SwGradOk, SwDarkR, SwDarkG, SwDarkB
	if (SwCleanL < 0 or SwCleanW < 20)
		return
	y := SwFrTop + Round(44 * SwSB)
	if (y >= CaptureH)
		return
	p := pCaptureBits + y * CaptureW * 4
	c := SwCleanL + SwCleanW / 2.0
	last := -1
	Loop 64
		{
		x := Round(SwCleanL + SwCleanW * (A_Index - 0.5) / 64)
		if (x < 0 or x >= CaptureW)
			continue
		if (Abs(x - c) <= 32 * SwSB)
			{
			if (last >= 0)
				{
				NumPut(NumGet(SwGrad, last * 3, "UChar"), SwGrad, (A_Index - 1) * 3, "UChar")
				NumPut(NumGet(SwGrad, last * 3 + 1, "UChar"), SwGrad, (A_Index - 1) * 3 + 1, "UChar")
				NumPut(NumGet(SwGrad, last * 3 + 2, "UChar"), SwGrad, (A_Index - 1) * 3 + 2, "UChar")
				}
			continue
			}
		px := NumGet(p + x * 4, 0, "UInt")
		NumPut(px & 0xFF, SwGrad, (A_Index - 1) * 3, "UChar")
		NumPut((px >> 8) & 0xFF, SwGrad, (A_Index - 1) * 3 + 1, "UChar")
		NumPut((px >> 16) & 0xFF, SwGrad, (A_Index - 1) * 3 + 2, "UChar")
		last := A_Index - 1
		}
	n := 0
	r := 0
	g := 0
	b := 0
	for i, x in [SwCleanL - Round(9 * SwSB), SwCleanL - Round(6 * SwSB), SwCleanL - Round(3 * SwSB), SwCleanL + Round(SwCleanW) + Round(3 * SwSB), SwCleanL + Round(SwCleanW) + Round(6 * SwSB), SwCleanL + Round(SwCleanW) + Round(9 * SwSB)]
		{
		if (x < 0 or x >= CaptureW)
			continue
		px := NumGet(p + x * 4, 0, "UInt")
		if ((px & 0xFF) >= 60 or ((px >> 8) & 0xFF) >= 60 or ((px >> 16) & 0xFF) >= 60)
			continue
		b += px & 0xFF
		g += (px >> 8) & 0xFF
		r += (px >> 16) & 0xFF
		n++
		}
	if (n >= 3)
		{
		SwDarkR := r // n
		SwDarkG := g // n
		SwDarkB := b // n
		}
	SwGradOk := true
	SwLog("gradient learned L=" . SwCleanL . " w=" . Round(SwCleanW) . " dark=" . SwDarkR . "," . SwDarkG . "," . SwDarkB)
}

SwSlotStrokes(k) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwPitch, FishBarLeft, SwPrmCore, SwPrmCoreI
	cx := Round(SwSlotX(k)) - Round(FishBarLeft)
	half := Round(0.45 * SwPitch)
	a := cx - half
	b := cx + half
	if (a < 0)
		a := 0
	if (b > CaptureW - 1)
		b := CaptureW - 1
	if (b - a < 8)
		return 0
	lo := Round(4 * SwSB)
	if (lo < 3)
		lo := 3
	hi := Round(20 * SwSB)
	gap := Round(2 * SwSB)
	if (gap < 2)
		gap := 2
	cnt := 0
	marg := (SwSB < 0.8) ? 80 : 120
	for i, dy in [20, 32, 44, 56, 68]
		{
		y := SwFrTop + Round(dy * SwSB)
		if (y < 0 or y >= CaptureH)
			continue
		p := pCaptureBits + y * CaptureW * 4
		rr := []
		SwRuns(p, a, b, SwPrmCore, SwPrmCoreI, 0, rr)
		for j, v in rr
			{
			ln := v[2] - v[1] + 1
			if (ln < lo or ln > hi)
				continue
			cl := 0
			x := v[1]
			while (x <= v[2])
				{
				cl += SwLum(p + x * 4)
				x++
				}
			cl := cl // ln
			thr := cl + marg
			if (thr > 640)
				thr := 640
			okl := false
			x := v[1] - gap
			while (x < v[1])
				{
				if (x >= a and SwLum(p + x * 4) >= thr)
					okl := true
				x++
				}
			okr := false
			x := v[2] + 1
			while (x <= v[2] + gap)
				{
				if (x <= b and SwLum(p + x * 4) >= thr)
					okr := true
				x++
				}
			if (okl and okr)
				cnt++
			}
		}
	return cnt
}

SwSlotWhite(k) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwPitch, FishBarLeft, SwPrmWh, SwPrmWhI
	cx := Round(SwSlotX(k)) - Round(FishBarLeft)
	half := Round(0.45 * SwPitch)
	a := cx - half
	b := cx + half
	if (a < 0)
		a := 0
	if (b > CaptureW - 1)
		b := CaptureW - 1
	cnt := 0
	for i, dy in [24, 44, 64]
		{
		y := SwFrTop + Round(dy * SwSB)
		if (y < 0 or y >= CaptureH)
			continue
		rr := []
		SwRuns(pCaptureBits + y * CaptureW * 4, a, b, SwPrmWh, SwPrmWhI, 0, rr)
		for j, v in rr
			{
			ln := v[2] - v[1] + 1
			if (ln >= 3 * SwSB and ln <= 40 * SwSB)
				cnt++
			}
		}
	return (cnt >= 2)
}
