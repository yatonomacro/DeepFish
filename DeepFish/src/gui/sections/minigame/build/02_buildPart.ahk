Y += 4
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CX% y%Y% w200 h26 Center +0x100 +0x200 gOpenColorManager HwndhC, 🎨  Color Manager  (F9)
MgAdd("notes", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 200, 26, 7)
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x412 y%Y% w316 h26 +0x200 HwndhL, Notes are hunted across the Shake search area.
MgAdd("notes", hL)
SpecialBrushes[hL] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

; -------------------------------------------------- extra colors (Tryhard Rod, Castbound)
RodColTip := "Leave empty if this rod already works for you.`n`nOnly for screens where the rod's own detection`nnever picks this up: open the Color Manager,`nPick from screen, and click it in game.`n`nThe rod's own detection still runs - these`nare added to it. Empty = nothing changes."
RodTolTip := "How closely a pixel must match one of the`nextra colors above. Leave at the default.`n`nHIGHER = more forgiving.`nTOO HIGH = scenery gets mistaken for it."
SwColTip := "Filled in with the rod's own color. Change it`nonly if this part is not picked up on your`nscreen: open the Color Manager, Pick from`nscreen, and click it in game.`n`nEmpty the box to go back to the normal color."
SwTolTip := "How closely a pixel must match the colors`nabove. Leave at the default.`n`nHIGHER = more forgiving.`nTOO HIGH = scenery gets mistaken for it."
RodColBlockDefs := [ ["trycol", [ ["Extra bar colors","TryhardBarColors","c","Click the bar while the fish is inside it`n(bright red) AND while it is outside (dark red).","e.g. 0x9E0406, 0x37080C"]
		, ["Bar tolerance","TryhardBarTol","t",""]
		, ["Extra fish colors","TryhardFishColors","c","Click the dark marker that sticks out`nabove the bar.","e.g. 0x30070C"]
		, ["Fish tolerance","TryhardFishTol","t",""]
		, ["Extra track colors","TryhardTrackColors","c","Only if the bar is still not found with its`ncolors picked: click the dark red track`njust beside the bar.","e.g. 0x1F121A"]
		, ["Track tolerance","TryhardTrackTol","t",""] ], "EXTRA COLORS  -  ONLY IF THE BAR OR FISH IS NOT PICKED UP" ]
	, ["cbcol", [ ["Extra track colors","CastboundTrackColors","c","Pick this first. Click the purple track the bar`nslides on - add a click where it runs over`nbright scenery too."]
		, ["Track tolerance","CastboundTrackTol","t",""]
		, ["Extra sword colors","CastboundFishColors","c","0x5522A3 is the normal sword color and changes`nnothing on its own. Add your own picks after it:`nclick the purple sword marker the bar chases."]
		, ["Sword tolerance","CastboundFishTol","t",""]
		, ["Extra bar colors","CastboundBarColors","c","Only helps if the bar looks very dark on your`nscreen. Click the bar."]
		, ["Bar tolerance","CastboundBarTol","t",""] ], "EXTRA COLORS  -  ONLY IF THE BAR OR SWORD IS NOT PICKED UP" ]
	, ["swcol", [ ["Bar color","StellarBarColors","c","The thin dark purple frame around the bar`n(not the colorful inside). 0x55446D is the`nnormal color.","default 0x55446D"]
		, ["Bar tolerance","StellarBarTol","t",""]
		, ["Fish color","StellarFishColors","c","The light blue line of the fish on the bar.`n0xAFDAE8 is the normal color.","default 0xAFDAE8"]
		, ["Fish tolerance","StellarFishTol","t",""]
		, ["Fish head color","StellarHeadColors","c","The white note head of the fish, just above`nthe bar. 0xFFFFFF is the normal color.","default 0xFFFFFF"]
		, ["Fish head tolerance","StellarHeadTol","t",""] ], "STELLARWAVE COLORS  -  ONLY IF THE BAR OR FISH IS NOT PICKED UP"
		, "Filled in with the rod's own colors. Empty a box to go back to its normal color.", SwColTip, SwTolTip ] ]
