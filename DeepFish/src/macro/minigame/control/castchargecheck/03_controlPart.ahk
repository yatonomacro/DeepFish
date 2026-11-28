PrevBarX := -1
PrevFishX := -1
PrevSampleT := 0
BarVel := 0.0
FishVel := 0.0
PrevPosAbs := -1
PrecisionDown := false
PrecisionResendAt := 0
BarLostAt := 0
NoFishAt := 0
BlindAcc := 0
BarWOutFirst := 0
BarWCal := WhiteBarSize
BarWRing := []
BarWMed := 0
BarWOutN := 0
HudWRing := []
HudWMed := 0
BarWidthTrusted := true
BarLiveL := -1
BarLiveR := -1
BarLiveMiss := 0
BarWLive := -1
BarLiveOnlyAt := 0
CastBlindN := 0
CastPrevL := -1
CastPrevW := -1
CastPrevF := -1
CastSameN := 0
CastSameT := 0
CastStatic := false
RemWhiteX := -1
RemBlackX := -1
RemTargetX := -1
CtrAcc := 0
CtrBias := 0
MiguLastX := -1
NoiseFoundStreak := 0
ZoneInset := WhiteBarSize*SideBarRatio
ZoneInsetMax := (TrackRight-TrackLeft)*0.4
if (ZoneInset > ZoneInsetMax)
	ZoneInset := ZoneInsetMax
MaxLeftBar := TrackLeft+ZoneInset
MaxRightBar := TrackRight-ZoneInset
if (SpecialRod = "Black Fairy")
	FairyReset()
if (SpecialRod = "Recordbreaker")
	{
	RbReset()
	RbCursorPark()
	}

gosub, ShowHud
gosub, UpdateHud
