RodKeyDefs := [ ["fairy","FairyKeyMs","FairyKeyChanged"
	, "Presses this many milliseconds earlier.`n`nRaise it if the needle stops after the star,`nlower it if it stops before."]
	, ["record","RecordKeyMs","RecordKeyChanged"
	, "Presses this many milliseconds earlier.`n`nRaise it if the needle stops after the yellow`npart, lower it if it stops before."] ]
for RkI, RkD in RodKeyDefs
	{
	RkName := RkD[1]
	RkVar := RkD[2]
	RkLbl := RkD[3]
	MgBlockOpen(RkName, 204, 50)
	Y := 219
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Key timing (ms):
	MgAdd(RkName, hL)
	SpecialBrushes[hL] := {brush: hBrushCard, text: ColorYellowBGR}
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%RkVar% g%RkLbl% HwndhC, % %RkVar%
	MgAdd(RkName, hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd(RkName, hQ)
	IconTips[hQ] := RkD[4]
	}

; ----------------------------------------------------------- Remembrance: living / departed
MgBlockOpen("remem", 204, 96)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y212 w%TXW% h16 HwndhL, REMEMBRANCE
MgAdd("remem", hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
Y := 236
Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Rod state:
MgAdd("remem", hL)
SpecialBrushes[hL] := {brush: hBrushCard, text: ColorYellowBGR}
RemembranceChoice := (RemembranceMode = "Departed") ? 2 : 1
Gui, Add, DropDownList, x%IX% y%Y% w%IW% h100 vRemembranceMode gRemembranceModeChanged Choose%RemembranceChoice% HwndhC, Living|Departed
MgAdd("remem", hC)
ThemedCtrls.Push(hC)
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
MgAdd("remem", hQ)
IconTips[hQ] := "Which state the rod is in.`n`nBoth states put a second, BLACK fish line on the`nbar, and you want to stay off it.`n`nLIVING - sitting on both lines PAUSES progress,`nso the bar still takes the white line when the two`nare too close to separate.`n`nDEPARTED - sitting on both LOSES progress, so the`nbar keeps clear of the black line even if it has to`ngive up the white one for a moment."
Y += RH
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y%Y% w%TXW% h20 +0x200 HwndhL, Switching state re-fills the bar colors - they differ between the two.
MgAdd("remem", hL)
SpecialBrushes[hL] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

; --------------------------------------------------------------------------- manual steering
TuningFieldDefs := [ ["Stable Right Multiplier","StableRightMultiplier"
	, "GAS PEDAL for moving RIGHT.`n`nTOO HIGH  = shoots past the fish.`nTOO LOW   = never catches up to it."]
	, ["Stable Right Division","StableRightDivision"
	, "BRAKES after moving right.`n`nBIGGER number = WEAKER brakes (slides past).`nSMALLER number = STRONGER brakes (stops early).`n`nYes, it works backwards."]
	, ["Stable Left Multiplier","StableLeftMultiplier"
	, "GAS PEDAL for moving LEFT.`n`nTOO HIGH  = shoots past the fish.`nTOO LOW   = never catches up to it."]
	, ["Stable Left Division","StableLeftDivision"
	, "BRAKES after moving left.`n`nBIGGER number = WEAKER brakes (slides past).`nSMALLER number = STRONGER brakes (stops early).`n`nYes, it works backwards."]
	, ["Unstable Right Multiplier","UnstableRightMultiplier"
	, "Gas pedal for RIGHT, used only when the macro`nCANNOT SEE the bar and is guessing.`n`nTOO HIGH = shoots past.  TOO LOW = too slow."]
	, ["Unstable Right Division","UnstableRightDivision"
	, "Brakes for the guessing right move.`n`nBIGGER = weaker brakes.`nSMALLER = stronger brakes."]
	, ["Unstable Left Multiplier","UnstableLeftMultiplier"
	, "Gas pedal for LEFT, used only when the macro`nCANNOT SEE the bar and is guessing.`n`nTOO HIGH = shoots past.  TOO LOW = too slow."]
	, ["Unstable Left Division","UnstableLeftDivision"
	, "Brakes for the guessing left move.`n`nBIGGER = weaker brakes.`nSMALLER = stronger brakes."]
	, ["Right Ankle Break Multiplier","RightAnkleBreakMultiplier"
	, "Tiny PAUSE before turning around to go right.`n`nTOO HIGH = smooth but slow to react.`nTOO LOW  = jittery, shakes back and forth."]
	, ["Left Ankle Break Multiplier","LeftAnkleBreakMultiplier"
	, "Tiny PAUSE before turning around to go left.`n`nTOO HIGH = smooth but slow to react.`nTOO LOW  = jittery, shakes back and forth."] ]

MgBlockOpen("manual", 456, 288)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y466 w%TXW% h16 HwndhC, MANUAL STEERING
MgAdd("manual", hC)
Gui, Font, s9 c%ColorDark%, Segoe UI
Gui, Add, Text, x%CX% y486 w%TXW% h22 +0x200 HwndhWarn, ⚠  Wrong values break tracking. Hover a ? to learn more.
MgAdd("manual", hWarn)
SpecialBrushes[hWarn] := {brush: hBrushAmber, text: ColorDarkBGR}
RoundCtrl(hWarn, TXW, 22, 6)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 516
for i, d in TuningFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	MgAdd("manual", hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC, % %var%
	MgAdd("manual", hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd("manual", hQ)
	IconTips[hQ] := hint
	Y += 24
	}

; ------------------------------------------------------------------------ precision steering
PrecisionFieldDefs := [ ["Kp","Kp"
	, "How hard it steers based on DISTANCE from`nthe fish.`n`nTOO HIGH = overshoots and wobbles.`nTOO LOW  = drifts, never quite arrives.`n`nSafe range: 0.3 to 0.8."]
	, ["Kd","Kd"
	, "How hard it steers based on SPEED. This is`nthe part Manual mode has no equivalent for --`nit accounts for the fish MOVING.`n`nTOO HIGH = sluggish, over-damped.`nTOO LOW  = oscillates around the fish.`n`nThis is the most important value here."]
	, ["Velocity Smoothing","VelocitySmoothing"
	, "How much it trusts the newest speed reading.`n0.2 means 20% new, 80% history.`n`nHIGHER = reacts faster but jitters more.`nLOWER  = smoother but slower to notice a`nchange of direction."]
	, ["Stopping Distance","StoppingDistanceMultiplier"
	, "How early it starts braking, measured in`nspeed. Faster closing = brakes sooner.`n`nTOO HIGH = brakes way too early, crawls.`nTOO LOW  = sails straight past the fish."] ]

MgBlockOpen("precision", 456, 144)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y466 w%TXW% h16 HwndhC, PRECISION STEERING
MgAdd("precision", hC)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 488
for i, d in PrecisionFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	MgAdd("precision", hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC, % %var%
	MgAdd("precision", hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd("precision", hQ)
	IconTips[hQ] := hint
	Y += 24
	}

; ------------------------------------------------------------------------------- bar behaviour
MgBlockOpen("barctl", 620, 142)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y630 w%TXW% h16 HwndhC, BAR BEHAVIOUR
MgAdd("barctl", hC)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 652
MinigameFieldDefs := [ ["Minigame failsafe (s)","BarCalculationFailsafe",1
	, "Max SECONDS for one minigame (including waiting`nfor the bar). If it runs over, the macro re-equips`nthe rod and starts a fresh cast.`n`nDefault 60."]
	, ["Stabilizer clicks","StabilizerLoop",1
	, "Rapid clicks after each move to hold the bar`nstill. Lower control = increase (12-14)`n`nHIGHER = steadier, holds position better.`nLOWER = reacts faster."]
	, ["Side bar ratio","SideBarRatio",0
	, "How far in from the edges the amber markers sit.`n`nHIGHER = markers move inward, so the macro`nstarts edge-holding sooner.`nLOWER = markers sit closer to the edges."]
	, ["Side wait multiplier","SideBarWaitMultiplier",0
	, "How long it waits at the far edges before`ncoming back.`n`nHIGHER = waits longer (less bouncing).`nLOWER = leaves the edge sooner."] ]

for i, d in MinigameFieldDefs
	{
	lbl := d[1]
	var := d[2]
	isInt := d[3]
	hint := d[4]
	opt := isInt ? "+Number" : ""
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	MgAdd("barctl", hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC %opt%, % %var%
	MgAdd("barctl", hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd("barctl", hQ)
	IconTips[hQ] := hint
	Y += RH
	}

; ------------------------------------------------------------------------------- quick rules
MgBlockOpen("manrules", 800, 158)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y810 w%TXW% h16 HwndhC, QUICK RULES — MANUAL
MgAdd("manrules", hC)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
ManualTipsLines := ["• RIGHT values should be HIGHER than LEFT values."
	, "• UNSTABLE values should be HIGHER than STABLE values."
	, "• Keep every Division between 1.0 and 1.5."
	, "• Overshoots the fish? Lower the Multiplier."
	, "• Too slow to catch up? Raise the Multiplier."
	, "• Change ONE value at a time, by about 15%."]
RuleY := 832
for i, RuleTxt in ManualTipsLines
	{
	Gui, Add, Text, x%CX% y%RuleY% w%TXW% h16 cFFFFFF HwndhC, %RuleTxt%
	MgAdd("manrules", hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
	RuleY += 16
	}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
