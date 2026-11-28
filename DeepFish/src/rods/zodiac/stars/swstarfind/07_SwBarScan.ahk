
SwBarScan(now) {
	global SwFrStillRef, SwFrStillT, SwFoundT, SwBarHold, SwLitRawT
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwPrmFr, SwPrmFrI, SwFrTop, SwFrMiss, SwLastC, SwLastL, SwW, SwWSign, SwWRing, SwFound, SwBarL, SwBarW
	global SwPhase, FishBarLeft, FishBarTop, WindowWidth, WindowHeight, SwFrLearned, SwPiano, SwPianoDis, SwCleanL, SwCleanW, SwFrRef, SwFrRefT, SwFrMoveT
	global SwXBar, SwXBarN, SwWMeas, SwMeasN, SwMeasT, SwSM, SwSB, SwFrH, SwFrHC, SwFrT, SwFrTC, SwFrHT, SwFrBad, SwFrOk
	global SwCacheW, SwCacheH, SwCacheSB, SwCacheFrH, SwCacheFrT
	SwGlowZones(now)
	ft := SwFrameTop()
	nom := Round(1208 * SwS) - Round(FishBarTop)
	if (ft >= 0 and ft >= nom - Round(0.01 * WindowHeight) and ft <= nom + Round(0.06 * WindowHeight))
		{
		if (now - SwFrRefT >= 0.2)
			{
			if (SwFrRef >= 0 and Abs(ft - SwFrRef) > 5 * SwSB)
				{
				SwFrMoveT := now
				SwLog("frame top moved " . SwFrRef . "->" . ft)
				}
			SwFrRef := ft
			SwFrRefT := now
			}
		SwFrTop := ft
		SwFrMiss := 0
		if (SwFrStillRef < 0 or Abs(ft - SwFrStillRef) > 3 * SwSB)
			{
			SwFrStillRef := ft
			SwFrStillT := now
			}
		}
	else
		SwFrMiss++
	SwFound := false
	SwBarHold := false
	SwCleanL := -1
	SwCleanW := 0
	if (SwFrMiss > 6)
		{
		SwLastL := -1
		SwLastC := -1
		return
		}
	if (SwFrBad >= 3 and SwFrH > 0)
		{
		SwFrH := -1
		SwFrHC := -1
		SwFrBad := 0
		if (!SwFrOk)
			{
			SwSB := SwSM
			SwFrHT := now + 0.9
			}
		}
	if (SwFrH < 0 and SwFrMiss = 0 and now - SwFrMoveT >= 0.2 and Abs(SwFrTop - SwFrRef) <= 1 and now - SwFrHT >= 0.1)
		{
		SwFrHT := now
		SwFrameBot(SwFrTop, t0, t1, b0, b1)
		h2 := b0 + b1
		tcn := (t0 + t1) // 2
		if (b0 > 0 and SwFrHC > 0 and Abs(h2 - SwFrHC) <= 2 and Abs(tcn - SwFrTC) <= 1)
			{
			SwSB := (Abs(h2 / (168.0 * SwSM) - 1) > 0.03) ? h2 / 168.0 : SwSM
			ob := Round(84 * SwSB)
			SwFrH := (b0 <= ob and ob <= b1) ? ob : (h2 + 1) // 2
			ot := Round(2 * SwSB)
			SwFrT := (t0 <= ot and ot <= t1) ? ot : (t0 + t1 + 1) // 2
			SwFrOk := false
			SwLog("bar rows " . b0 . "-" . b1 . " top " . t0 . "-" . t1 . " sb " . Round(SwSB, 3))
			}
		SwFrHC := (b0 > 0) ? h2 : -1
		SwFrTC := (b0 > 0) ? tcn : -1
		}
	yt := SwFrTop + ((SwFrH > 0) ? SwFrT : Round(2 * SwSB))
	yb := SwFrTop + ((SwFrH > 0) ? SwFrH : Round(84 * SwSB))
	if (yt < 0 or yb >= CaptureH)
		return
	ra := []
	rb := []
	xa := Round(WindowWidth * 0.225) - Round(FishBarLeft)
	xb := Round(WindowWidth * 0.775) - Round(FishBarLeft)
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	SwRuns(pCaptureBits + yt * CaptureW * 4, xa, xb, SwPrmFr, SwPrmFrI, 3, ra)
	SwRuns(pCaptureBits + yb * CaptureW * 4, xa, xb, SwPrmFr, SwPrmFrI, 3, rb)
	if (SwXBarN)
		{
		SwRunsX(pCaptureBits + yt * CaptureW * 4, xa, xb, &SwXBar, SwXBarN, 3, ra)
		SwRunsX(pCaptureBits + yb * CaptureW * 4, xa, xb, &SwXBar, SwXBarN, 3, rb)
		}
	L := -1
	w := 0
	Wp := Round(WindowHeight * 0.625)
	if (SwPhase and !SwWMeas)
		SwW := Wp
	if (SwCleanFrame(ra, rb, yt, yb, cl, cw, now))
		{
		SwCleanL := cl
		SwCleanW := cw
		if (SwPhase)
			{
			if (!SwWMeas)
				{
				if (cw < 0.95 * Wp)
					{
					if (SwMeasN > 0 and now - SwMeasT > 0.3)
						SwMeasN := 0
					SwMeasN++
					SwMeasT := now
					one := false
					pc := SwPianoFind(cl, Round(cl + cw) - 1)
					if (pc >= 0)
						{
						if (Abs(pc - (cl + cw / 2.0)) <= 0.01 * WindowWidth)
							one := true
						else
							SwMeasN--
						}
					if (one or SwMeasN >= 2)
						{
						SwWMeas := true
						SwLog("bar measured " . Round(cw))
						}
					}
				else
					SwMeasN := 0
				}
			else if (cw >= 0.97 * Wp)
				{
				SwWMeas := false
				SwMeasN := 0
				SwW := Wp
				}
			if (SwWMeas)
				{
				SwW := cw
				L := cl
				w := Round(cw)
				}
			else if (Abs(cw - SwW) <= 0.03 * SwW)
				{
				L := cl
				w := Round(cw)
				}
			}
		else
			{
		SwWRing.Push(cw)
		if (SwWRing.Length() > 7)
			SwWRing.RemoveAt(1)
		n := SwWRing.Length()
		if (n >= 3)
			{
			l3 := [SwWRing[n - 2], SwWRing[n - 1], SwWRing[n]]
			m3 := SwMedian(l3)
			mx := l3[1]
			mn := l3[1]
			for i, v in l3
				{
				if (v > mx)
					mx := v
				if (v < mn)
					mn := v
				}
			if (mx - mn <= 0.01 * mx and Abs(m3 - SwW) > 0.03 * SwW)
				{
				SwW := m3
				SwWRing := l3
				}
			else
				SwW := SwMedian(SwWRing)
			}
		else
			SwW := cw
		if (Abs(cw - SwW) <= 0.03 * SwW or (SwLastL >= 0 and Abs(cw - SwBarW) <= 0.06 * SwW))
			{
			L := cl
			w := Round(cw)
			}
			}
		if (!SwFrLearned)
			SwFrameLearn(yt, cl, cw)
		}
	if (L < 0 and SwW > 0)
		{
		wi := Round(SwW)
		if (SwFit(ra, rb, yt, yb, wi, fl))
			{
			L := fl
			w := wi
			}
		}
	if (L < 0)
		{
		if (SwFrMiss = 0 and now - SwFrMoveT >= 0.2 and Abs(SwFrTop - SwFrRef) <= 1 and now - SwLitRawT >= 0.8 and SwDarkTest())
			SwFrBad++
		SwBarHold := (SwFoundT and now - SwFoundT < 0.5 and now - SwLitRawT < 0.6 and SwFrMiss = 0)
		return
		}
	SwFrBad := 0
	if (SwFrH > 0)
		{
		SwFrOk := true
		SwCacheW := WindowWidth
		SwCacheH := WindowHeight
		SwCacheSB := SwSB
		SwCacheFrH := SwFrH
		SwCacheFrT := SwFrT
		}
	SwFound := true
	SwFoundT := now
	SwBarL := Round(FishBarLeft) + L
	SwBarW := w
	SwLastL := L
	SwLastC := SwBarL + w / 2.0
	SwPianoCheck()
}
