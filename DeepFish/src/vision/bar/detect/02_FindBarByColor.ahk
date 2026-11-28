
FindBarByColor() {
	global BarLeftColor, BarRightColor, BarColorTolerance, RunLeft, RunWidth, BarScanRow, BarColRing, BarColT, QpcFreq
	global CaptureH, CaptureW, FishBarLeft, LastBarL, LastBarR
	global BarLiveL, BarLiveR, BarLiveMiss, BarWLive, BarLiveOnlyAt, MgInPlay
	if (BarLeftColor = "" or BarRightColor = "")
		return false
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	lList := ColorListParse(BarLeftColor)
	rList := ColorListParse(BarRightColor)
	if (lList.n < 1 or rList.n < 1)
		return false

	adTol := BarColorTolerance + 24
	lLive := (MgInPlay and BarLiveL >= 0) ? BarOneColor(BarLiveL) : 0
	rLive := (MgInPlay and BarLiveR >= 0) ? BarOneColor(BarLiveR) : 0

	l := -1
	r := -1
	if (LastBarL >= 0)
		{
		lx := Round(LastBarL - FishBarLeft)
		if (lLive)
			l := ColorListFirstX(lLive, adTol, row, lx - 70, lx + 70)
		if (l < 0)
			l := ColorListFirstX(lList, BarColorTolerance, row, lx - 70, lx + 70)
		}
	if (LastBarR >= 0)
		{
		rx := Round(LastBarR - FishBarLeft)
		if (rLive)
			r := ColorListLastX(rLive, adTol, row, rx - 70, rx + 70)
		if (r < 0)
			r := ColorListLastX(rList, BarColorTolerance, row, rx - 70, rx + 70)
		}
	if (l < 0)
		l := ColorListFirstX(lList, BarColorTolerance, row, 0, CaptureW - 1)
	if (r < 0)
		r := ColorListLastX(rList, BarColorTolerance, row, 0, CaptureW - 1)

	if (l < 0 or r < 0)
		{
		Loop, 3
			{
			y2 := Floor(CaptureH * (A_Index*2 - 1) / 6)
			if (l < 0)
				l := ColorListFirstX(lList, BarColorTolerance, y2, 0, CaptureW - 1)
			if (r < 0)
				r := ColorListLastX(rList, BarColorTolerance, y2, 0, CaptureW - 1)
			if (l >= 0 and r >= 0)
				break
			}
		}
	tcUsed := false
	refW := BarColRef()
	DllCall("QueryPerformanceCounter", "Int64*", tcNow)
	if (MgInPlay and refW > 8 and BarColT and ((tcNow - BarColT) / QpcFreq) <= 3.0)
		{
		curW := (l >= 0 and r > l) ? (r - l + 1) : 0
		if (curW < refW * 0.9 and BarByTrackContrast(row, tcL, tcW) and Abs(tcW - refW) <= refW * 0.25)
			{
			l := tcL
			r := tcL + tcW - 1
			tcUsed := true
			}
		}
	if (!tcUsed and l >= 0 and r > l)
		{
		if (BarEndInside(row, Round(r - FishBarLeft), 1) or BarEndInside(row, Round(l - FishBarLeft), -1))
			{
			if (BarByTrackContrast(row, tcL, tcW) and tcW >= (r - l + 1) * 1.3 and tcW <= CaptureW * 0.75)
				{
				if (tcL <= l + 10 and (tcL + tcW - 1) >= r - 10)
					{
					l := tcL
					r := tcL + tcW - 1
					tcUsed := true
					}
				}
			}
		}

	if (l < 0 or r < 0 or r <= l or (r - l + 1) > CaptureW * 0.75)
		{
		LastBarL := -1
		LastBarR := -1
		BarLiveMiss := BarLiveMiss + 1
		if (BarLiveMiss > 12)
			{
			BarLiveL := -1
			BarLiveR := -1
			BarWLive := -1
			BarLiveOnlyAt := 0
			}
		return false
		}
	LastBarL := l
	LastBarR := r
	if (tcUsed)
		{
		LastBarL := -1
		LastBarR := -1
		}
	RunLeft := l
	RunWidth := r - l + 1
	if (!tcUsed)
		{
		if (!IsObject(BarColRing))
			BarColRing := []
		BarColRing.Push(RunWidth)
		if (BarColRing.MaxIndex() > 5)
			BarColRing.RemoveAt(1)
		BarColT := tcNow
		}
	BarScanRow := row
	BarLiveMiss := 0

	pl := BarPixAt(Round(l - FishBarLeft) + 2, row)
	pr := BarPixAt(Round(r - FishBarLeft) - 2, row)
	cfgOk := false
	if (pl >= 0 and ColorListHitPx(lList, pl, BarColorTolerance))
		cfgOk := true
	if (pr >= 0 and ColorListHitPx(rList, pr, BarColorTolerance))
		cfgOk := true
	if (cfgOk)
		BarLiveOnlyAt := 0
	else
		{
		if (!BarLiveOnlyAt)
			BarLiveOnlyAt := A_TickCount
		else if ((A_TickCount - BarLiveOnlyAt) > 6000)
			{
			BarLiveL := -1
			BarLiveR := -1
			BarWLive := -1
			BarLiveOnlyAt := 0
			LastBarL := -1
			LastBarR := -1
			return false
			}
		}
	if (BarWLive <= 0 or Abs(RunWidth - BarWLive) <= (BarWLive * 0.35))
		{
		if (pl >= 0)
			BarLiveL := BarLiveOk(pl, BarPixAt(Round(l - FishBarLeft) - 10, row), adTol, BarLiveL)
		if (pr >= 0)
			BarLiveR := BarLiveOk(pr, BarPixAt(Round(r - FishBarLeft) + 10, row), adTol, BarLiveR)
		}
	BarWLive := RunWidth
	return true
}

MinigameVisible(minRun) {
	global CaptureW, BarRowAgreement, RunWidth, BarLeftColor, BarRightColor, SpecialRod
	global RunLeft, VgBarL, VgBarW
	if (SpecialRod = "Castbound" or SpecialRod = "Remembrance" or SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon"
		or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker")
		return BarPresent()
	if (SpecialRod = "Verdant Oath")
		{
		if (!VerdantBarScan())
			return false
		RunLeft := VgBarL
		RunWidth := VgBarW
		return true
		}
	if (BarLeftColor != "" and BarRightColor != "")
		return FindBarByColor()
	if (!CalibrateBarRow(minRun))
		return false
	if (BarRowAgreement < 3)
		return false
	if (RunWidth > CaptureW * 0.75)
		return false
	return true
}

ColStats(x, ys, ByRef m, ByRef sd) {
	global pCaptureBits, CaptureW
	n := ys.MaxIndex()
	vals := []
	total := 0
	for i, y in ys
		{
		px := NumGet(pCaptureBits + 0, (y*CaptureW*4) + (x*4), "UInt")
		l := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		vals[i] := l
		total += l
		}
	m := total / n
	q := 0
	for i, l in vals
		q += (l-m)*(l-m)
	sd := Sqrt(q/n)
}
