

BuildCastHud:
CastHudIds := []
for idx, spec in [["CkA","F04747"], ["CkB","F04747"], ["CkC","FFD400"], ["CkD","FFD400"], ["CkE","22D3EE"], ["CkF","22D3EE"]]
	{
	nm := spec[1]
	cl := spec[2]
	Gui, %nm%:New, -Caption +AlwaysOnTop +ToolWindow +E0x20 +HwndhMk
	Gui, %nm%:Color, %cl%
	Gui, %nm%:Margin, 0, 0
	Gui, %nm%:Show, NoActivate Hide x0 y0 w22 h7
	CastHudIds.Push(hMk)
	}
CastHudBuilt := true
CH_LastG := -9999
CH_LastT := -9999
CH_LastB := -9999
return

ShowCastHud:
if (!CastHudBuilt)
	gosub, BuildCastHud
CH_LX := WindowLeft + PCGreenL - 28
CH_RX := WindowLeft + PCGreenR + 8
CH_LastG := -9999
CH_LastT := -9999
CH_LastB := -9999
for idx, id in CastHudIds
	DllCall("ShowWindow", "Ptr", id, "Int", 8)
return

HideCastHud:
if (!CastHudBuilt)
	return
for idx, id in CastHudIds
	DllCall("ShowWindow", "Ptr", id, "Int", 0)
return

CastHudMark(gy, wt, wb, gl, gr) {
	global CastHudBuilt, CastHudIds, WindowLeft, WindowTop, CH_LX, CH_RX, CH_LastG, CH_LastT, CH_LastB
	if (!CastHudBuilt)
		return
	lx := WindowLeft + gl - 28
	rx := WindowLeft + gr + 8
	moved := (lx != CH_LX or rx != CH_RX)
	if (moved)
		{
		CH_LX := lx
		CH_RX := rx
		}
	if (gy != CH_LastG or moved)
		{
		CH_LastG := gy
		ay := WindowTop + gy - 3
		DllCall("SetWindowPos", "Ptr", CastHudIds[1], "Ptr", -1, "Int", CH_LX, "Int", ay, "Int", 22, "Int", 7, "UInt", 0x0010)
		DllCall("SetWindowPos", "Ptr", CastHudIds[2], "Ptr", -1, "Int", CH_RX, "Int", ay, "Int", 22, "Int", 7, "UInt", 0x0010)
		}
	if (wt != CH_LastT or moved)
		{
		CH_LastT := wt
		ay := WindowTop + wt - 3
		DllCall("SetWindowPos", "Ptr", CastHudIds[3], "Ptr", -1, "Int", CH_LX, "Int", ay, "Int", 22, "Int", 7, "UInt", 0x0010)
		DllCall("SetWindowPos", "Ptr", CastHudIds[4], "Ptr", -1, "Int", CH_RX, "Int", ay, "Int", 22, "Int", 7, "UInt", 0x0010)
		}
	if (wb != CH_LastB or moved)
		{
		CH_LastB := wb
		ay := WindowTop + wb - 3
		DllCall("SetWindowPos", "Ptr", CastHudIds[5], "Ptr", -1, "Int", CH_LX, "Int", ay, "Int", 22, "Int", 7, "UInt", 0x0010)
		DllCall("SetWindowPos", "Ptr", CastHudIds[6], "Ptr", -1, "Int", CH_RX, "Int", ay, "Int", 22, "Int", 7, "UInt", 0x0010)
		}
}


PerfectCastRelease:

PCGreenRGB := ColMain(PerfectGreenColor)
PCWhiteBGR := ToBGR(ColMain(PerfectWhiteColor))
PCSearchTop := Round(WindowHeight * 0.13)
PCSearchBottom := Round(WindowHeight * 0.90)
PCGreenY := -1
PCGreenL := -1
PCGreenR := -1
PCReachedBottom := false
PCLastFill := -1
PCSpeedSum := 0.0
PCSpeedCount := 0
PCReleased := false
PCLostCount := 0
PCValidFrames := 0
PCFrameDt := 0
PCTipT := 0
PCCycles := 0
PCSawTop := false
PCDir := 0
PCWaitN := PerfectWaitCycles + 0
if (PCWaitN < 0 or PCWaitN > 5)
	PCWaitN := 1

DllCall("QueryPerformanceCounter", "Int64*", PCStart)
PCLastT := PCStart
PCCapT := PCStart