for RcI, RcD in RodColBlockDefs
	{
	RcName := RcD[1]
	RcRows := RcD[2]
	RcHead := RcD[3]
	MgBlockOpen(RcName, 204, 94 + RcRows.MaxIndex() * RH)
	Y := 218
	Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
	Gui, Add, Text, x%CX% y%Y% w520 h16 HwndhL, %RcHead%
	MgAdd(RcName, hL)
	Y += 18
	Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
	RcSub := (RcD.Length() >= 4) ? RcD[4] : "Empty = the rod's own detection, exactly as before. These are added on top of it."
	Gui, Add, Text, x%CX% y%Y% w520 h16 HwndhL, %RcSub%
	MgAdd(RcName, hL)
	SpecialBrushes[hL] := {brush: hBrushCard, text: ColorMutedBGR}
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	Y += 22
	for RcJ, d in RcRows
		{
		lbl := d[1]
		var := d[2]
		Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
		MgAdd(RcName, hL)
		SpecialBrushes[hL] := {brush: hBrushCard, text: ColorYellowBGR}
		if (d[3] = "c")
			{
			Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gColorFieldChanged HwndhC, % %var%
			MgAdd(RcName, hC)
			ThemedCtrls.Push(hC)
			if (d.Length() >= 5 and d[5] != "")
				DllCall("SendMessage", "Ptr", hC, "UInt", 0x1501, "Ptr", 1, "WStr", d[5])
			swVal := Format("{:06X}", ColMain(%var%))
			if (!ColCount(%var%))
				swVal := "202020"
			Gui, Add, Progress, x%SWX% y%Y% w%SWW% h20 v%var%Swatch Background%swVal% HwndhS, 0
			MgAdd(RcName, hS)
			RcTip := d[4] . "`n`n" . ((RcD.Length() >= 5) ? RcD[5] : RodColTip)
			}
		else
			{
			Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
			MgAdd(RcName, hC)
			ThemedCtrls.Push(hC)
			RcTip := (RcD.Length() >= 6) ? RcD[6] : RodTolTip
			}
		Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
		Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
		Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
		MgAdd(RcName, hQ)
		IconTips[hQ] := RcTip
		Y += RH
		}
	Y += 4
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%CX% y%Y% w200 h26 Center +0x100 +0x200 gOpenColorManager HwndhC, 🎨  Color Manager  (F9)
	MgAdd(RcName, hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
	RoundCtrl(hC, 200, 26, 7)
	Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
	Gui, Add, Text, x412 y%Y% w316 h26 +0x200 HwndhL, Pick from screen, then click that part in game.
	MgAdd(RcName, hL)
	SpecialBrushes[hL] := {brush: hBrushCard, text: ColorMutedBGR}
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	}

; ------------------------------------------------------------------- Halibut Harpoon
MgBlockOpen("halicol", 204, 50)
Y := 219
HaliChk := HalibutPlayMinigame ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vHalibutPlayMinigame %HaliChk% gHalibutPlayChanged HwndhC, Play minigame
MgAdd("halicol", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorYellowBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
MgAdd("halicol", hQ)
IconTips[hQ] := "ON - the bar goes for the exclamation mark`nwhen it appears (the harpoon minigame).`n`nOFF - the bar stays on the fish line the whole`ntime and ignores the exclamation mark."

; ------------------------------------------------------------------- Stellarwave Melody
MgBlockOpen("stellar", 204, 102)
Y := 219
SwChk := SwClickSigns ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vSwClickSigns %SwChk% gSwClickChanged HwndhC, Click the signs
MgAdd("stellar", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorYellowBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
MgAdd("stellar", hQ)
IconTips[hQ] := "ON - clicks the zodiac signs on the bar in the`norder shown above it, while it keeps reeling.`n`nOFF - only reels. Turn it off if the clicks make`nyour fights worse."
Y += RH
SwFastChk := SwFastClicks ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vSwFastClicks %SwFastChk% gSwFastChanged HwndhC, Fast sign clicks
MgAdd("stellar", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorYellowBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
MgAdd("stellar", hQ)
IconTips[hQ] := "ON - clicks each sign as soon as it appears,`nwith a shorter click, so the signs go faster.`n`nOFF - waits until each sign is fully drawn`nbefore clicking. Slower, the careful way.`n`nTurn it off if signs get missed or the wrong`nsign gets clicked."
Y += RH
SwRetryChk := SwRetryClicks ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vSwRetryClicks %SwRetryChk% gSwRetryChanged HwndhC, Retry failed clicks
MgAdd("stellar", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorYellowBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
MgAdd("stellar", hQ)
IconTips[hQ] := "ON - keeps trying a sign whose click did not go`nthrough, up to 3 more times a moment apart, and`nclicks a sign that does not look like the one it`nexpects instead of stopping (not when several`nsigns appeared at once).`n`nOFF - fewer retries, and a sign that does not`nlook right stops the sign clicks until the next`nsigns appear.`n`nTurn it off if it starts clicking wrong signs."

; ------------------------------------------------------------------- Requiem reel limits
MgBlockOpen("reel", 204, 70)
ReelFieldDefs := [ ["Min hold (ms)","ReelMinHold"
	, "Once the macro presses the mouse it will not`nrelease for at least this long.`n`nRaise it if the reel keeps snapping.`nToo high = sluggish, overshoots the fish."]
	, ["Min release (ms)","ReelMinRelease"
	, "Once the macro releases it will not press again`nfor at least this long.`n`nRaise it if the reel keeps snapping.`nToo high = sluggish, falls behind the fish."] ]
Y := 216
for i, d in ReelFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	MgAdd("reel", hL)
	SpecialBrushes[hL] := {brush: hBrushCard, text: ColorYellowBGR}
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	MgAdd("reel", hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd("reel", hQ)
	IconTips[hQ] := hint
	Y += RH
	}
