
;====================================================================================================;

BuildAquariumSection:

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w220 h18 +0x100 gUtilBack HwndhC, ‹  Fishing Add-ons
AquariumCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorAccentBGR}

hC := AddPanel(CARDX, 140, CARDW, 54)
AquariumCtrls.Push(hC)
Gui, Font, s11 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y157 w220 h20 HwndhC, Auto Aquarium
AquariumCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
AQchk := AquariumAuto ? "Checked" : ""
Gui, Add, CheckBox, x572 y157 w58 h20 c%ColorText% vAquariumAuto %AQchk% gAquariumAutoChanged HwndhC, On
AquariumCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x642 y153 w86 h28 Center +0x100 +0x200 gUtilBack HwndhC, Hide
AquariumCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 86, 28, 7)

hC := AddPanel(CARDX, 204, CARDW, 222)
AquariumCtrls.Push(hC)
AquariumBodyCtrls.Push(hC)

AqFieldDefs := [ ["Run every (minutes)","AquariumEveryMin"
	, "How long to fish between aquarium trips.`n`nFish food lasts one hour, so 60 keeps it`nalways active."]
	, ["Cards per trip","AquariumFoodCount"
	, "A safety cap on how many cards it will press`nin one trip.`n`nThe row holds your owned foods first and then`nthe shop, so there are more cards than there`nare foods - the sweep stops on its own at the`nend of the row.`n`nAnything under 10 is treated as 10, or it`nwould cut the trip short."]
	, ["Buy limit per trip","AquariumMaxBuys"
	, "The most Buy buttons it will press in one trip.`n`nEvery card gets pressed once, so leave this`nabove the number of foods on sale - it is only`nhere to stop a runaway from spending.`n`nA sold-out card looks exactly like a Buy one`nand costs nothing to press."]
	, ["Step delay (ms)","AquariumStepDelay"
	, "Pause after each click, to let the button`nchange from Buy to Use."]
	, ["Menu delay (ms)","AquariumOpenDelay"
	, "Pause after opening or closing the Aquariums`nmenu. Raise it if the panel is slow to appear."]
	, ["Scroll sweep (notches)","AquariumScrollSteps"
	, "Wheel notches per nudge when winding the row`nback to the start.`n`nIt keeps nudging until the row stops moving,`nso this is just the step size."] ]

AqY := 220
Gui, Font, s9 Norm c%ColorText%, Segoe UI
for i, d in AqFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Add, Text, x%CX% y%AqY% w%LW% h20 HwndhAC, %lbl%:
	AquariumCtrls.Push(hAC)
	AquariumBodyCtrls.Push(hAC)
	SpecialBrushes[hAC] := {brush: hBrushCard, text: ColorTextBGR}
	Gui, Add, Edit, x%IX% y%AqY% w%IW% h20 v%var% gQueueAutoSave HwndhAC +Number, % %var%
	AquariumCtrls.Push(hAC)
	AquariumBodyCtrls.Push(hAC)
	ThemedCtrls.Push(hAC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%AqY% w16 h20 Center +0x100 +0x200 HwndhAQ, ?
	Gui, Font, s9 Norm c%ColorText%, Segoe UI
	AquariumCtrls.Push(hAQ)
	AquariumBodyCtrls.Push(hAQ)
	SpecialBrushes[hAQ] := {brush: hBrushCard, text: ColorAccentBGR}
	IconTips[hAQ] := hint
	AqY += 26
	}

Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
AqStatY := AqY + 8
Gui, Add, Text, x%CX% y%AqStatY% w520 h20 vAqStatLine HwndhAC, Idle.
AquariumCtrls.Push(hAC)
AquariumBodyCtrls.Push(hAC)
SpecialBrushes[hAC] := {brush: hBrushCard, text: ColorMutedBGR}

AqNoteY := 436
Gui, Font, s8 c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y%AqNoteY% w%CARDW% h62 HwndhAC, Presses Aquariums at the top of the screen`, buys each fish food and uses it`, then closes the menu and carries on fishing.`nIt only runs between casts`, never during a minigame.`nCamera mode is forced off while this is on - it hides the Aquariums button.
AquariumCtrls.Push(hAC)
SpecialBrushes[hAC] := {brush: hBrushBG, text: ColorMutedBGR}
Gui, Font, s9 c%ColorMuted%, Segoe UI

return

AquariumAutoChanged:
GuiControlGet, AquariumAuto, 1:, AquariumAuto
GuiControl, 1:, UtilAquariumOn, % (AquariumAuto ? 1 : 0)
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

AquariumStatusTick:
if (AqBusy)
	AqLine := "Running now - " . AqStatus . "..."
else if (!AquariumAuto)
	AqLine := "Off."
else if (!MacroRunning)
	AqLine := "Waiting for the macro to start."
else if (AqNextTick = 0)
	AqLine := "Next trip: on the next cast."
else
	{
	AqLeft := (AqNextTick - A_TickCount) // 1000
	if (AqLeft < 0)
		AqLeft := 0
	AqLine := "Next trip in " . (AqLeft // 60) . "m " . Mod(AqLeft, 60) . "s."
	}
if (AqLastResult != "")
	AqLine .= "   Last trip: " . AqLastResult . "."
GuiControl, 1:, AqStatLine, %AqLine%
return
