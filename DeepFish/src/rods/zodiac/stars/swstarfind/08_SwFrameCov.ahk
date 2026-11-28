
SwFrameCov(y, xa, xb) {
	global pCaptureBits, CaptureW, CaptureH, SwPrmFr, SwPrmFrI, SwXBar, SwXBarN
	if (y < 0 or y >= CaptureH)
		return 0
	rr := []
	SwRuns(pCaptureBits + y * CaptureW * 4, xa, xb, SwPrmFr, SwPrmFrI, 3, rr)
	if (SwXBarN)
		SwRunsX(pCaptureBits + y * CaptureW * 4, xa, xb, &SwXBar, SwXBarN, 3, rr)
	c := 0
	for i, v in rr
		c += v[2] - v[1] + 1
	return c
}

SwFrameBot(ft, ByRef t0, ByRef t1, ByRef r0, ByRef r1) {
	global CaptureW, CaptureH, SwS, SwSX, SwSB, FishBarLeft, WindowWidth
	t0 := -1
	t1 := -1
	r0 := -1
	r1 := -1
	xa := Round(WindowWidth * 0.225) - Round(FishBarLeft)
	xb := Round(WindowWidth * 0.775) - Round(FishBarLeft)
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	thin := Round(8 * ((SwSB > SwSX) ? SwSB : SwSX))
	if (thin < 3)
		thin := 3
	tc := []
	ct := 0
	Loop % thin + 1
		{
		c := SwFrameCov(ft + A_Index - 1, xa, xb)
		tc.Push(c)
		if (c > ct)
			ct := c
		}
	if (ct < 0.08 * WindowWidth)
		return
	u0 := 0
	while (u0 <= thin and tc[u0 + 1] < 0.6 * ct)
		u0++
	u1 := u0
	while (u1 + 1 <= thin and tc[u1 + 2] >= 0.6 * ct)
		u1++
	ya := ft + Round(60 * ((SwS < SwSX) ? SwS : SwSX))
	yz := ft + Round(110 * ((SwS > SwSX) ? SwS : SwSX))
	if (ya < 0)
		ya := 0
	if (yz > CaptureH - 1)
		yz := CaptureH - 1
	best := 0
	q0 := -1
	q1 := -1
	s0 := -1
	pk := 0
	y := ya
	while (y <= yz + 1)
		{
		c := (y <= yz) ? SwFrameCov(y, xa, xb) : 0
		if (y <= yz and c >= 0.6 * ct)
			{
			if (s0 < 0)
				{
				s0 := y
				pk := 0
				}
			if (c > pk)
				pk := c
			}
		else if (s0 >= 0)
			{
			if (y <= yz and y - s0 <= thin and pk > best)
				{
				best := pk
				q0 := s0 - ft
				q1 := y - 1 - ft
				}
			s0 := -1
			}
		y++
		}
	if (q0 < 0)
		return
	t0 := u0
	t1 := u1
	r0 := q0
	r1 := q1
}

SwCleanFrame(ra, rb, yt, yb, ByRef cl, ByRef cw, now) {
	global pCaptureBits, CaptureW, SwS, SwSB, SwPhase, WindowWidth, SwPrmFr, SwWMeas, SwPostT, SwPitch
	cl := -1
	cw := 0
	if (!ra.Length() or !rb.Length())
		return false
	mn := 6 * SwSB
	a1 := -1
	b1 := -1
	for i, v in ra
		{
		if (v[2] - v[1] + 1 >= mn)
			{
			if (a1 < 0)
				a1 := v[1]
			b1 := v[2]
			}
		}
	a2 := -1
	b2 := -1
	for i, v in rb
		{
		if (v[2] - v[1] + 1 >= mn)
			{
			if (a2 < 0)
				a2 := v[1]
			b2 := v[2]
			}
		}
	if (a1 < 0 or a2 < 0)
		return false
	agree := 6 * SwSB
	if (SwWMeas or (SwPostT and now - SwPostT < 1.0))
		agree := 10 * SwSB
	if (Abs(a1 - a2) > agree or Abs(b1 - b2) > agree)
		return false
	w1 := b1 - a1 + 1
	if (w1 < 0.08 * WindowWidth or w1 > 0.5 * WindowWidth)
		return false
	m := Round(0.2 * SwPitch)
	if (SwInZone(a1, m) or SwInZone(b1, m) or SwInZone(a2, m) or SwInZone(b2, m))
		return false
	e1 := SwZoneLen(a1, b1)
	e2 := SwZoneLen(a2, b2)
	c1 := SwCover(ra, a1, b1)
	c2 := SwCover(rb, a2, b2)
	w2 := b2 - a2 + 1
	if ((c1 < 0.85 * w1 or c2 < 0.85 * w2) and (e1 > 0.7 * w1 or 0.15 * c1 + 0.85 * SwCoverX(ra, a1, b1) < 0.85 * (w1 - e1) or 0.15 * c2 + 0.85 * SwCoverX(rb, a2, b2) < 0.85 * (w2 - e2)))
		return false
	if (SwPhase and SwDarkTest())
		{
		g3 := Round(3 * SwSB)
		g9 := Round(9 * SwSB)
		for i, y in [yt, yb]
			{
			p := pCaptureBits + y * CaptureW * 4
			x := a1 - g9
			while (x <= a1 - g3)
				{
				if (x < 0 or SwLum(p + x * 4) >= 240)
					return false
				x++
				}
			x := b1 + g3
			while (x <= b1 + g9)
				{
				if (x >= CaptureW or SwLum(p + x * 4) >= 240)
					return false
				x++
				}
			}
		}
	cl := (a1 + a2) // 2
	cw := ((b1 - a1 + 1) + (b2 - a2 + 1)) / 2.0
	return true
}

SwFrameLearn(yt, cl, cw) {
	global pCaptureBits, CaptureW, SwFrLearned, SwFrR, SwFrG, SwFrB, SwPrmFr
	p := pCaptureBits + yt * CaptureW * 4
	n := 0
	r := 0
	g := 0
	b := 0
	Loop 32
		{
		x := Round(cl + cw * (A_Index - 0.5) / 32)
		if (x < 0 or x >= CaptureW)
			continue
		if (PcFind(p + x * 4, 1, 4, SwPrmFr) != 0)
			continue
		px := NumGet(p + x * 4, 0, "UInt")
		b += px & 0xFF
		g += (px >> 8) & 0xFF
		r += (px >> 16) & 0xFF
		n++
		}
	if (n < 12)
		return
	SwFrR := r // n
	SwFrG := g // n
	SwFrB := b // n
	SwSetFrame(SwFrR, SwFrG, SwFrB)
	SwFrLearned := true
	SwLog("frame " . SwFrR . "," . SwFrG . "," . SwFrB . " n=" . n)
}
