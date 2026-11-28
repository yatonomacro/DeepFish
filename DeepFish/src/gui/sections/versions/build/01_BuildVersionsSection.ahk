
;====================================================================================================;

BuildVersionsSection:

VersionNotes := []
VersionNotes.Push(["Version 1.2.0", ["Added Black Fairy"
	, "Added Recordbreaker"
	, "Fixed Halibut Harpoon not detecting on some resolutions"]])
VersionNotes.Push(["Version 1.1.7", ["Fixed Dreambreaker"
	, "Made Stellarwave Melody WAY faster"]])
VersionNotes.Push(["Version 1.1.6", ["Made Stellarwave Melody a lot lot lot lot lot faster"]])
VersionNotes.Push(["Version 1.1.5", ["Fixed Stellarwave Melody"
	, "Made Stellarwave Melody click signs faster"]])
VersionNotes.Push(["Version 1.1.4", ["Added Stellarwave Melody"
	, "Added extra configurability to Castbound & Tryhard Rod"
	, "Added Play Minigame option in Halibut Harpoon"
	, "Added extra option for a 3rd totem"
	, "Fixed Bellonas Waraxe"
	, "Fixed Tranquility"
	, "Fixed Auto Totem"
	, "Fixed Bugs"]])
VersionNotes.Push(["Version 1.0.4", ["Added Verdant Oath"
	, "Added Tryhard Rod"
	, "Fixed Noiseform"
	, "Fixed Auto Totems"]])
VersionNotes.Push(["Version 1.0.3", ["Improved Pinions Aria Tracking"]])
VersionNotes.Push(["Version 1.0.2", ["Added Splitbranch Twig"
	, "Fixed the bar giving up mid-minigame"
	, "Improved perfect casting"
	, "Improved minigame start and end detection"
	, "Improved tracking when the fish leaves the bar"
	, "Smoother overlay"
	, "Updates now install automatically"
	, "Removed Click shake mode"]])
VersionNotes.Push(["Version 1.0.1", ["Fixed Castbound"
	, "Improved Pinions Aria note tracking"]])
VersionNotes.Push(["Version 1.0.0", ["Added Remembrance Rod"
	, "Added Castbound Rod"
	, "Added MiguRod"
	, "Added Halibut Harpoon Rod"
	, "Added Color Manager"
	, "Added Auto Update"
	, "Updated FAQ"
	, "Fixed Bugs"]])

Gui, Font, s13 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w%CARDW% h30 HwndhC, Versions
VersionsCtrls.Push(hC)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y152 w%CARDW% h18 HwndhC, What changed in each update.
VersionsCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorMutedBGR}

VerY := 180
for vi, vn in VersionNotes
	{
	VerCardH := 44 + (vn[2].Length() * 20) + 10
	hC := AddPanel(CARDX, VerY, CARDW, VerCardH)
	VersionsCtrls.Push(hC)
	Gui, Font, s11 Bold cFFFFFF, Segoe UI
	VerTY := VerY + 12
	Gui, Add, Text, x%CX% y%VerTY% w%TXW% h24 HwndhC, % vn[1]
	VersionsCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
	Gui, Font, s9 Norm cFFFFFF, Segoe UI
	VerLY := VerY + 44
	for li, ln in vn[2]
		{
		Gui, Add, Text, x%CX% y%VerLY% w%TXW% h20 0x80 HwndhC, % "•  " . ln
		VersionsCtrls.Push(hC)
		SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
		VerLY += 20
		}
	VerY += VerCardH + 10
	}
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

return
