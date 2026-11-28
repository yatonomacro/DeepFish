if (FoundBar and RunWidth > 0)
	{
	if (BarWidthTrusted and !(BarWCal > 0 and RunWidth > BarWCal * 1.3))
		{
		if (BarWMed <= 0 or Abs(RunWidth - BarWMed) <= (BarWMed * 0.25))
			{
			BarWPush(RunWidth)
			BarWOutN := 0
			BarWOutFirst := 0
			}
		else
			{
			if (BarWOutN > 0 and BarWOutFirst > 0 and Abs(RunWidth - BarWOutFirst) <= (BarWOutFirst * 0.15))
				BarWOutN := BarWOutN + 1
			else
				{
				BarWOutFirst := RunWidth
				BarWOutN := 1
				}
			if (BarWOutN >= 4)
				{
				BarWRing := []
				BarWMed := 0
				BarWOutN := 0
				BarWOutFirst := 0
				BarWPush(RunWidth)
				}
			}
		}
	NewBarSize := (BarWMed > 0) ? BarWMed : RunWidth
	if (SpecialRod = "Noiseform" and NoiseWCal >= 40)
		NewBarSize := NoiseWCal
	if (!HudZoneShown and HudBuilt and (SpecialRod != "Noiseform" or NoiseWCal >= 40))
		{
		HudZoneShown := true
		HudDirty := true
		}
	BarWTrust := (BarWMed > 0 and Abs(RunWidth - BarWMed) <= (BarWMed * 0.25)) ? RunWidth : NewBarSize
	if (BarWidthTrusted and Abs(NewBarSize - WhiteBarSize) > (WhiteBarSize * 0.2))
		{
		WhiteBarSize := NewBarSize
		HalfBarSize := WhiteBarSize/2
		ZoneInset := WhiteBarSize*SideBarRatio
		ZoneInsetMax := (TrackRight-TrackLeft)*0.4
		if (ZoneInset > ZoneInsetMax)
			ZoneInset := ZoneInsetMax
		MaxLeftBar := TrackLeft+ZoneInset
		MaxRightBar := TrackRight-ZoneInset
		gosub, UpdateHud
		}
	}

DllCall("QueryPerformanceCounter", "Int64*", PfD)
FishX := GetFishPos()
DllCall("QueryPerformanceCounter", "Int64*", PfE)
if (SpecialRod = "Stellarwave Melody")
	SwClickStep()

if (SpecialRod != "Tranquility" and SpecialRod != "Lullaby" and SpecialRod != "Noiseform")
	{
	if (FishX >= 0)
		NoFishAt := 0
	else if (!NoFishAt)
		NoFishAt := A_TickCount
	else if ((A_TickCount - NoFishAt) > 8000)
		{
		MgOverWhy := "nofishline"
		goto BarMinigameOver
		}
	}
