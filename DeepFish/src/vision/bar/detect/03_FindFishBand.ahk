
FindFishBand(xFrom, xTo, barKnown) {
	global CaptureW, CaptureH, FishBarLeft, RunLeft, RunWidth, LastFishX
	ys := []
	Loop, 7
		{
		ry := Floor(CaptureH * (A_Index*2 - 1) / 14)
		if (ry >= CaptureH)
			ry := CaptureH - 1
		ys.Push(ry)
		}
	off := Round(CaptureW * 0.025)
	if (off < 10)
		off := 10
	if (xFrom < off)
		xFrom := off
	if (xTo > CaptureW - off - 1)
		xTo := CaptureW - off - 1
	if (xFrom > xTo)
		return -1

	means := []
	sds := []
	x := xFrom - off
	while (x <= xTo + off)
		{
		ColStats(x, ys, m, sd)
		means[x] := m
		sds[x] := sd
		x++
		}

	bestC := -1
	bestScore := -1
	bandStart := -1
	x := xFrom
	while (x <= xTo + 1)
		{
		ok := false
		if (x <= xTo and sds[x] <= 25)
			{
			dl := means[x] - means[x-off]
			dr := means[x] - means[x+off]
			cmin := (Abs(dl) < Abs(dr)) ? Abs(dl) : Abs(dr)
			if (cmin >= 8 and ((dl > 0) = (dr > 0)))
				ok := true
			}
		if (ok)
			{
			if (bandStart < 0)
				bandStart := x
			}
		else if (bandStart >= 0)
			{
			w := x - bandStart
			if (w >= 5 and w <= 14)
				{
				c := Round(bandStart + w/2)
				dl := means[c] - means[c-off]
				dr := means[c] - means[c+off]
				peak := (Abs(dl) < Abs(dr)) ? Abs(dl) : Abs(dr)
				score := (LastFishX >= 0) ? (100000 - Abs((FishBarLeft + c) - LastFishX)) : peak
				if (score > bestScore)
					{
					bestScore := score
					bestC := c
					}
				}
			bandStart := -1
			}
		x++
		}
	if (bestC < 0)
		return -1
	return FishBarLeft + bestC
}

StripHasFishLine() {
	global CaptureW, CaptureH, BarScanRow
	off := Round(CaptureW * 0.025)
	if (off < 10)
		off := 10
	checkRows := []
	Loop, 5
		{
		ry := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (ry >= CaptureH)
			ry := CaptureH - 1
		checkRows.Push(ry)
		}
	xStart := off
	xEnd := CaptureW - off - 1
	x := xStart
	while (x <= xEnd)
		{
		if (IsDarkNotch(x, BarScanRow, off))
			{
			votes := 0
			for i, ry in checkRows
				{
				if (IsDarkNotch(x, ry, off))
					votes++
				}
			if (votes >= 3)
				return true
			}
		x++
		}
	return false
}

FindColorCenter(targetBGR, tol) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	Loop, 5
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		rowOffset := y * CaptureW * 4
		runStart := -1
		runEnd := -1
		x := 0
		while (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			if (Abs(r-tR) <= tol and Abs(g-tG) <= tol and Abs(b-tB) <= tol)
				{
				if (runStart < 0)
					runStart := x
				runEnd := x
				}
			else if (runStart >= 0 and (x - runEnd) > 4)
				break
			x++
			}
		if (runStart >= 0)
			return FishBarLeft + ((runStart + runEnd) / 2)
		}
	return -1
}
