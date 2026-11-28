

ColorListParse(s) {
	global ColorListCache, ColorListCacheN
	if (!IsObject(ColorListCache))
		{
		ColorListCache := {}
		ColorListCacheN := 0
		}
	if (ColorListCache.HasKey(s))
		return ColorListCache[s]
	if (ColorListCacheN > 96)
		{
		ColorListCache := {}
		ColorListCacheN := 0
		}
	o := {n: 0, r: [], g: [], b: []}
	Loop, Parse, s, `,;| , %A_Space%%A_Tab%
		{
		v := ColNorm(A_LoopField)
		if (v < 0)
			continue
		o.n := o.n + 1
		o.r.Push((v >> 16) & 0xFF)
		o.g.Push((v >> 8) & 0xFF)
		o.b.Push(v & 0xFF)
		}
	ColorListCache[s] := o
	ColorListCacheN := ColorListCacheN + 1
	return o
}

ColMain(s) {
	o := ColorListParse(s)
	if (o.n < 1)
		return 0
	return (o.r[1] << 16) | (o.g[1] << 8) | o.b[1]
}

ColCount(s) {
	o := ColorListParse(s)
	return o.n
}

ColorListHitPx(o, px, tol) {
	pb := px & 0xFF
	pg := (px >> 8) & 0xFF
	pr := (px >> 16) & 0xFF
	i := 1
	n := o.n
	while (i <= n)
		{
		if (Abs(pr - o.r[i]) <= tol and Abs(pg - o.g[i]) <= tol and Abs(pb - o.b[i]) <= tol)
			return true
		i++
		}
	return false
}

ColorListFirstX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	x := xFrom
	while (x <= xTo)
		{
		if (ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			return FishBarLeft + x
		x++
		}
	return -1
}

ColorListLastX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	x := xTo
	while (x >= xFrom)
		{
		if (ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			return FishBarLeft + x
		x--
		}
	return -1
}

ColorListLineX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	x := xFrom
	while (x <= xTo)
		{
		if (!ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			{
			x++
			continue
			}
		runStart := x
		while (x <= xTo and ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			x++
		runLen := x - runStart
		if (runLen <= 25)
			{
			cx := runStart + (runLen // 2)
			hits := 0
			Loop, 7
				{
				y2 := Floor(CaptureH * (A_Index*2 - 1) / 14)
				if (y2 >= CaptureH)
					y2 := CaptureH - 1
				if (ColorListHitPx(o, NumGet(pCaptureBits + 0, (y2*CaptureW*4) + (cx*4), "UInt"), tol))
					hits++
				}
			if (hits >= 5)
				return FishBarLeft + cx
			}
		}
	return -1
}

ColorListCenterX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	runStart := -1
	runEnd := -1
	x := xFrom
	while (x <= xTo)
		{
		if (ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			{
			if (runStart < 0)
				runStart := x
			runEnd := x
			}
		else if (runStart >= 0 and (x - runEnd) > 4)
			break
		x++
		}
	if (runStart < 0)
		return -1
	return FishBarLeft + ((runStart + runEnd) / 2)
}
