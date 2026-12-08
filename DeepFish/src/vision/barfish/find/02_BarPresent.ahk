
BarPresent() {
	global RbBarL, RbBarW
	global BarLeftColor, BarRightColor, BarScanRow, RelLock, SpecialRod, PinFishX
	global ControlMode, LineBarL, LineBarW, RunLeft, RunWidth, LineFishSeen, NoiseBarL, NoiseBarW
	global BarWidthTrusted, CastBarL, CastBarW, RemBarL, RemBarW, MiguBarL, MiguBarW, HaliBarL, HaliBarW
	global VgBarL, VgBarW, TryBarL, TryBarW, SwFound, SwBarL, SwBarW
	BarWidthTrusted := true
	if (SpecialRod = "Stellarwave Melody")
		{
		if (SwScan() and SwFound)
			{
			RunLeft := SwBarL
			RunWidth := SwBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Castbound")
		{
		if (CastboundScan())
			{
			RunLeft := CastBarL
			RunWidth := CastBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Noiseform")
		{
		if (NoiseScan())
			{
			RunLeft := NoiseBarL
			RunWidth := NoiseBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Remembrance")
		{
		if (RemBarScan())
			{
			RunLeft := RemBarL
			RunWidth := RemBarW
			return true
			}
		return false
		}
	if (SpecialRod = "MiguRod")
		{
		if (MiguBarScan())
			{
			RunLeft := MiguBarL
			RunWidth := MiguBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Halibut Harpoon")
		{
		if (HalibutBarScan())
			{
			RunLeft := HaliBarL
			RunWidth := HaliBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Tryhard Rod")
		{
		if (TryhardScan())
			{
			RunLeft := TryBarL
			RunWidth := TryBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Recordbreaker")
		{
		if (RbReelScan())
			{
			RunLeft := RbBarL
			RunWidth := RbBarW
			return true
			}
		return false
		}
	if (ControlMode = "Lines")
		{
		if (LineScan())
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		if (LineFishSeen and LineBarW >= 1)
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Verdant Oath")
		{
		if (VerdantBarScan())
			{
			RunLeft := VgBarL
			RunWidth := VgBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Pinions Aria")
		{
		PinionScan()
		if (LineScan())
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		if (LineFishSeen and LineBarW >= 1)
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		return false
		}
	if (BarLeftColor != "" and BarRightColor != "" and RelLock != 1)
		{
		if (FindBarByColor())
			{
			RelLock := 2
			return true
			}
		if (RelLock = 2)
			return false
		}
	if (RelLock != 2)
		{
		ok := FindBarRelative()
		if (ok and RelLock = 0 and FindFishRelative() >= 0)
			RelLock := 1
		if (RelLock = 1)
			return ok
		}
	BarWidthTrusted := false
	if (ScanRowBar(BarScanRow, 6))
		return true
	return CalibrateBarRow(6)
}

FindArrowX() {
	global ArrowColor, ArrowColorTolerance, CaptureW, CaptureH, BarScanRow
	if (ArrowColor = "")
		return -1
	tol := ArrowColorTolerance
	if (tol < 8)
		tol := 8
	aList := ColorListParse(ArrowColor)
	if (aList.n < 1)
		return -1
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	ax := ColorListCenterX(aList, tol, row, 0, CaptureW - 1)
	if (ax >= 0)
		return ax
	Loop, 5
		{
		y2 := Floor(CaptureH * (A_Index*2 - 1) / 10)
		ax := ColorListCenterX(aList, tol, y2, 0, CaptureW - 1)
		if (ax >= 0)
			return ax
		}
	return -1
}
