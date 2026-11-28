
FairyLwPush(w) {
	global FairyLws, FairyLw, FairyLwKeep
	if (!IsObject(FairyLws))
		FairyLws := []
	FairyLws.Push(w)
	if (FairyLws.Length() > 9)
		FairyLws.RemoveAt(1)
	n := FairyLws.Length()
	if (n < 3)
		return
	s := []
	for i, v in FairyLws
		{
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		}
	FairyLw := s[(n + 1) // 2]
	FairyLwKeep := FairyLw
}

FairyCrossAt(c, sc) {
	global pCaptureBits, CaptureW, CaptureH
	hw := Round(32 * sc)
	st := Round(2 * sc) < 1 ? 1 : Round(2 * sc)
	x0 := Round(c) - hw, x1 := Round(c) + hw
	x0 := x0 < 0 ? 0 : x0
	x1 := x1 > CaptureW - 1 ? CaptureW - 1 : x1
	if (x1 - x0 < 4)
		return false
	ys := []
	for i, f in [0.35, 0.5, 0.65, 0.8]
		{
		y := Round(f * CaptureH)
		ys.Push(y > CaptureH - 1 ? CaptureH - 1 : y)
		}
	n := 0, sx := 0
	x := x0
	while (x <= x1)
		{
		k := 0
		for i, y in ys
			{
			v := NumGet(pCaptureBits + (y * CaptureW + x) * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
			if (g - b >= 6 and r - b >= 6 and Abs(r - g) <= 10 and r <= 64 and g <= 64 and b * 10 <= r * 6 and b * 10 <= g * 7)
				k++
			}
		if (k >= 3)
			n += st, sx += x * st
		x += st
		}
	return (n >= 12 * sc and Abs(sx / n - c) <= 14 * sc)
}

FairyPick(e, sw, pc, sc, ByRef lo, ByRef hi) {
	global CaptureW
	lo := -1, hi := -1
	m := e.Length()
	if (m < 2 or sw <= 0)
		return 0
	cs := []
	a := 1
	while (a < m)
		{
		b := a + 1
		while (b <= m)
			{
			w := e[b] - e[a]
			if (w >= CaptureW * 0.25 and w <= CaptureW * 0.88)
				{
				d := Abs(w - sw)
				s := (d <= sw * 0.04 + 3 ? 0 : 1000) + d + (pc >= 0 ? Abs((e[a] + e[b]) / 2.0 - pc) : 0)
				j := cs.Length()
				while (j >= 1 and cs[j][1] > s)
					j--
				cs.InsertAt(j + 1, [s, e[a], e[b], d])
				}
			b++
			}
		a++
		}
	fl := -1, fh := -1
	for i, cd in cs
		{
		if (i > 12)
			break
		if (cd[4] > sw * 0.35 + 3)
			continue
		if (fl < 0 and cd[1] < 1000)
			fl := cd[2], fh := cd[3]
		if (FairyCrossAt((cd[2] + cd[3]) / 2.0 + 13 * sc, sc))
			{
			lo := cd[2], hi := cd[3]
			return 3
			}
		}
	if (fl >= 0)
		{
		lo := fl, hi := fh
		return 2
		}
	if (pc >= 0)
		return 0
	for i, x in e
		{
		if (x + sw > CaptureW - 3 and FairyCrossAt(x + sw / 2.0 + 13 * sc, sc))
			{
			lo := x, hi := x + Round(sw)
			return 1
			}
		if (x - sw < 2 and FairyCrossAt(x - sw / 2.0 + 13 * sc, sc))
			{
			lo := x - Round(sw), hi := x
			return 1
			}
		}
	return 0
}
