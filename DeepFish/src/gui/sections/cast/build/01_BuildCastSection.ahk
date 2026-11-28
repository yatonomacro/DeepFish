
;====================================================================================================;

BuildCastSection:

hC := AddPanel(CARDX, 120, CARDW, 62)
CastCtrls.Push(hC)

Gui, Font, s9 c%ColorMuted%, Segoe UI
Y := ContentTop

Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Cast mode:
CastCtrls.Push(hL)
CastModeChoice := (CastMode = "Perfect") ? 2 : 1
Gui, Add, DropDownList, x%IX% y%Y% w%IW% h100 vCastMode gCastModeChanged Choose%CastModeChoice% HwndhC, Normal|Perfect
CastCtrls.Push(hC)
ThemedCtrls.Push(hC)
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
CastCtrls.Push(hQ)
IconTips[hQ] := "How the rod is cast.`n`nNORMAL - holds the mouse for a fixed time,`nthen lets go. Simple and reliable.`n`nPERFECT - watches the cast power bar and`nlets go the instant it fills, for a perfect`ncast every time. Needs the green and white`nbar colors to match your game."

CastGroupTop := 202

; ---- Normal group ----
hC := AddPanel(CARDX, 192, CARDW, 78)
NormalCastCtrls.Push(hC)
hC := AddPanel(CARDX, 280, CARDW, 108)
NormalCastCtrls.Push(hC)

Y := CastGroupTop
NormalCastDefs := [ ["Hold rod cast duration (ms)","HoldRodCastDuration"
	, "How long the mouse is held down to cast.`n`nHIGHER = casts further out.`nLOWER  = casts closer in."]
	, ["Wait for bobber delay (ms)","WaitForBobberDelay"
	, "How long to wait after casting before it`nstarts looking for the shake button.`n`nRaise it if shaking starts before the`nbobber has landed."] ]
for i, d in NormalCastDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	NormalCastCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	NormalCastCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	NormalCastCtrls.Push(hQ)
	IconTips[hQ] := hint
	Y += RH
	}

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y290 w%TXW% h16 HwndhNCTipHdr, QUICK RULES — NORMAL
NormalCastCtrls.Push(hNCTipHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
NormalCastTips := "• Casts a fixed distance every time.`n"
NormalCastTips .= "• Raise the hold duration to cast further out.`n"
NormalCastTips .= "• Raise the bobber delay on laggy servers.`n"
NormalCastTips .= "• No colors to calibrate — this always works."
Gui, Add, Text, x%CX% y312 w%TXW% h68 cFFFFFF HwndhNCTips, %NormalCastTips%
NormalCastCtrls.Push(hNCTips)
SpecialBrushes[hNCTips] := {brush: hBrushCard, text: 0xFFFFFF}

; ---- Perfect group ----
hC := AddPanel(CARDX, 192, CARDW, 222)
PerfectCastCtrls.Push(hC)
hC := AddPanel(CARDX, 424, CARDW, 148)
PerfectCastCtrls.Push(hC)

Gui, Font, s9 c%ColorMuted%, Segoe UI
Y := CastGroupTop
PerfectCastDefs := [ ["Green tolerance","PerfectGreenTolerance",1
	, "How closely the green marker on the cast bar`nmust match.`n`nHIGHER = more forgiving.`nTOO HIGH = matches the wrong thing."]
	, ["White tolerance","PerfectWhiteTolerance",1
	, "How closely the white fill bar must match.`n`nHIGHER = more forgiving.`nTOO HIGH = matches other white UI."]
	, ["Fail timeout (s)","PerfectFailTimeout",1
	, "How long to wait for a perfect release before`ngiving up and letting go anyway.`n`nStops the macro hanging if the bar is`nnever found."]
	, ["Release timing","PerfectReleaseTiming",0
	, "Nudges when it lets go.`n`nNEGATIVE = release EARLIER (use if it`nreleases too late).`nPOSITIVE = release LATER (use if it`nreleases too early).`n`n0 = default. Try steps of 0.5."]
	, ["Wait swings","PerfectWaitCycles",1
	, "How many full up-and-down swings of the`nwhite bar to watch before releasing.`n`n1 = watch one swing first (steadier timing,`nabout 0.8 s slower per cast).`n0 = release on the first swing."] ]
for i, d in PerfectCastDefs
	{
	lbl := d[1]
	var := d[2]
	isInt := d[3]
	hint := d[4]
	opt := isInt ? "+Number" : ""
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	PerfectCastCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC %opt%, % %var%
	PerfectCastCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	PerfectCastCtrls.Push(hQ)
	IconTips[hQ] := hint
	Y += RH
	}

Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Green bar color:
PerfectCastCtrls.Push(hL)
Gui, Add, Edit, x%IX% y%Y% w%IW% h20 vPerfectGreenColor gColorFieldChanged HwndhC, % PerfectGreenColor
PerfectCastCtrls.Push(hC)
ThemedCtrls.Push(hC)
Gui, Add, Progress, x%SWX% y%Y% w%SWW% h20 vCastGreenSwatch HwndhCastGreenSwatch Background60AA4A, 0
PerfectCastCtrls.Push(hCastGreenSwatch)
Y += RH

Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, White bar color:
PerfectCastCtrls.Push(hL)
Gui, Add, Edit, x%IX% y%Y% w%IW% h20 vPerfectWhiteColor gColorFieldChanged HwndhC, % PerfectWhiteColor
PerfectCastCtrls.Push(hC)
ThemedCtrls.Push(hC)
Gui, Add, Progress, x%SWX% y%Y% w%SWW% h20 vCastWhiteSwatch HwndhCastWhiteSwatch BackgroundFFFEF3, 0
PerfectCastCtrls.Push(hCastWhiteSwatch)
Y += RH + 2

Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CX% y%Y% w200 h26 Center +0x100 +0x200 gOpenColorManager HwndhC, 🎨  Color Manager  (F9)
PerfectCastCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 200, 26, 7)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y434 w%TXW% h16 HwndhPCTipHdr, QUICK RULES — PERFECT
PerfectCastCtrls.Push(hPCTipHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
PerfectCastTips := "• Releases too late? Lower Release timing by 0.5.`n"
PerfectCastTips .= "• Releases too early? Raise it by 0.5.`n"
PerfectCastTips .= "• Never releases at all? Re-pick the green and white`n"
PerfectCastTips .= "   colors in the Color Manager, or raise the tolerances.`n"
PerfectCastTips .= "• Falls back to a normal cast if the bar is never found,`n"
PerfectCastTips .= "   so a bad calibration cannot hang it."
Gui, Add, Text, x%CX% y456 w%TXW% h100 cFFFFFF HwndhPCTips, %PerfectCastTips%
PerfectCastCtrls.Push(hPCTips)
SpecialBrushes[hPCTips] := {brush: hBrushCard, text: 0xFFFFFF}

return

;====================================================================================================;

CastModeChanged:
GuiControlGet, CastMode, , CastMode
gosub, ApplyCastModeLocks
TargetSection := "Cast"
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

ApplyCastModeLocks:
if (CastMode = "Perfect")
	{
	AutoZoomInCamera := false
	GuiControl, 1:, AutoZoomInCamera, 0
	GuiControl, 1:Disable, AutoZoomInCamera
	GuiControl, 1:Disable, AutoZoomDelay
	}
else
	{
	GuiControl, 1:Enable, AutoZoomInCamera
	GuiControl, 1:Enable, AutoZoomDelay
	}
return
