
;====================================================================================================;

BuildReadThisSection:

ReadThisGroups := [ ["FISCH SETTINGS  (Menu)"
		, [ "Extra Brightness:   →   slider all the way to the RIGHT (max)"
		  , "Camera Shake   →   OFF"
		  , "Fishing Minigame Shake:   →   slider all the way to the LEFT (0)"
		  , "Show Enchant Info   →   OFF" ] ]
	, ["WINDOWS / ROBLOX"
		, [ "Run Roblox in FULLSCREEN. If detection then fails on your PC, use windowed fullscreen instead."
		  , "Windows display scale must be 100% (Settings > System > Display > Scale), then restart your PC."
		  , "Turn OFF HDR in Windows (Settings > System > Display > HDR). HDR changes the colors the macro looks for."
		  , "Do not resize, move or un-fullscreen the Roblox window while the macro is running - it measures the window once at Start."
		  , "Set Roblox graphics quality to low, or leave Auto-lower graphics ticked in General." ] ] ]
ReadThisImages := [ "Images\readthis1.png", "Images\readthis2.png", "Images\readthis3.png" ]

Gui, Font, s13 Bold c%ColorRed%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w%CARDW% h30 HwndhC, ⚠  Read this first
ReadThisCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorRedBGR}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y152 w%CARDW% h18 HwndhC, These must be set exactly like this before you press Start.
ReadThisCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorMutedBGR}
Gui, Font, s9 Bold c%ColorRed%, Segoe UI
rtMsg := ReadThisAccepted ? "✔  Unlocked - you can use every tab and Start." : "🔒  Locked - tick the box below to unlock the other tabs and Start."
Gui, Add, Text, x%CARDX% y172 w%CARDW% h18 HwndhReadThisLockMsg, %rtMsg%
ReadThisCtrls.Push(hReadThisLockMsg)
SpecialBrushes[hReadThisLockMsg] := {brush: hBrushBG, text: ReadThisAccepted ? ColorMutedBGR : ColorRedBGR}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

RtY := 198
hC := AddPanel(CARDX, RtY, CARDW, 80)
ReadThisCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorRed%, Segoe UI
RtLY := RtY + 10
Gui, Add, Text, x%CX% y%RtLY% w%TXW% h16 HwndhC, UNLOCK
ReadThisCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorRedBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
RtLY += 22
rtChk := ReadThisAccepted ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%RtLY% w%TXW% h20 c%ColorText% vReadThisChk %rtChk% gReadThisAccept HwndhC, I have read all of this and set everything above
ReadThisCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
RtLY += 24
Gui, Add, Text, x%CX% y%RtLY% w%TXW% h16 HwndhC, Ticking this unlocks the other tabs and Start. It is remembered in Settings.ini.
ReadThisCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorMutedBGR}
RtY += 90
for gi, grp in ReadThisGroups
	{
	RtCardH := 36
	RtHeights := []
	for i, ln in grp[2]
		{
		RtN := Ceil(StrLen(ln) / 88)
		if (RtN < 1)
			RtN := 1
		RtHeights.Push(RtN * 16 + 8)
		RtCardH += RtN * 16 + 8
		}
	hC := AddPanel(CARDX, RtY, CARDW, RtCardH)
	ReadThisCtrls.Push(hC)
	Gui, Font, s8 Bold c%ColorRed%, Segoe UI
	RtLY := RtY + 10
	Gui, Add, Text, x%CX% y%RtLY% w%TXW% h16 HwndhC, % grp[1]
	ReadThisCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorRedBGR}
	Gui, Font, s9 Norm cFFFFFF, Segoe UI
	RtLY += 24
	for i, ln in grp[2]
		{
		RtH := RtHeights[i] - 8
		Gui, Add, Text, x%CX% y%RtLY% w%TXW% h%RtH% HwndhC, % "•  " . ln
		ReadThisCtrls.Push(hC)
		SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
		RtLY += RtHeights[i]
		}
	RtY += RtCardH + 10

	if (gi = 1)
		{
		for pi, img in ReadThisImages
			{
			RtPath := A_ScriptDir . "\" . img
			if (!FileExist(RtPath))
				continue
			Gui, Add, Picture, x%CARDX% y%RtY% w%CARDW% h-1 HwndhC, %RtPath%
			ReadThisCtrls.Push(hC)
			CtrlSnapPos(hC, RtPX, RtPY, RtPW, RtPH)
			RtY += RtPH + 10
			}
		}
	}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

return
