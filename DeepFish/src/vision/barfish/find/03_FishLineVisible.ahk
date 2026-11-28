
FishLineVisible() {
	global pCaptureBits, CaptureW, CaptureH, FishColor, FishBarColorTolerance, BarScanRow
	global ControlMode, LineFishSeen, SpecialRod, CastFishX, RemWhiteX, MiguFishX, HaliFishX, TryFishX, SwFishX
	global RbFishX
	if (SpecialRod = "Recordbreaker")
		{
		RbReelScan()
		return (RbFishX >= 0)
		}
	if (SpecialRod = "Stellarwave Melody")
		return (SwScan() and SwFishX >= 0)
	if (SpecialRod = "Castbound")
		{
		CastboundScan()
		return (CastFishX >= 0)
		}
	if (SpecialRod = "Halibut Harpoon")
		return (HalibutBarScan() and HaliFishX >= 0)
	if (SpecialRod = "Remembrance")
		{
		RemembranceScan()
		return (RemWhiteX >= 0)
		}
	if (SpecialRod = "MiguRod")
		{
		MiguScan()
		return (MiguFishX >= 0 and BarPresent())
		}
	if (SpecialRod = "Tryhard Rod")
		return (TryhardScan() and TryFishX >= 0)
	if (ControlMode = "Lines")
		{
		LineScan()
		return LineFishSeen
		}
	if (SpecialRod = "Verdant Oath")
		return (VerdantFishX() >= 0 and VerdantBarScan())
	fList := ColorListParse(FishColor)
	if (fList.n < 1)
		return false
	tol := FishBarColorTolerance
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	rowOffset := row * CaptureW * 4
	x := 0
	while (x < CaptureW)
		{
		if (ColorListHitPx(fList, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			{
			runStart := x
			while (x < CaptureW)
				{
				if (!ColorListHitPx(fList, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
					break
				x++
				}
			runLen := x - runStart
			if (runLen > 25)
				continue
			cx := runStart + (runLen // 2)
			hits := 0
			Loop, 7
				{
				y2 := Floor(CaptureH * (A_Index*2 - 1) / 14)
				if (y2 >= CaptureH)
					y2 := CaptureH - 1
				if (ColorListHitPx(fList, NumGet(pCaptureBits + 0, (y2*CaptureW*4) + (cx*4), "UInt"), tol))
					hits++
				}
			if (hits >= 5)
				return true
			continue
			}
		x++
		}
	return false
}

MedianOf(arr) {
	n := arr.MaxIndex()
	if (!n)
		return 0
	vals := []
	for i, v in arr
		vals.Push(v)
	i := 2
	while (i <= n)
		{
		key := vals[i]
		j := i - 1
		while (j >= 1 and vals[j] > key)
			{
			vals[j+1] := vals[j]
			j--
			}
		vals[j+1] := key
		i++
		}
	mid := (n // 2) + 1
	if (Mod(n, 2) = 0)
		return (vals[n//2] + vals[(n//2)+1]) / 2
	return vals[mid]
}

; ---- Single-row bounded scans -------------------------------------------------------------

ScanRowFirst(targetBGR, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	rowOffset := y * CaptureW * 4
	x := xFrom
	while (x <= xTo)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		if (Abs((px & 0xFF) - tB) <= tol and Abs(((px >> 8) & 0xFF) - tG) <= tol and Abs(((px >> 16) & 0xFF) - tR) <= tol)
			return FishBarLeft + x
		x++
		}
	return -1
}

ScanRowLast(targetBGR, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	rowOffset := y * CaptureW * 4
	x := xTo
	while (x >= xFrom)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		if (Abs((px & 0xFF) - tB) <= tol and Abs(((px >> 8) & 0xFF) - tG) <= tol and Abs(((px >> 16) & 0xFF) - tR) <= tol)
			return FishBarLeft + x
		x--
		}
	return -1
}

ScanRowCenter(targetBGR, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	rowOffset := y * CaptureW * 4
	runStart := -1
	runEnd := -1
	x := xFrom
	while (x <= xTo)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		if (Abs((px & 0xFF) - tB) <= tol and Abs(((px >> 8) & 0xFF) - tG) <= tol and Abs(((px >> 16) & 0xFF) - tR) <= tol)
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
