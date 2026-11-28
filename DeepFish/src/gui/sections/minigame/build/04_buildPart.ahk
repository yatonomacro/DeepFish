MgBlockOpen("precrules", 800, 186)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y810 w%TXW% h16 HwndhC, QUICK RULES — PRECISION / LINES
MgAdd("precrules", hC)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
PrecTipsLines := ["• Try the defaults FIRST. Precision needs far less"
	, "   tuning than Manual — usually none at all."
	, "• Wobbles or shakes on the fish? Raise Kd."
	, "• Slow to catch a fish that bolts? Raise Kp."
	, "• Sails past the fish? Raise Stopping Distance."
	, "• Crawls and never arrives? Lower Stopping Distance."
	, "• Kd matters most. Kp near 0.5 and Kd near 0.3 is a"
	, "   good place to start."
	, "• Change ONE value at a time, by about 0.1."]
RuleY := 832
for i, RuleTxt in PrecTipsLines
	{
	Gui, Add, Text, x%CX% y%RuleY% w%TXW% h16 cFFFFFF HwndhC, %RuleTxt%
	MgAdd("precrules", hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
	RuleY += 16
	}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

; ------------------------------------------------------------------------ live detection check
MgBlockOpen("detcheck", 1000, 88)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y1009 w%TXW% h16 HwndhC, DETECTION CHECK
MgAdd("detcheck", hC)
Gui, Font, s9 Norm c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y1029 w170 h28 Center +0x100 +0x200 vDetTestBtn gDetTestToggle HwndhC, ▶  Test detection
MgAdd("detcheck", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 170, 28, 7)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x386 y1029 w342 h28 +0x200 vDetTestOut HwndhC, Stop the macro first`, then press Test.
MgAdd("detcheck", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y1060 w%TXW% h16 HwndhC, Press Test, then cast your rod and play a minigame to see what it picks up.
MgAdd("detcheck", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

return
