
RodLut(ByRef lr, ByRef lg, ByRef lb, bar, barTol, fish, fishTol, trk, trkTol) {
	lr := []
	lg := []
	lb := []
	v := 0
	while (v < 256)
		{
		lr[v] := 0
		lg[v] := 0
		lb[v] := 0
		v++
		}
	oB := ColorListParse(bar)
	oF := ColorListParse(fish)
	oT := ColorListParse(trk)
	for li, lst in [[oB, RodTol(barTol), 0, oF, oT], [oF, RodTol(fishTol), 9, oT, oT], [oT, RodTol(trkTol), 18, oF, oF]]
		{
		o := lst[1]
		sh := lst[3]
		k := 1
		while (k <= o.n and k <= 9)
			{
			t := RodCap(o, k, lst[5], RodCap(o, k, lst[4], lst[2]))
			bit := 1 << (sh + k - 1)
			v := 0
			while (v < 256)
				{
				if (Abs(v - o.r[k]) <= t)
					lr[v] := lr[v] | bit
				if (Abs(v - o.g[k]) <= t)
					lg[v] := lg[v] | bit
				if (Abs(v - o.b[k]) <= t)
					lb[v] := lb[v] | bit
				v++
				}
			k++
			}
		}
}


BarLiveOk(px, po, tol, prev) {
	if (po < 0)
		return prev
	if (Abs(((px >> 16) & 0xFF) - ((po >> 16) & 0xFF)) <= tol and Abs(((px >> 8) & 0xFF) - ((po >> 8) & 0xFF)) <= tol and Abs((px & 0xFF) - (po & 0xFF)) <= tol)
		return -1
	return px
}

BarOneColor(px) {
	o := {n: 1, r: [(px >> 16) & 0xFF], g: [(px >> 8) & 0xFF], b: [px & 0xFF]}
	return o
}

BarPixAt(x, y) {
	global pCaptureBits, CaptureW, CaptureH
	if (x < 0 or x >= CaptureW or y < 0 or y >= CaptureH)
		return -1
	return NumGet(pCaptureBits + 0, (y*CaptureW*4) + (x*4), "UInt") & 0xFFFFFF
}

BarByTrackContrast(row, ByRef bl, ByRef bw) {
	global CaptureH, FishBarLeft
	bl := -1
	bw := 0
	if (!TrackRunAt(row, s0, e0))
		return false
	w0 := e0 - s0 + 1
	slack := Round(w0 * 0.06)
	if (slack < 6)
		slack := 6
	dy := Round(CaptureH * 0.15)
	if (dy < 2)
		dy := 2
	for i, sgn in [-1, 1]
		{
		ry := row + (sgn * dy)
		if (ry < 1)
			ry := 1
		if (ry > CaptureH - 2)
			ry := CaptureH - 2
		if (ry = row)
			continue
		if (!TrackRunAt(ry, s1, e1) or Abs(s1 - s0) > slack or Abs(e1 - e0) > slack)
			return false
		}
	bl := FishBarLeft + s0
	bw := w0
	return true
}

TrackRunAt(row, ByRef rs, ByRef re) {
	global pCaptureBits, CaptureW, CaptureH
	rs := -1
	re := -1
	if (row < 0 or row >= CaptureH or CaptureW < 40)
		return false
	rowOff := row * CaptureW * 4
	VarSetCapacity(tcHist, 64 * 4, 0)
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		v := ((((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3) // 4)
		NumPut(NumGet(tcHist, v*4, "UInt") + 1, tcHist, v*4, "UInt")
		x++
		}
	half := CaptureW // 2
	acc := 0
	med := 0
	b := 0
	while (b < 64)
		{
		acc += NumGet(tcHist, b*4, "UInt")
		if (acc >= half)
			{
			med := (b * 4) + 2
			break
			}
		b++
		}
	thr := med * 2
	if (thr < med + 15)
		thr := med + 15
	bestLen := 0
	bestS := -1
	runS := -1
	runE := -1
	x := 0
	while (x <= CaptureW)
		{
		on := false
		if (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
			on := ((((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3) > thr)
			}
		if (on)
			{
			if (runS < 0)
				runS := x
			runE := x
			}
		else if (runS >= 0 and ((x - runE) > 20 or x = CaptureW))
			{
			if ((runE - runS + 1) > bestLen)
				{
				bestLen := runE - runS + 1
				bestS := runS
				}
			runS := -1
			}
		x++
		}
	if (bestS < 0 or bestLen < 40)
		return false
	rs := bestS
	re := bestS + bestLen - 1
	return true
}

BarEndInside(row, x, dir) {
	global pCaptureBits, CaptureW, CaptureH
	if (row < 0 or row >= CaptureH)
		return false
	xo := x + (dir * 10)
	xi := x - (dir * 18)
	if (xo < 0 or xo >= CaptureW or xi < 0 or xi >= CaptureW)
		return false
	rowOffset := row * CaptureW * 4
	po := NumGet(pCaptureBits + 0, rowOffset + (xo*4), "UInt")
	pi := NumGet(pCaptureBits + 0, rowOffset + (xi*4), "UInt")
	if (Abs(((po >> 16) & 0xFF) - ((pi >> 16) & 0xFF)) > 40)
		return false
	if (Abs(((po >> 8) & 0xFF) - ((pi >> 8) & 0xFF)) > 40)
		return false
	if (Abs((po & 0xFF) - (pi & 0xFF)) > 40)
		return false
	return true
}

BarColRef() {
	global BarColRing
	if (!IsObject(BarColRing) or BarColRing.MaxIndex() < 3)
		return 0
	return MedianOf(BarColRing)
}
