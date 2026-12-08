
SwNow() {
	global QpcFreq
	DllCall("QueryPerformanceCounter", "Int64*", t)
	return t / QpcFreq
}

SwLum(p) {
	px := NumGet(p + 0, 0, "UInt")
	return ((px >> 16) & 0xFF) + 2 * ((px >> 8) & 0xFF) + (px & 0xFF)
}

SwMedian(arr) {
	n := arr.Length()
	if (n < 1)
		return 0
	a := []
	for i, v in arr
		a.Push(v)
	j := 2
	while (j <= n)
		{
		v := a[j]
		k := j - 1
		while (k >= 1 and a[k] > v)
			{
			a[k + 1] := a[k]
			k--
			}
		a[k + 1] := v
		j++
		}
	return (Mod(n, 2) = 1) ? a[(n + 1) // 2] : (a[n // 2] + a[n // 2 + 1]) / 2
}

SwRuns(p, x0, x1, ByRef prm, ByRef prmI, gap, rr) {
	x := x0
	s0 := -1
	e0 := -1
	n := 0
	while (x <= x1 and n < 60)
		{
		i := PcFind(p + x * 4, x1 - x + 1, 4, prm)
		if (i < 0)
			break
		s := x + i
		j := PcFind(p + (s + 1) * 4, x1 - s, 4, prmI)
		e := (j < 0) ? x1 : s + j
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

SwCover(rr, a, b) {
	t := 0
	for i, v in rr
		{
		lo := (v[1] > a) ? v[1] : a
		hi := (v[2] < b) ? v[2] : b
		if (hi >= lo)
			t += hi - lo + 1
		}
	return t
}

SwGlowAdd(x, now) {
	global SwGlowX, SwGlowT
	if (!IsObject(SwGlowX))
		{
		SwGlowX := []
		SwGlowT := []
		}
	SwGlowX.Push(x)
	SwGlowT.Push(now)
	while (SwGlowX.Length() > 8)
		{
		SwGlowX.RemoveAt(1)
		SwGlowT.RemoveAt(1)
		}
}

SwGlowZones(now) {
	global SwGlowX, SwGlowT, SwZL, SwZH, SwPitch
	SwZL := []
	SwZH := []
	if (!IsObject(SwGlowX))
		return 0
	lo := []
	hi := []
	Loop % SwGlowX.Length()
		{
		a := now - SwGlowT[A_Index]
		h := (a < 0.55) ? 1.4 : ((a < 0.7) ? 1.0 : ((a < 0.85) ? 0.5 : 0))
		if (a < 0 or h <= 0)
			continue
		r := Round(h * SwPitch)
		l := SwGlowX[A_Index] - r
		j := lo.Length() + 1
		while (j > 1 and lo[j - 1] > l)
			j--
		lo.InsertAt(j, l)
		hi.InsertAt(j, SwGlowX[A_Index] + r)
		}
	Loop % lo.Length()
		{
		n := SwZL.Length()
		if (n and lo[A_Index] <= SwZH[n] + 1)
			{
			if (hi[A_Index] > SwZH[n])
				SwZH[n] := hi[A_Index]
			}
		else
			{
			SwZL.Push(lo[A_Index])
			SwZH.Push(hi[A_Index])
			}
		}
	return SwZL.Length()
}

SwGlowNear(x, h, amax, now) {
	global SwGlowX, SwGlowT, SwPitch
	if (!IsObject(SwGlowX))
		return false
	Loop % SwGlowX.Length()
		{
		a := now - SwGlowT[A_Index]
		if (a >= 0 and a < amax and Abs(SwGlowX[A_Index] - x) <= h * SwPitch)
			return true
		}
	return false
}

SwCoverX(rr, a, b) {
	global SwZL, SwZH
	c := SwCover(rr, a, b)
	Loop % SwZL.Length()
		{
		l := (SwZL[A_Index] > a) ? SwZL[A_Index] : a
		h := (SwZH[A_Index] < b) ? SwZH[A_Index] : b
		if (h >= l)
			c := c - SwCover(rr, l, h)
		}
	return c
}

SwZoneLen(a, b) {
	global SwZL, SwZH
	n := 0
	Loop % SwZL.Length()
		{
		l := (SwZL[A_Index] > a) ? SwZL[A_Index] : a
		h := (SwZH[A_Index] < b) ? SwZH[A_Index] : b
		if (h >= l)
			n := n + h - l + 1
		}
	return n
}

SwInZone(x, m) {
	global SwZL, SwZH
	Loop % SwZL.Length()
		{
		if (x >= SwZL[A_Index] - m and x <= SwZH[A_Index] + m)
			return true
		}
	return false
}
