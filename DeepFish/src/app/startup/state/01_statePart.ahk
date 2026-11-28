
gosub, EnsureConfigFiles
gosub, LoadSettingsFile
gosub, LoadActiveProfile

MacroRunning := false
MacroPaused := false
NoteHoldAt := 0
NoteNeeded := false
NoteFresh := true
NoteBlitAt := 0
NoteRefreshMs := 55
NoteMissAt := 0
NoteMissN := 0
TargetIsNote := false
NoteAcc := 0
CastHolding := false
MgInPlay := false
MacroPreview := false
RunKeysArmed := false
BarLostAt := 0
BarWOutFirst := 0
BarWCal := 0
SectionBuilt := {}
ControlModeDdl := 0
NoteIndep := false
NoteOriginX := 0
NoteOriginY := 0
MgScore := 0
MgConf := 0
MgSawBar := false
MgSawFish := false
MgSawArrow := false
MgLastSig := -1
MgStaticN := 0
MgStaticAt := 0
BarSizeBadN := 0
BarSizePend := 0
BarSizePendN := 0
HudBuilt := false
HudGpOk := false
HudGdipToken := 0
hHudDC := 0
hHudBM := 0
hHudOldBM := 0
pHudBits := 0
pHudGfx := 0
pHudBmp := 0
HudSurfW := 0
HudSurfH := 0
HudH := 34
HudNoteX := -1
HudNote2X := -1
HudDirty := true
HudLastKey := ""
HudPrevT := 0
BarWTrust := 0
HudWRing := []
HudWMed := 0
; ==============================================================================================
TargetSection := ""
MgBlocks := {}
MgVisible := {}
MgAllCtrls := []
AllManaged := []
VisibleCtrls := []
CtrlBaseX := {}
CtrlBaseY := {}
CtrlW := {}
CtrlH := {}
CtrlRgnR := {}
CtrlClip := {}
SbTrack := 0
SbThumb := 0
SbTrackH := 0
SbThumbH := 0
SbShown := -1
ContentTopEdge := 120
SecTopEdge := 120
DpiF := (A_ScreenDPI > 0) ? (A_ScreenDPI / 96) : 1
SecScroll := {}
SecMaxScroll := 0
DetTesting := false
CardRects := []
hRunStatus := 0
ColorListCache := {}
ColorListCacheN := 0

CMTargetKeys := ["FishColor","BarLeftColor","BarRightColor","ArrowColor","NoteColor","PerfectGreenColor","PerfectWhiteColor"]
CMTargetLabel := {FishColor: "Fish line", BarLeftColor: "Bar - left end", BarRightColor: "Bar - right end"
	, ArrowColor: "Bar arrow", NoteColor: "Falling note", PerfectGreenColor: "Cast bar - green", PerfectWhiteColor: "Cast bar - white"}
CMTargetSection := {FishColor: "Minigame", BarLeftColor: "Minigame", BarRightColor: "Minigame"
	, ArrowColor: "Minigame", NoteColor: "Minigame", PerfectGreenColor: "Cast", PerfectWhiteColor: "Cast"}
CMTargetHint := {FishColor: "The thin marker that slides along the bar —`nthe fish you are chasing."
	, BarLeftColor: "The LEFT end of the reeling bar.`nAdd every shade it takes if the bar`nchanges color as it fills."
	, BarRightColor: "The RIGHT end of the reeling bar.`nAdd every shade it takes if the bar`nchanges color as it fills."
	, ArrowColor: "The small arrow drawn inside the`nreeling bar."
	, NoteColor: "A falling note.`nPinions Aria only."
	, PerfectGreenColor: "The green perfect-cast marker on`nthe cast power bar."
	, PerfectWhiteColor: "The white fill of the cast power bar."}
CMShortLabel := {FishColor: "Fish line", BarLeftColor: "Bar left", BarRightColor: "Bar right"
	, ArrowColor: "Arrow", NoteColor: "Note", PerfectGreenColor: "Cast green", PerfectWhiteColor: "Cast white"}
CMSel := "FishColor"
CMRowMax := 9
CMTargetLabel.TryhardBarColors := "Tryhard bar"
CMTargetLabel.TryhardFishColors := "Tryhard fish"
CMTargetLabel.TryhardTrackColors := "Tryhard track"
CMTargetLabel.CastboundBarColors := "Castbound bar"
CMTargetLabel.CastboundFishColors := "Castbound sword"
CMTargetLabel.CastboundTrackColors := "Castbound track"
CMShortLabel.TryhardBarColors := "Bar"
CMShortLabel.TryhardFishColors := "Fish"
CMShortLabel.TryhardTrackColors := "Track"
CMShortLabel.CastboundBarColors := "Bar"
CMShortLabel.CastboundFishColors := "Sword"
CMShortLabel.CastboundTrackColors := "Track"
for CMk, CMv in ["TryhardBarColors","TryhardFishColors","TryhardTrackColors","CastboundBarColors","CastboundFishColors","CastboundTrackColors"]
	CMTargetSection[CMv] := "Rods"
CMTargetHint.TryhardBarColors := "Only if the bar is never picked up. Click the`nbar while the fish is inside it (bright red)`nand while it is outside (dark red)."
CMTargetHint.TryhardFishColors := "Only if the fish is never found. Click the`ndark marker that sticks out above the bar."
CMTargetHint.TryhardTrackColors := "Only if the bar is still not found. Click`nthe dark red track beside the bar."
CMTargetHint.CastboundBarColors := "Only helps if the bar looks very dark on`nyour screen. Pick the track and the sword`nfirst."
CMTargetHint.CastboundFishColors := "Only if the fish is never found. Click the`npurple sword marker. 0x5522A3 is the normal`ncolor and changes nothing."
CMTargetHint.CastboundTrackColors := "Only if the minigame is never detected.`nClick the purple track the bar slides on."
CMTargetLabel.StellarBarColors := "Stellarwave bar"
CMTargetLabel.StellarFishColors := "Stellarwave fish"
CMTargetLabel.StellarHeadColors := "Stellarwave fish head"
CMShortLabel.StellarBarColors := "Bar"
CMShortLabel.StellarFishColors := "Fish"
CMShortLabel.StellarHeadColors := "Fish head"
for CMk, CMv in ["StellarBarColors","StellarFishColors","StellarHeadColors"]
	CMTargetSection[CMv] := "Rods"
CMTargetHint.StellarBarColors := "The thin dark purple frame around the bar,`nnot the colorful inside. 0x55446D is the`nnormal color."
CMTargetHint.StellarFishColors := "The light blue line of the fish on the bar.`n0xAFDAE8 is the normal color."
CMTargetHint.StellarHeadColors := "The white note head of the fish, just above`nthe bar. 0xFFFFFF is the normal color."
gosub, CMApplyTargets
MiniTab := "Setup"
MiniTop := 162
MiniTabSetupH := 0
MiniTabColorsH := 0
FreezeActive := false
FreezeTarget := ""
FreezeMode := "add"
FreezePicked := ""
