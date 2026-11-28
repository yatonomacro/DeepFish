
GetFishPos() {
	global FishBarColorTolerance, LastFishX, CaptureW, CaptureH, FishBarLeft, FishColor, BarScanRow
	global RelLock, SpecialRod, PinFishX, ControlMode, LineFishX, NoiseFishX, CastFishX, RemTargetX, MiguFishX, HaliFishX
	global TryFishX, SwFishX, SwFishHeld
	global RbFishX
	if (SpecialRod = "Recordbreaker")
		{
		RbReelScan()
		return RbFishX
		}
	if (SpecialRod = "Stellarwave Melody")
		{
		SwScan()
		return SwFishHeld ? -1 : SwFishX
		}
	if (SpecialRod = "Castbound")
		{
		CastboundScan()
		return CastFishX
		}
	if (SpecialRod = "Halibut Harpoon")
		{
		if (HalibutBarScan())
			return HaliFishX
		return -1
		}
	if (SpecialRod = "Noiseform")
		{
		NoiseScan()
		return NoiseFishX
		}
	if (SpecialRod = "Remembrance")
		{
		if (RemembranceScan())
			return RemTargetX
		return -1
		}
	if (SpecialRod = "MiguRod")
		{
		if (MiguScan())
			return MiguFishX
		return -1
		}
	if (SpecialRod = "Tryhard Rod")
		{
		TryhardScan()
		return TryFishX
		}
	if (ControlMode = "Lines")
		{
		LineScan()
		if (LineFishX >= 0)
			{
			if (SpecialRod = "Verdant Oath")
				LastFishX := LineFishX
			return LineFishX
			}
		}
	if (SpecialRod = "Verdant Oath")
		return VerdantFishX()
	if (SpecialRod = "Pinions Aria")
		{
		PinionScan()
		if (PinFishX >= 0)
			return PinFishX
		}
	if (RelLock = 1)
		{
		rfx := FindFishRelative()
		if (rfx >= 0)
			return rfx
		}
	fList := ColorListParse(FishColor)
	tol := FishBarColorTolerance
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2

	if (LastFishX >= 0)
		{
		lx := Round(LastFishX - FishBarLeft)
		fx := ColorListCenterX(fList, tol, row, lx - 55, lx + 55)
		if (fx >= 0)
			{
			LastFishX := fx
			return fx
			}
		}
	fx := ColorListCenterX(fList, tol, row, 0, CaptureW - 1)
	if (fx >= 0)
		{
		LastFishX := fx
		return fx
		}
	Loop, 3
		{
		y2 := Floor(CaptureH * (A_Index*2 - 1) / 6)
		fx := ColorListCenterX(fList, tol, y2, 0, CaptureW - 1)
		if (fx >= 0)
			{
			LastFishX := fx
			return fx
			}
		}
	fx := FindFishBand(0, CaptureW - 1, true)
	if (fx >= 0)
		{
		LastFishX := fx
		return fx
		}
	return LastFishX
}

GetFishX() {
	global CaptureW, CaptureH, FishBarLeft, BarScanRow, RunLeft, RunWidth, LastFishX
	y := BarScanRow
	if (y < 0 or y >= CaptureH)
		y := CaptureH // 2
	off := Round(CaptureW * 0.025)
	if (off < 10)
		off := 10
	ref := (LastFishX >= 0) ? LastFishX : (RunLeft + RunWidth/2)

	checkRows := []
	Loop, 5
		{
		ry := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (ry < 0)
			ry := 0
		if (ry >= CaptureH)
			ry := CaptureH - 1
		checkRows.Push(ry)
		}

	bestX := -1
	bestDist := 999999
	x := off
	while (x < CaptureW - off)
		{
		if (IsDarkNotch(x, y, off))
			{
			votes := 0
			for i, ry in checkRows
				{
				if (IsDarkNotch(x, ry, off))
					votes++
				}
			if (votes >= 3)
				{
				cx := FishBarLeft + x
				d := Abs(cx - ref)
				if (d < bestDist)
					{
					bestDist := d
					bestX := cx
					}
				}
			}
		x++
		}
	if (bestX < 0)
		return -1
	LastFishX := bestX
	return bestX
}

IsDarkNotch(x, y, off) {
	global pCaptureBits, CaptureW, CaptureH
	if (y < 0 or y >= CaptureH or x < off or x >= CaptureW - off)
		return false
	rowOffset := y * CaptureW * 4
	pc := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
	pl := NumGet(pCaptureBits + 0, rowOffset + ((x-off)*4), "UInt")
	pr := NumGet(pCaptureBits + 0, rowOffset + ((x+off)*4), "UInt")
	c := ((pc & 0xFF) + ((pc >> 8) & 0xFF) + ((pc >> 16) & 0xFF)) // 3
	lN := ((pl & 0xFF) + ((pl >> 8) & 0xFF) + ((pl >> 16) & 0xFF)) // 3
	rN := ((pr & 0xFF) + ((pr >> 8) & 0xFF) + ((pr >> 16) & 0xFF)) // 3
	navg := (lN + rN) // 2
	margin := Round(navg * 0.25)
	if (margin < 8)
		margin := 8
	return (lN - c >= margin and rN - c >= margin)
}
