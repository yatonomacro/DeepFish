
RodTol(v) {
	if v is not number
		return 20
	v := Round(v)
	if (v < 0)
		return 0
	if (v > 255)
		return 255
	return v
}

RodCap(o, k, other, t) {
	i := 1
	while (i <= other.n and i <= 9)
		{
		d := Abs(o.r[k] - other.r[i])
		dg := Abs(o.g[k] - other.g[i])
		db := Abs(o.b[k] - other.b[i])
		if (dg > d)
			d := dg
		if (db > d)
			d := db
		c := (d = 0) ? -1 : (d - 1) // 2
		if (c < t)
			t := c
		i++
		}
	return t
}

PcPrmAt(a, r, g, b, tol, mode) {
	NumPut(b, a + 0, 0, "Int")
	NumPut(g, a + 0, 4, "Int")
	NumPut(r, a + 0, 8, "Int")
	NumPut(tol, a + 0, 12, "Int")
	NumPut(mode, a + 0, 16, "Int")
	NumPut(0, a + 0, 20, "Int")
	NumPut(b, a + 0, 24, "Int")
	NumPut(g, a + 0, 28, "Int")
	NumPut(r, a + 0, 32, "Int")
	NumPut(tol, a + 0, 36, "Int")
	NumPut(mode, a + 0, 40, "Int")
	NumPut(1, a + 0, 44, "Int")
}

PcFindAt(p, n, stride, a) {
	if (n <= 0)
		return -1
	pFn := PcFindPixFn()
	if (pFn)
		return DllCall(pFn, "Ptr", p, "Int", n, "Int", stride, "Ptr", a, "Int")
	return PcFindPixAhk(p, n, stride, NumGet(a + 0, 0, "Int"), NumGet(a + 0, 4, "Int"), NumGet(a + 0, 8, "Int"), NumGet(a + 0, 12, "Int"), NumGet(a + 0, 16, "Int"), NumGet(a + 0, 20, "Int"))
}

TryRowRunsAt(p, a, gap, rr) {
	global CaptureW
	x := 0
	n := 0
	s0 := -1
	e0 := -1
	while (x < CaptureW and n < 40)
		{
		s := PcFindAt(p + x * 4, CaptureW - x, 4, a)
		if (s < 0)
			break
		s += x
		e := PcFindAt(p + (s + 1) * 4, CaptureW - s - 1, 4, a + 24)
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

TryRunsMerge(rr, gap) {
	j := 2
	while (j <= rr.Length())
		{
		v := rr[j]
		k := j - 1
		while (k >= 1 and rr[k][1] > v[1])
			{
			rr[k + 1] := rr[k]
			k--
			}
		rr[k + 1] := v
		j++
		}
	out := []
	for i, v in rr
		{
		n := out.Length()
		if (n and v[1] - out[n][2] - 1 <= gap)
			{
			if (v[2] > out[n][2])
				out[n][2] := v[2]
			}
		else
			out.Push([v[1], v[2]])
		}
	if (rr.Length())
		rr.RemoveAt(1, rr.Length())
	for i, v in out
		rr.Push(v)
}

TryFishLineAt(c, k) {
	global pCaptureBits, CaptureW, CaptureH
	if (c < 0 or c >= CaptureW)
		return false
	n := 0
	for i, y in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		p := pCaptureBits + y * CaptureW * 4
		v := NumGet(p + c * 4, 0, "UInt")
		a := (c - k >= 0) ? NumGet(p + (c - k) * 4, 0, "UInt") : -1
		b := (c + k < CaptureW) ? NumGet(p + (c + k) * 4, 0, "UInt") : -1
		if (a < 0)
			a := b
		if (b < 0)
			b := a
		if (a < 0)
			continue
		d := 0
		for j, sh in [0, 8, 16]
			{
			e := Abs(((v >> sh) & 0xFF) - ((((a >> sh) & 0xFF) + ((b >> sh) & 0xFF)) / 2))
			if (e > d)
				d := e
			}
		if (d >= 8)
			n++
		}
	return (n >= 2)
}

TryTrackAtX(x) {
	global pCaptureBits, CaptureW, CaptureH, TryhardTrackColors, TryhardTrackTol
	if (x < 0 or x >= CaptureW)
		return false
	tkL := ColorListParse(TryhardTrackColors)
	tkT := RodTol(TryhardTrackTol)
	tkN := 0
	for tkI, tkY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		tkPx := NumGet(pCaptureBits + (tkY * CaptureW + x) * 4, 0, "UInt")
		tkB := tkPx & 0xFF
		tkG := (tkPx >> 8) & 0xFF
		tkR := (tkPx >> 16) & 0xFF
		if ((tkR + 16 >= tkB and tkR < 70 and tkB < 70 and (tkG < 40 or (tkG < 48 and tkR >= tkG))) or ColorListHitPx(tkL, tkPx, tkT))
			tkN++
		}
	return (tkN >= 2)
}
