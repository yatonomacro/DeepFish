
SwFit(ra, rb, yt, yb, w, ByRef L) {
	global pCaptureBits, CaptureW, SwS, SwSB, SwLastL, WindowWidth, SwPrmBk, SwPrmBkI
	L := -1
	cands := []
	for i, rr in [ra, rb]
		{
		for j, v in rr
			{
			if (v[2] - v[1] + 1 < 6 * SwSB)
				continue
			cands.Push(v[1])
			cands.Push(v[2] - w + 1)
			}
		}
	if (!cands.Length())
		return false
	ka := []
	kb := []
	xa := 0
	xb := CaptureW - 1
	SwRuns(pCaptureBits + yt * CaptureW * 4, xa, xb, SwPrmBk, SwPrmBkI, 0, ka)
	SwRuns(pCaptureBits + yb * CaptureW * 4, xa, xb, SwPrmBk, SwPrmBkI, 0, kb)
	d := Round(0.04 * w)
	if (d < 4)
		d := 4
	lim := Round(0.1 * WindowWidth)
	best := -999999
	bestIn := 0
	bestEx := 0
	for i, c in cands
		{
		if (SwLastL >= 0 and Abs(c - SwLastL) > lim)
			continue
		inside := SwCoverX(ra, c, c + w - 1) + SwCoverX(rb, c, c + w - 1)
		ex := SwZoneLen(c, c + w - 1)
		outside := SwCoverX(ra, c - d, c - 1) + SwCoverX(ra, c + w, c + w + d - 1) + SwCoverX(rb, c - d, c - 1) + SwCoverX(rb, c + w, c + w + d - 1)
		dark := SwCover(ka, c, c + w - 1) + SwCover(kb, c, c + w - 1)
		sc := inside - outside - 5 * dark
		if (SwLastL >= 0)
			sc -= Abs(c - SwLastL) * 0.25
		if (sc > best)
			{
			best := sc
			L := c
			bestIn := inside
			bestEx := ex
			}
		}
	pl := (L < 0) ? 0 : SwCover(ra, L, L + w - 1) + SwCover(rb, L, L + w - 1)
	if (L < 0 or ((bestEx > 0.7 * w or 0.3 * pl + 0.7 * bestIn < 1.4 * (w - bestEx)) and pl < 1.4 * w))
		{
		L := -1
		return false
		}
	return true
}

SwPianoFind(xa, xb) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwPrmBk, SwPrmBkI
	yb := SwFrTop + Round(21 * SwSB)
	yu := SwFrTop + Round(13 * SwSB)
	if (yb >= CaptureH or yu < 0)
		return -1
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	rr := []
	SwRuns(pCaptureBits + yb * CaptureW * 4, xa, xb, SwPrmBk, SwPrmBkI, 0, rr)
	pu := pCaptureBits + yu * CaptureW * 4
	for i, v in rr
		{
		ln := v[2] - v[1] + 1
		if (ln < 40 * SwSB or ln > 62 * SwSB)
			continue
		bright := 0
		x := v[1]
		while (x <= v[2])
			{
			if (SwLum(pu + x * 4) >= 320)
				bright++
			x++
			}
		if (bright < 0.6 * ln)
			continue
		return (v[1] + v[2]) / 2.0
		}
	return -1
}

SwPianoCheck() {
	global SwBarL, SwBarW, SwPiano, SwPianoDis, SwWRing, SwW, FishBarLeft, WindowWidth, SwLastL, SwLastC
	SwPiano := -1
	xa := SwBarL - Round(FishBarLeft)
	pc := SwPianoFind(xa, xa + SwBarW - 1)
	if (pc < 0)
		return
	SwPiano := Round(FishBarLeft) + pc
	c := SwBarL + SwBarW / 2.0
	if (Abs(c - SwPiano) > 0.015 * WindowWidth)
		{
		SwPianoDis++
		if (SwPianoDis >= 3)
			{
			SwLog("piano disagrees " . Round(c) . " vs " . Round(SwPiano) . " w=" . Round(SwW))
			SwWRing := []
			SwBarL := Round(SwPiano - SwBarW / 2.0)
			SwLastL := SwBarL - Round(FishBarLeft)
			SwLastC := SwBarL + SwBarW / 2.0
			SwPianoDis := 0
			}
		}
	else
		SwPianoDis := 0
}

SwFishScan(now) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwFishX, SwFishAt, SwFishLast, FishBarLeft, WindowWidth, SwPrmCap, SwPrmCapI, SwPrmHd, SwPrmHdI, SwFishHeld
	global SwFrMiss, SwFound, SwBarL, SwBarW
	global SwXCap, SwXCapN, SwXHd, SwXHdN
	SwFishX := -1
	yc := SwFrTop - Round(5 * SwSB)
	yh := SwFrTop - Round(41 * SwSB)
	if (yh < 0 or yc >= CaptureH)
		return
	xa := Round(WindowWidth * 0.225) - Round(FishBarLeft)
	xb := Round(WindowWidth * 0.775) - Round(FishBarLeft)
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	rc := []
	rh := []
	SwRuns(pCaptureBits + yc * CaptureW * 4, xa, xb, SwPrmCap, SwPrmCapI, 0, rc)
	if (SwXCapN)
		SwRunsX(pCaptureBits + yc * CaptureW * 4, xa, xb, &SwXCap, SwXCapN, 0, rc)
	SwRuns(pCaptureBits + yh * CaptureW * 4, xa, xb, SwPrmHd, SwPrmHdI, 0, rh)
	if (SwXHdN)
		SwRunsX(pCaptureBits + yh * CaptureW * 4, xa, xb, &SwXHd, SwXHdN, 0, rh)
	caps := []
	for i, v in rc
		{
		ln := v[2] - v[1] + 1
		if (ln >= Floor(6 * SwSB) and ln <= Round(20 * SwSB))
			caps.Push((v[1] + v[2]) / 2.0)
		}
	heads := []
	for i, v in rh
		{
		ln := v[2] - v[1] + 1
		if (ln >= Floor(16 * SwSB) and ln <= Round(38 * SwSB))
			heads.Push((v[1] + v[2]) / 2.0)
		}
	fx := -1
	for i, c in caps
		{
		for j, h in heads
			{
			if (c - h >= -3 * SwSB and c - h <= 16 * SwSB)
				{
				fx := c
				break
				}
			}
		if (fx >= 0)
			break
		}
	if (fx < 0 and caps.Length() = 1)
		fx := caps[1]
	if (fx < 0 and heads.Length() = 1 and SwFishLast >= 0 and now - SwFishAt < 0.2)
		{
		h := heads[1] + 7.5 * SwSB
		if (Abs(Round(FishBarLeft) + h - SwFishLast) <= 0.05 * WindowWidth)
			fx := h
		}
	if (fx < 0)
		{
		held := (SwFishLast >= 0 and now - SwFishAt < 0.6 and SwFrMiss = 0 and SwFound and SwFishLast >= SwBarL + 0.15 * SwBarW
			and SwFishLast <= SwBarL + 0.85 * SwBarW and SwGlowNear(SwFishLast - Round(FishBarLeft), 1.1, 0.7, now))
		if (held)
			{
			SwFishX := SwFishLast
			if (!SwFishHeld)
				SwLog("fish held at " . Round(SwFishLast))
			}
		SwFishHeld := held
		return
		}
	SwFishHeld := false
	SwFishX := Round(FishBarLeft) + fx
	SwFishLast := SwFishX
	SwFishAt := now
}
