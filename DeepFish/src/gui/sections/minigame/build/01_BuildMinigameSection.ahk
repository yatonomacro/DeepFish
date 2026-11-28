
;====================================================================================================;
;====================================================================================================;

BuildMinigameSection:


MgBlocks := {}

; ------------------------------------------------- detection mode, special rod, edge fallback
MgBlockOpen("mode", 120, 90)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y130 w%TXW% h16 HwndhL, DETECTION
MgAdd("mode", hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 152
Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Detection mode:
MgAdd("mode", hL)
ControlModeChoice := (ControlMode = "Manual") ? 1 : ((ControlMode = "Lines") ? 3 : 2)
Gui, Add, DropDownList, x%IX% y%Y% w%IW% h100 vControlMode gControlModeChanged Choose%ControlModeChoice% HwndhC, Manual|Precision|Lines
ControlModeDdl := hC
MgAdd("mode", hC)
ThemedCtrls.Push(hC)
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
MgAdd("mode", hQ)
IconTips[hQ] := "How the macro steers the bar.`n`nPRECISION - looks at the bar every frame and`nre-decides instantly. It also tracks how fast`nthe fish is MOVING, so it aims where the fish`nis going. Almost no tuning needed.`n`nLINES - reads the bar's EDGES instead of`nmatching colors, so your color picks do not`nmatter at all.`n`nMANUAL - presses the mouse for a calculated`nnumber of milliseconds, then brakes. You tune`nthe timings yourself with multipliers."

Y += RH
Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Special rod (use default skin):
MgAdd("mode", hL)
SpecialBrushes[hL] := {brush: hBrushCard, text: ColorRedBGR}
SpecialRodChoice := (SpecialRod = "Pinions Aria") ? 2 : ((SpecialRod = "Requiem") ? 3 : ((SpecialRod = "Darkheart") ? 4 : ((SpecialRod = "Bellona's Waraxe") ? 5 : ((SpecialRod = "Dreambreaker") ? 6 : ((SpecialRod = "Tranquility") ? 7 : ((SpecialRod = "Noiseform") ? 8 : ((SpecialRod = "Verdant Oath") ? 9 : ((SpecialRod = "Lullaby") ? 10 : ((SpecialRod = "Castbound") ? 11 : ((SpecialRod = "Remembrance") ? 12 : ((SpecialRod = "MiguRod") ? 13 : ((SpecialRod = "Halibut Harpoon") ? 14 : ((SpecialRod = "Splitbranch Twig") ? 15 : ((SpecialRod = "Tryhard Rod") ? 16 : ((SpecialRod = "Stellarwave Melody") ? 17 : ((SpecialRod = "Black Fairy") ? 18 : ((SpecialRod = "Recordbreaker") ? 19 : 1)))))))))))))))))
Gui, Add, DropDownList, x%IX% y%Y% w%IW% h320 vSpecialRod gSpecialRodChanged Choose%SpecialRodChoice% HwndhC, None|Pinions Aria|Requiem|Darkheart|Bellona's Waraxe|Dreambreaker|Tranquility|Noiseform|Verdant Oath|Lullaby|Castbound|Remembrance|MiguRod|Halibut Harpoon|Splitbranch Twig|Tryhard Rod|Stellarwave Melody|Black Fairy|Recordbreaker
MgAdd("mode", hC)
ThemedCtrls.Push(hC)
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
MgAdd("mode", hQ)
IconTips[hQ] := "Extra behaviour for rods with their own`nmechanics.`n`nUse the DEFAULT rod skin. Other skins`nchange how the bar looks and break detection.`n`nSPLITBRANCH TWIG - clicks one of the two fish`nwhen the rod asks you to choose. The minigame`nitself is unchanged.`n`nSTELLARWAVE MELODY - clicks the zodiac signs on`nthe bar in the order shown above it, then reels`nas normal. Keep the cursor free (no shift lock`nor first person).`n`nBLACK FAIRY - presses Space when the knife`nneedle reaches the star. Reels as normal.`n`nRECORDBREAKER - presses F when the needle`ncrosses the yellow part. Reels as normal."

; -------------------------------------------------------------------------------- bar colors
MgBlockOpen("colors", 204, 276)
Y := 220
ColorFieldDefs := [ ["Fish line color","FishColor","FishColorSwatch"
	, "The thin marker that slides along the bar."]
	, ["Bar left-end color","BarLeftColor","BarLeftColorSwatch"
	, "The LEFT end of the reeling bar.`n`nEach entry holds a LIST - if the bar changes`nshade as it fills, add every shade its left`nend takes."]
	, ["Bar right-end color","BarRightColor","BarRightColorSwatch"
	, "The RIGHT end of the reeling bar.`n`nEach entry holds a LIST - if the bar changes`nshade as it fills, add every shade its right`nend takes."]
	, ["Bar arrow color","ArrowColor","ArrowColorSwatch"
	, "The small arrow drawn inside the reeling bar."] ]

for i, d in ColorFieldDefs
	{
	lbl := d[1]
	var := d[2]
	sw := d[3]
	hint := d[4]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	MgAdd("colors", hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gColorFieldChanged HwndhC, % %var%
	MgAdd("colors", hC)
	ThemedCtrls.Push(hC)
	swVal := Format("{:06X}", ColMain(%var%))
	if (!ColCount(%var%))
		swVal := "202020"
	Gui, Add, Progress, x%SWX% y%Y% w%SWW% h20 v%sw% Background%swVal% HwndhS, 0
	MgAdd("colors", hS)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd("colors", hQ)
	IconTips[hQ] := hint
	Y += RH
	}

MiniColorFieldDefs := [ ["Bar color tolerance","BarColorTolerance"
	, "How closely the picked colors must match.`n`nHIGHER = more forgiving.`nTOO HIGH = matches the wrong thing.`n`nBefore pushing this up, add the extra shade`nas another color in the Color Manager - that`nis far safer than a wide tolerance."]
	, ["Fish line tolerance","FishBarColorTolerance"
	, "How closely a pixel must match the fish line`ncolor to count as the fish.`n`nHIGHER = more forgiving. Raise this if the`nminigame is never detected.`nTOO HIGH = scenery gets mistaken for the fish."]
	, ["Arrow tolerance","ArrowColorTolerance"
	, "How closely the arrow's color must match.`n`nHIGHER = more forgiving (good if the rod`nshifts hue or the screen shakes).`nTOO HIGH = matches the wrong thing."] ]

for i, d in MiniColorFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	MgAdd("colors", hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	MgAdd("colors", hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd("colors", hQ)
	IconTips[hQ] := hint
	Y += RH
	}

Y += 4
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CX% y%Y% w200 h26 Center +0x100 +0x200 gOpenColorManager HwndhC, 🎨  Color Manager  (F9)
MgAdd("colors", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 200, 26, 7)
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x412 y%Y% w316 h26 +0x200 HwndhL, Every entry holds a LIST — add each shade.
MgAdd("colors", hL)
SpecialBrushes[hL] := {brush: hBrushCard, text: ColorMutedBGR}

Y += 30
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CX% y%Y% w200 h26 Center +0x100 +0x200 gMgRestoreDefaults HwndhC, ↺  Restore defaults
MgAdd("colors", hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 200, 26, 7)
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x412 y%Y% w316 h26 +0x200 HwndhL, Resets Setup and every Color Manager color.
MgAdd("colors", hL)
SpecialBrushes[hL] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

; --------------------------------------------------------------------- falling notes (Pinions)
MgBlockOpen("notes", 204, 162)
Y := 220
Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Note color:
MgAdd("notes", hL)
SpecialBrushes[hL] := {brush: hBrushCard, text: ColorYellowBGR}
Gui, Add, Edit, x%IX% y%Y% w%IW% h20 vNoteColor gColorFieldChanged HwndhC, % NoteColor
MgAdd("notes", hC)
ThemedCtrls.Push(hC)
swVal := Format("{:06X}", ColMain(NoteColor))
if (!ColCount(NoteColor))
	swVal := "202020"
Gui, Add, Progress, x%SWX% y%Y% w%SWW% h20 vNoteColorSwatch Background%swVal% HwndhS, 0
MgAdd("notes", hS)
Y += RH

NoteFieldDefs := [ ["Note tolerance","NoteColorTolerance"
	, "Leave at 15.`n`nPink note line missing while notes fall:`nraise to 18-22.`n`nFish icon getting marked as a note:`nlower to 10-12.`n`nCapped at 25."]
	, ["Note priority","NoteBias"
	, "Leave at 100.`n`nPinions Aria: losing fish while the bar is away`non a note: lower to 80 (keeps 22 % progress in`nhand before leaving) or 60 (keeps 32 %).`n0 = ignore notes.`n`nThe bar only leaves the fish for a note when`nthe progress can afford it. Notes it can catch`nwithout leaving the fish are always taken.`n`nOther rods: 100 = go straight to the note,`n0 = track the fish only."]
	, ["Resonance hand-off (px)","NoteHandoff"
	, "Resonance state only.`n`nHow many pixels BEFORE a note lands to start`nmoving to the next note behind it.`n`nHIGHER = leaves early, reaches the second note`nin time but can drop the first.`n0 = never leave early (old behaviour)."] ]

for i, d in NoteFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	MgAdd("notes", hL)
	SpecialBrushes[hL] := {brush: hBrushCard, text: ColorYellowBGR}
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	MgAdd("notes", hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd("notes", hQ)
	IconTips[hQ] := hint
	Y += RH
	}
