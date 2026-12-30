;====================================================================================================;
;
;   DeepFish BETA
;   Copyright (c) 2026 Yato. All rights reserved.
;
;   YOU MAY:
;     - Use this macro for your own personal use.
;     - Read the source and reuse PARTS of it in your own projects, provided that "Yato" is
;       credited visibly somewhere in that project's user interface.
;
;   YOU MAY NOT:
;     - Redistribute this macro, modified or unmodified, in whole or in substantial part.
;     - Publish a modified build of it, or present it as your own work.
;     - Remove, hide or alter the credits shown in the About tab.
;     - Sell it, or put it behind payment, subscription or paid access of any kind.
;
;   PORTIONS FROM OTHER PROJECTS
;     Precision/Lines mode's control method (PD steering with velocity tracking and stopping
;     distance) is adapted from IRUS IDIOTPROOF, IRUS COMET by AsphaltCake.
;       Source:  https://www.youtube.com/@AsphaltCake
;     Those portions remain subject to AsphaltCake's own terms, which permit sharing
;     modifications with attribution. The restrictions above apply to Yato's original work
;     and cannot and do not override AsphaltCake's terms for their part.
;
;     Changes made to that method in this macro: reimplemented in AutoHotkey v1; driven by
;     this macro's own GDI capture and color-calibration code; extended with an arrow-based
;     fallback for when the bar itself is not visible.
;
;   NO WARRANTY
;     Provided "as is", without warranty of any kind. Automating a game may breach its rules.
;     You use this at your own risk, and the author accepts no responsibility for any
;     consequence to your account.
;
;====================================================================================================;

#SingleInstance Force
#MaxThreadsPerHotkey 2

DFBetaVersion := "1.2.2"

setkeydelay, -1
setmousedelay, -1
setbatchlines, -1
SetTitleMatchMode 2

CoordMode, Tooltip, Relative
CoordMode, Pixel, Client
CoordMode, Mouse, Client


DllCall("QueryPerformanceFrequency", "Int64*", QpcFreq)
if (!QpcFreq)
	QpcFreq := 10000000
LineHitsFn()
OnExit("RodKeyExit")


ProfilesDir := A_ScriptDir . "\Profiles"
SettingsFile := A_ScriptDir . "\Settings.ini"
DefaultProfileFile := ProfilesDir . "\Default.ini"

ProfileFields := []
ProfileFields.Push( ["General","AutoLowerGraphics","true","bool"]
                  , ["General","AutoGraphicsDelay","50","num"]
                  , ["General","AutoZoomInCamera","true","bool"]
                  , ["General","AutoZoomDelay","50","num"]
                  , ["General","AutoEnableCameraMode","true","bool"]
                  , ["General","AutoCameraDelay","5","num"]
                  , ["General","AutoLookDownCamera","true","bool"]
                  , ["General","AutoLookDelay","200","num"]
                  , ["General","AutoBlurCamera","false","bool"]
                  , ["General","AutoBlurDelay","50","num"]
                  , ["General","RestartDelay","1000","num"]
                  , ["General","HoldRodCastDuration","1000","num"]
                  , ["General","WaitForBobberDelay","1000","num"]
                  , ["General","NavigationKey","\","str"]
                  , ["General","RodSlotKey","1","str"]
                  , ["General","BagSlotKey","2","str"]
                  , ["General","UnstickAfter","2","num"] )
ProfileFields.Push( ["Cast","CastMode","Normal","castmode"]
                  , ["Cast","PerfectGreenColor","0x60AA4A","str"]
                  , ["Cast","PerfectWhiteColor","0xFFFEF3","str"]
                  , ["Cast","PerfectGreenTolerance","0","num"]
                  , ["Cast","PerfectWhiteTolerance","0","num"]
                  , ["Cast","PerfectFailTimeout","20","num"]
                  , ["Cast","PerfectReleaseTiming","0","num"]
                  , ["Cast","PerfectWaitCycles","1","num"] )
ProfileFields.Push( ["Shake","ShakeMode","Navigation","shakemode"]
                  , ["Shake","FishBarColorTolerance","3","num"]
                  , ["Shake","ShakeAreaLeftPct","21","num"]
                  , ["Shake","ShakeAreaRightPct","79","num"]
                  , ["Shake","ShakeAreaTopPct","25","num"]
                  , ["Shake","ShakeAreaBottomPct","88","num"]
                  , ["Shake","NavigationShakeFailsafe","30","num"]
                  , ["Shake","NavigationSpamDelay","10","num"] )
ProfileFields.Push( ["Minigame","ControlMode","Precision","controlmode"]
                  , ["Minigame","BarCalculationFailsafe","60","num"]
                  , ["Minigame","FishColor","0x434B5B","str"]
                  , ["Minigame","BarLeftColor","0xF1F1F1","str"]
                  , ["Minigame","BarRightColor","0xF1F1F1","str"]
                  , ["Minigame","BarColorTolerance","3","num"]
                  , ["Minigame","ArrowColor","0x848587","str"]
                  , ["Minigame","ArrowColorTolerance","3","num"]
                  , ["Minigame","StabilizerLoop","10","num"]
                  , ["Minigame","SideBarRatio","0.8","num"]
                  , ["Minigame","SideBarWaitMultiplier","4.5","num"]
                  , ["Minigame","SpecialRod","None","specialrod"]
                  , ["Minigame","RemembranceMode","Living","remembrancemode"]
                  , ["Minigame","NoteColor","0xB2CFFF","str"]
                  , ["Minigame","NoteColorTolerance","15","num"]
                  , ["Minigame","NoteBias","100","num"]
                  , ["Minigame","NoteRegionHeight","1000","num"]
                  , ["Minigame","NoteHandoff","50","num"]
                  , ["Minigame","LullRadiusPct","16","num"]
                  , ["Minigame","LullPivotUp","26","num"]
                  , ["Minigame","LullLightLum","90","num"]
                  , ["Minigame","LullArmDelta","45","num"]
                  , ["Minigame","LullTrigPct","10","num"]
                  , ["Minigame","LullClearMs","100","num"]
                  , ["Minigame","LullMinDeg","4","num"]
                  , ["Minigame","ReelMinHold","200","num"]
                  , ["Minigame","ReelMinRelease","200","num"]
                  , ["Minigame","ManiaLead","45","num"] )
ProfileFields.Push( ["Rods","TryhardBarColors","","str"]
				  , ["Rods","TryhardBarTol","20","num"]
				  , ["Rods","TryhardFishColors","","str"]
				  , ["Rods","TryhardFishTol","14","num"]
				  , ["Rods","TryhardTrackColors","","str"]
				  , ["Rods","TryhardTrackTol","20","num"]
				  , ["Rods","CastboundBarColors","","str"]
				  , ["Rods","CastboundBarTol","20","num"]
				  , ["Rods","CastboundFishColors","0x5522A3","str"]
				  , ["Rods","CastboundFishTol","20","num"]
				  , ["Rods","CastboundTrackColors","","str"]
				  , ["Rods","CastboundTrackTol","20","num"]
				  , ["Rods","HalibutPlayMinigame","true","bool"]
				  , ["Rods","SwClickSigns","true","bool"]
				  , ["Rods","SwFastClicks","false","bool"]
				  , ["Rods","SwRetryClicks","false","bool"]
				  , ["Rods","StellarBarColors","0x55446D","str"]
				  , ["Rods","StellarBarTol","26","num"]
				  , ["Rods","StellarFishColors","0xAFDAE8","str"]
				  , ["Rods","StellarFishTol","22","num"]
				  , ["Rods","StellarHeadColors","0xFFFFFF","str"]
				  , ["Rods","StellarHeadTol","30","num"]
				  , ["Rods","FairyKeyMs","0","num"]
				  , ["Rods","RecordKeyMs","0","num"]
				  , ["Rods","FairyKey","Shift","rodkey"]
				  , ["Rods","RecordKey","Shift","rodkey"] )
ProfileFields.Push( ["Tuning","StableRightMultiplier","2.1","num"]
                  , ["Tuning","StableRightDivision","1.4","num"]
                  , ["Tuning","StableLeftMultiplier","1.1","num"]
                  , ["Tuning","StableLeftDivision","1.0","num"]
                  , ["Tuning","UnstableRightMultiplier","2.4","num"]
                  , ["Tuning","UnstableRightDivision","1.5","num"]
                  , ["Tuning","UnstableLeftMultiplier","1.3","num"]
                  , ["Tuning","UnstableLeftDivision","1.1","num"]
                  , ["Tuning","RightAnkleBreakMultiplier","1","num"]
                  , ["Tuning","LeftAnkleBreakMultiplier","0.9","num"]
                  , ["Tuning","Kp","0.5","num"]
                  , ["Tuning","Kd","0.3","num"]
                  , ["Tuning","VelocitySmoothing","0.2","num"]
                  , ["Tuning","StoppingDistanceMultiplier","3.0","num"] )
ProfileFields.Push( ["Keeper","KeeperAuto","false","bool"]
                  , ["Keeper","KeeperEveryCatches","20","num"]
                  , ["Keeper","KeeperRecharges","1","num"]
                  , ["Keeper","KeeperRelicKey","","str"]
                  , ["Keeper","KeeperInvKey","g","str"]
                  , ["Keeper","KeeperEnchantX","0","num"]
                  , ["Keeper","KeeperEnchantY","0","num"]
                  , ["Keeper","KeeperConfirmX","0","num"]
                  , ["Keeper","KeeperConfirmY","0","num"]
                  , ["Keeper","KeeperBetweenDelay","2000","num"]
                  , ["Keeper","KeeperStepDelay","100","num"]
                  , ["Keeper","KeeperOpenDelay","100","num"] )
ProfileFields.Push( ["Aquarium","AquariumAuto","false","bool"]
                  , ["Aquarium","AquariumEveryMin","63","num"]
                  , ["Aquarium","AquariumFoodCount","12","num"]
                  , ["Aquarium","AquariumMaxBuys","8","num"]
                  , ["Aquarium","AquariumStepDelay","320","num"]
                  , ["Aquarium","AquariumOpenDelay","1500","num"]
                  , ["Aquarium","AquariumScrollSteps","14","num"] )
ProfileFields.Push( ["Totem","TotemAuto","false","bool"]
                  , ["Totem","TotemPollSec","20","num"]
                  , ["Totem","TotemActDelay","2500","num"]
                  , ["Totem","TotemKeySundial","","str"]
                  , ["Totem","TotemKeyClearcast","","str"]
                  , ["Totem","TotemKeyTempest","","str"]
                  , ["Totem","TotemKeyWindset","","str"]
                  , ["Totem","TotemKeySmokescreen","","str"]
                  , ["Totem","TotemKeyEclipse","","str"]
                  , ["Totem","TotemKeyAurora","","str"]
                  , ["Totem","TotemKeyStarfall","","str"]
                  , ["Totem","TotemKeyShiny","","str"]
                  , ["Totem","TotemKeySparkling","","str"]
                  , ["Totem","TotemKeyMutation","","str"]
                  , ["Totem","TotemSel1","Aurora","totemsel"]
                  , ["Totem","TotemSel2","None","totemsel"]
                  , ["Totem","TotemSel3","None","totemsel"] )

gosub, EnsureConfigFiles
gosub, LoadSettingsFile
gosub, LoadActiveProfile
gosub, FirstRunGate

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

HudZoneShown := false
NoteNextX := -1
NoteNextY := -1
NoteLockY := -1
BarLiveL := -1
BarLiveR := -1
BarLiveMiss := 0
BarWLive := -1
BarLiveOnlyAt := 0
BarWidthTrusted := true
BarWOutN := 0
CastBarL := -1
CastBarW := 0
CastFishX := -1
CastScanned := false
CastBlindN := 0
CastPrevL := -1
CastPrevW := -1
CastPrevF := -1
CastSameN := 0
CastSameT := 0
CastStatic := false
RemWhiteX := -1
RemBlackX := -1
RemTargetX := -1
CtrAcc := 0
CtrBias := 0
RemScanned := false
RemFound := false
RemBarScanned := false
RemBarFound := false
RemBarL := -1
RemBarW := 0
RemBarRing := []
MiguFishX := -1
MiguLastX := -1
MiguScanned := false
MiguFound := false
MiguBarScanned := false
MiguBarFound := false
MiguBarL := -1
MiguBarW := 0
TryScanned := false
TryFound := false
TryFishX := -1
TryBarL := -1
TryBarW := 0
if (RemembranceMode = "")
	RemembranceMode := "Living"
CastFound := false
NoteHoldX := -1
LullShift := 0
LullShiftN := 0
LullStartT := 0
LullReset()
NoteAllX := []
NoteAllY := []
NoteAllN := 0
TotemEvt := []
TotemCool := {}
TotemAssume := {}
TotemAssumeMiss := {}
TotemAssumeSlot := {}
TotemAssumeCnt := {}
TotemAssumeSrc := {}
TotemAssumeAt := {}
TotemTaken := {}
TotemLastPop := ""
TotemLastPopSigs := ""
TotemLastPopUntil := 0
TotemCyclePopped := ","
TotemCheckNo := 0
TotemTime := ""
TotemWeather := ""
AqNextTick := 0
KbCatches := 0
KbBusy := false
KbStatus := "idle"
KbLastResult := ""
AqBusy := false
AqHoverOk := false
AqStatus := "idle"
AqLastResult := ""
AqBtnN := 0
AqBtnCX := []
AqBtnCY := []
AqBtnKind := []
AqBuys := 0
AqUses := 0
AqCardPitch := 0
TotemEvents := ""
TotemEvtSigs := ""
TotemDbg := ""
TotemLastCheck := 0
TotemWantTime := ""
WhStartTick := 0
WhCatches := 0
WhLastCatchTick := 0
WhLastSummary := 0
WhStalled := false
PausedMs := 0
AutoRefocus := true
LastAutoStop := 0
PCLastGoodY := -1
HotkeysArmed := false
CastFailCount := 0
DarkHoldN := 0
DarkFlashing := false
TqResetAll()
BelPrevF := [0,0]
BelPrevB := [0,0]
BelPrevT := [0,0]
BelVel := [0,0]
BelBVel := [0,0]
BelDown := [false,false]
BelSide := [0,0]
BelAcc := [0,0]
BelBias := [0,0]
BelA := [0,0]
BelB := [0,0]
BelF := [-1,-1]
BelOK := [false,false]
DutyAvg := 0.5
DarkAcc := 0
settimer, HotkeyWatch, 500

Hotkey, % "$" . StartStopKey, HotkeyToggle, Off
Hotkey, % "$" . ReloadKey, HotkeyReload, Off
Hotkey, % "$" . ExitKey, HotkeyExit, Off
ForceReEquip := false
RodEquippedOnce := false
Hotkey, $F9, FreezePickHotkey, On

Menu, Tray, Tip, DeepFish BETA
Menu, Tray, Add, Show DeepFish, ShowGuiFromTray
Menu, Tray, Default, Show DeepFish
Menu, Tray, Click, 1

gosub, BuildGui

return

;====================================================================================================;

ResolveRoblox:
RobloxHwnd := 0
WinGet, RobloxHwnd, ID, ahk_exe RobloxPlayerBeta.exe
if (!RobloxHwnd)
	{
	SetTitleMatchMode, 3
	WinGet, RobloxHwnd, ID, Roblox
	SetTitleMatchMode, 2
	}
return

;====================================================================================================;

Calculations:
if (!RobloxHwnd)
	gosub, ResolveRoblox
RobloxClientRect(RobloxHwnd, WindowLeft, WindowTop, WindowWidth, WindowHeight)

AqNavX := (WindowWidth // 2) + 101
AqNavY := 29

CameraCheckLeft := WindowWidth/2.8444
CameraCheckRight := WindowWidth/1.5421
CameraCheckTop := WindowHeight/1.28
CameraCheckBottom := WindowHeight

ClickShakeLeft := WindowWidth * ClampPct(ShakeAreaLeftPct, 0, 99) / 100
ClickShakeRight := WindowWidth * ClampPct(ShakeAreaRightPct, 1, 100) / 100
ClickShakeTop := WindowHeight * ClampPct(ShakeAreaTopPct, 0, 99) / 100
ClickShakeBottom := WindowHeight * ClampPct(ShakeAreaBottomPct, 1, 100) / 100
if (ClickShakeRight <= ClickShakeLeft)
	ClickShakeRight := ClickShakeLeft + 1
if (ClickShakeBottom <= ClickShakeTop)
	ClickShakeBottom := ClickShakeTop + 1

if (SpecialRod = "Bellona's Waraxe")
	{
	FishBarLeft := WindowWidth * 0.05
	FishBarRight := WindowWidth * 0.95
	}
else
	{
	FishBarLeft := WindowWidth/3.3160
	FishBarRight := WindowWidth/1.4317
	}
FishBarTop := WindowHeight/1.1871
FishBarBottom := WindowHeight/1.1512

if (SpecialRod = "Remembrance")
	{
	FishBarTop := WindowHeight/1.2318
	FishBarBottom := WindowHeight/1.1862
	}
if (SpecialRod = "Stellarwave Melody")
	{
	FishBarLeft := WindowWidth * 0.22
	FishBarRight := WindowWidth * 0.78
	FishBarTop := WindowHeight * 0.795
	FishBarBottom := WindowHeight * 0.945
	}
TrackLeft := FishBarLeft
TrackRight := FishBarRight
if (SpecialRod = "Stellarwave Melody")
	{
	TrackLeft := WindowWidth * 0.245
	TrackRight := WindowWidth * 0.755
	}

FishBarTooltipHeight := WindowHeight/1.0626

gosub, SetupCapture

ResolutionScaling := 2560/WindowWidth

LookDownX := WindowWidth/2
LookDownY := WindowHeight/4

runtimeS := 0
runtimeM := 0
runtimeH := 0

TooltipX := WindowWidth/20
Tooltip1 := (WindowHeight/2)-(20*9)
Tooltip2 := (WindowHeight/2)-(20*8)
Tooltip3 := (WindowHeight/2)-(20*7)
Tooltip4 := (WindowHeight/2)-(20*6)
Tooltip5 := (WindowHeight/2)-(20*5)
Tooltip6 := (WindowHeight/2)-(20*4)
Tooltip7 := (WindowHeight/2)-(20*3)
Tooltip8 := (WindowHeight/2)-(20*2)
Tooltip9 := (WindowHeight/2)-(20*1)
Tooltip10 := (WindowHeight/2)
Tooltip11 := (WindowHeight/2)+(20*1)
Tooltip12 := (WindowHeight/2)+(20*2)
Tooltip13 := (WindowHeight/2)+(20*3)
Tooltip14 := (WindowHeight/2)+(20*4)
Tooltip15 := (WindowHeight/2)+(20*5)
Tooltip16 := (WindowHeight/2)+(20*6)
Tooltip17 := (WindowHeight/2)+(20*7)
Tooltip18 := (WindowHeight/2)+(20*8)
Tooltip19 := (WindowHeight/2)+(20*9)
Tooltip20 := (WindowHeight/2)+(20*10)

if (DetTesting)
	goto CalcTipsDone

tooltip, Made By Yato, %TooltipX%, %Tooltip1%, 1
tooltip, Runtime: 0h 0m 0s, %TooltipX%, %Tooltip2%, 2


if (DetTesting)
	goto CalcTipsDone
gosub, RefreshHints

if (AutoLowerGraphics == true)
	{
	tooltip, AutoLowerGraphics: true, %TooltipX%, %Tooltip8%, 8
	}
else
	{
	tooltip, AutoLowerGraphics: false, %TooltipX%, %Tooltip8%, 8
	}
	
if (AutoEnableCameraMode == true)
	{
	tooltip, AutoEnableCameraMode: true, %TooltipX%, %Tooltip9%, 9
	}
else
	{
	tooltip, AutoEnableCameraMode: false, %TooltipX%, %Tooltip9%, 9
	}
	
if (AutoZoomInCamera == true)
	{
	tooltip, AutoZoomInCamera: true, %TooltipX%, %Tooltip10%, 10
	}
else
	{
	tooltip, AutoZoomInCamera: false, %TooltipX%, %Tooltip10%, 10
	}
	
if (AutoLookDownCamera == true)
	{
	tooltip, AutoLookDownCamera: true, %TooltipX%, %Tooltip11%, 11
	}
else
	{
	tooltip, AutoLookDownCamera: false, %TooltipX%, %Tooltip11%, 11
	}
	
if (AutoBlurCamera == true)
	{
	tooltip, AutoBlurCamera: true, %TooltipX%, %Tooltip12%, 12
	}
else
	{
	tooltip, AutoBlurCamera: false, %TooltipX%, %Tooltip12%, 12
	}

tooltip, Navigation Key: "%NavigationKey%", %TooltipX%, %Tooltip14%, 14

if (ShakeMode == "Disabled")
	{
	tooltip, Shake Mode: "Disabled", %TooltipX%, %Tooltip16%, 16
	}
else
	{
	tooltip, Shake Mode: "Navigation", %TooltipX%, %Tooltip16%, 16
	}
CalcTipsDone:
return

;====================================================================================================;

runtime:
runtimeS++
if (runtimeS >= 60)
	{
	runtimeS := 0
	runtimeM++
	}
if (runtimeM >= 60)
	{
	runtimeM := 0
	runtimeH++
	}


if WinActive("ahk_id " . RobloxHwnd)
	{
	RunDbg := MacroRunning ? "Y" : "N"
	KeyDbg := HotkeysArmed ? "armed" : "OFF"
	tooltip, Runtime: %runtimeH%h %runtimeM%m %runtimeS%s | Running:%RunDbg% Keys:%KeyDbg%, %TooltipX%, %Tooltip2%, 2
	gosub, RefreshHints
	}
else
	{
	if (!CastHolding)
		send {lbutton up}
	send {rbutton up}
	send {shift up}
	RodKeyEnd()
	PrecisionDown := false
	MacroPaused := true
	PausedMs := 0
	while (MacroRunning and !WinActive("ahk_id " . RobloxHwnd))
		{
		if (!WinExist("ahk_id " . RobloxHwnd))
			{
			gosub, ResolveRoblox
			if (!RobloxHwnd)
				{
				tooltip, Waiting for the Roblox window to come back..., %TooltipX%, %Tooltip2%, 2
				sleep 1000
				continue
				}
			}
		WinActivate, ahk_id %RobloxHwnd%
		WinWaitActive, ahk_id %RobloxHwnd%, , 1
		PausedMs := PausedMs + 100
		tooltip, Reclaiming focus - Roblox was not in front, %TooltipX%, %Tooltip2%, 2
		if (!WinActive("ahk_id " . RobloxHwnd))
			sleep 100
		}
	MacroPaused := false
	if (!MacroRunning)
		goto Idle
	}
return

;====================================================================================================;

HotkeyToggle:

if (MacroRunning)
	goto ToggleMacro
if WinActive("DeepFish BETA")
	return
goto ToggleMacro

HotkeyReload:
if (MacroRunning)
	goto DoReload
if WinActive("DeepFish BETA")
	return
goto DoReload

HotkeyExit:
if (MacroRunning)
	goto DoExit
if WinActive("DeepFish BETA")
	return
goto DoExit

ToggleMacro:
if (!MacroRunning and !ReadThisAccepted)
	{
	gosub, ReadThisLockedNotice
	return
	}
if (MacroRunning)
	{
	MacroRunning := false
	MacroPreview := false
	GuiControl, 1:, StartStopDisplay, ▶ Start
	gosub, RefreshRunChip
	settimer, runtime, off
	settimer, NavigationShakeFailsafe, off
	settimer, BarCalculationFailsafe, off
	send {lbutton up}
	send {rbutton up}
	send {shift up}
	RodKeyEnd()
	StopSweepTicks := 0
	settimer, StopSweep, 25
	gosub, StopSweep
	return
	}
MacroRunning := true
LastAutoStop := 0
RodEquippedOnce := false
KbCatches := 0
KbBusy := false
AqNextTick := 0
AqBusy := false
WhStartTick := A_TickCount
WhLastSummary := A_TickCount
GuiControl, 1:, StartStopDisplay, ⏹ Stop
gosub, RefreshRunChip
goto StartMacroFlow

PreviewOrToggle:
if (MacroRunning)
	{
	gosub, ToggleMacro
	return
	}

if (!ReadThisAccepted)
	{
	gosub, ReadThisLockedNotice
	return
	}

if (LastAutoStop and (A_TickCount - LastAutoStop) < 2500)
	{
	LastAutoStop := 0
	gosub, Idle
	return
	}
LastAutoStop := 0

gosub, ResolveRoblox
if (!RobloxHwnd)
	{
	msgbox, 4144, DeepFish, Could not find the Roblox game window. Make sure Roblox is running, then try again.
	return
	}
WinActivate, ahk_id %RobloxHwnd%
WinWaitActive, ahk_id %RobloxHwnd%, , 2
WinMaximize, ahk_id %RobloxHwnd%

gosub, Calculations
MacroPreview := true
gosub, ArmHotkeys
if (!GuiKeepOpen)
	Gui, Hide

return

HotkeyWatch:
if (FreezeActive)
	return
if (!WinExist("DeepFish BETA"))
	gosub, ArmHotkeys
gosub, SyncRunKeys
return

ArmHotkeys:
if (!HotkeysArmed)
	{
	Hotkey, % "$" . StartStopKey, On
	HotkeysArmed := true
	}
gosub, SyncRunKeys
return

SyncRunKeys:
MacroLive := (HotkeysArmed or MacroRunning)
if (MacroLive and !RunKeysArmed)
	{
	Hotkey, % "$" . ReloadKey, On
	Hotkey, % "$" . ExitKey, On
	RunKeysArmed := true
	}
else if (!MacroLive and RunKeysArmed)
	{
	Hotkey, % "$" . ReloadKey, Off
	Hotkey, % "$" . ExitKey, Off
	RunKeysArmed := false
	}
return

DisarmHotkeys:
if (HotkeysArmed)
	{
	Hotkey, % "$" . StartStopKey, Off
	HotkeysArmed := false
	}
gosub, SyncRunKeys
return

DoReload:
MacroRunning := false
send {lbutton up}
send {rbutton up}
send {shift up}
RodKeyEnd()
reload

DoExit:
MacroRunning := false
send {lbutton up}
send {rbutton up}
send {shift up}
RodKeyEnd()
exitapp

;====================================================================================================;

StartMacroFlow:

TotemLastCheck := 0
TotemCool := {}
TotemLastPop := ""
WhStartTick := A_TickCount
WhCatches := 0
WhLastCatchTick := 0
WhLastSummary := A_TickCount
WhStalled := false
WhEvent("start")
settimer, WhTick, 30000
send {lbutton up}
send {rbutton up}
send {shift up}

gosub, ResolveRoblox
if (!RobloxHwnd)
	{
	MacroRunning := false
	msgbox, 4144, DeepFish, Could not find the Roblox game window. Make sure Roblox is running, then try again.
	return
	}
WinActivate, ahk_id %RobloxHwnd%
WinWaitActive, ahk_id %RobloxHwnd%, , 2
WinMaximize, ahk_id %RobloxHwnd%

gosub, Calculations
settimer, runtime, 1000

gosub, RefreshHints

tooltip, , , , 6
tooltip, , , , 10
tooltip, , , , 11
tooltip, , , , 12
tooltip, , , , 14
tooltip, , , , 16

tooltip, Current Task: AutoLowerGraphics, %TooltipX%, %Tooltip7%, 7
tooltip, F10 Count: 0/20, %TooltipX%, %Tooltip9%, 9
f10counter := 0
if (AutoLowerGraphics == true)
	{
	send {shift}
	tooltip, Action: Press Shift, %TooltipX%, %Tooltip8%, 8
	sleep %AutoGraphicsDelay%
	send {shift down}
	tooltip, Action: Hold Shift, %TooltipX%, %Tooltip8%, 8
	sleep %AutoGraphicsDelay%
	loop, 20
		{
		f10counter++
		tooltip, F10 Count: %f10counter%/20, %TooltipX%, %Tooltip9%, 9
		send {f10}
		tooltip, Action: Press F10, %TooltipX%, %Tooltip8%, 8
		sleep %AutoGraphicsDelay%
		}
	send {shift up}
	tooltip, Action: Release Shift, %TooltipX%, %Tooltip8%, 8
	sleep %AutoGraphicsDelay%
	}

tooltip, Current Task: AutoZoomInCamera, %TooltipX%, %Tooltip7%, 7
tooltip, Scroll In: 0/20, %TooltipX%, %Tooltip9%, 9
tooltip, Scroll Out: 0/1, %TooltipX%, %Tooltip10%, 10
scrollcounter := 0
if (AutoZoomInCamera == true and CastMode != "Perfect")
	{
	sleep %AutoZoomDelay%
	loop, 20
		{
		scrollcounter++
		tooltip, Scroll In: %scrollcounter%/20, %TooltipX%, %Tooltip9%, 9
		send {wheelup}
		tooltip, Action: Scroll In, %TooltipX%, %Tooltip8%, 8
		sleep %AutoZoomDelay%
		}
	send {wheeldown}
	tooltip, Scroll Out: 1/1, %TooltipX%, %Tooltip10%, 10
	tooltip, Action: Scroll Out, %TooltipX%, %Tooltip8%, 8
	ZoomSettleDelay := AutoZoomDelay*5
	sleep %ZoomSettleDelay%
	}
	
tooltip, , , , 10

tooltip, Current Task: AutoEnableCameraMode, %TooltipX%, %Tooltip7%, 7
tooltip, Right Count: 0/10, %TooltipX%, %Tooltip9%, 9
rightcounter := 0
CamModeOn := (AutoEnableCameraMode and !(TotemAuto or AquariumAuto or KeeperAuto))
if (CamModeOn == true)
	{
	PixelSearch, , , CameraCheckLeft, CameraCheckTop, CameraCheckRight, CameraCheckBottom, 0xFFFFFF, 0, Fast
	if (ErrorLevel == 0)
		{
		sleep %AutoCameraDelay%
		send {2}
		tooltip, Action: Presss 2, %TooltipX%, %Tooltip8%, 8
		sleep %AutoCameraDelay%
		send {1}
		tooltip, Action: Press 1, %TooltipX%, %Tooltip8%, 8
		sleep %AutoCameraDelay%
		send {%NavigationKey%}
		tooltip, Action: Press %NavigationKey%, %TooltipX%, %Tooltip8%, 8
		sleep %AutoCameraDelay%
		loop, 10
			{
			rightcounter++
			tooltip, Right Count: %rightcounter%/10, %TooltipX%, %Tooltip9%, 9
			send {right}
			tooltip, Action: Press Right, %TooltipX%, %Tooltip8%, 8
			sleep %AutoCameraDelay%
			}
		send {enter}
		tooltip, Action: Press Enter, %TooltipX%, %Tooltip8%, 8
		sleep %AutoCameraDelay%
		}
	}

RestartMacro:

if (!MacroRunning)
	goto Idle

if (SwPressK)
	SwPressEnd()
SwWantK := 0
RodKeyEnd()
if (SpecialRod = "Black Fairy")
	FairyReset()
if (SpecialRod = "Recordbreaker")
	RbReset()
send {lbutton up}
send {rbutton up}
if (SwPreK)
	{
	SwPreEnd("restart")
	while (SwParkAt and SwParkWait())
		sleep 5
	}

if (KeeperAuto and !KbBusy and KbCatches >= Round(KeeperEveryCatches))
	gosub, KeeperRun

if (!MacroRunning)
	goto Idle

if (AquariumAuto and !AqBusy and (AqNextTick = 0 or A_TickCount >= AqNextTick))
	gosub, AquariumRun

if (!MacroRunning)
	goto Idle

tooltip, , , , 9

tooltip, Current Task: AutoLookDownCamera, %TooltipX%, %Tooltip7%, 7
if (AutoLookDownCamera == true)
	{
	send {rbutton up}
	sleep %AutoLookDelay%
	mousemove, LookDownX, LookDownY
	tooltip, Action: Position Mouse, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	send {rbutton down}
	tooltip, Action: Hold Right Click, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	DllCall("mouse_event", "UInt", 0x01, "UInt", 0, "UInt", 10000)
	tooltip, Action: Move Mouse Down, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	send {rbutton up}
	tooltip, Action: Release Right Click, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	mousemove, LookDownX, LookDownY
	tooltip, Action: Position Mouse, %TooltipX%, %Tooltip8%, 8
	sleep %AutoLookDelay%
	}
if (SpecialRod = "Recordbreaker")
	RbCursorPark()
	
if (!MacroRunning)
	goto Idle

tooltip, Current Task: AutoBlurCamera, %TooltipX%, %Tooltip7%, 7
if (AutoBlurCamera == true)
	{
	sleep %AutoBlurDelay%
	send {m}
	tooltip, Action: Press M, %TooltipX%, %Tooltip8%, 8
	sleep %AutoBlurDelay%
	}

if (!MacroRunning)
	goto Idle

if (!CamModeOn and RodSlotKey != "" and !RodEquippedOnce)
	ForceReEquip := true

if (RodSlotKey != "" and (ForceReEquip or (UnstickAfter > 0 and CastFailCount >= UnstickAfter)))
	{
	tooltip, Current Task: Re-equipping Rod (stuck bobber), %TooltipX%, %Tooltip7%, 7
	send {lbutton up}
	send {rbutton up}
	sleep 120
	if (BagSlotKey != "")
		send {%BagSlotKey%}
	else
		send {%RodSlotKey%}
	sleep 400
	send {%RodSlotKey%}
	sleep 600
	CastFailCount := 0
	ForceReEquip := false
	RodEquippedOnce := true
	if (!MacroRunning)
		goto Idle
	}

gosub, TotemMaybeRun
if (!MacroRunning)
	goto Idle
tooltip, Current Task: Casting Rod, %TooltipX%, %Tooltip7%, 7
CastHolding := true
if (CastMode = "Perfect")
	{
	send {lbutton down}
	gosub, PerfectCastRelease
	if (!PCReleased)
		send {lbutton up}
	}
else
	{
	send {lbutton down}
	tooltip, Action: Casting For %HoldRodCastDuration%ms, %TooltipX%, %Tooltip8%, 8
	sleep %HoldRodCastDuration%
	send {lbutton up}
	}
CastHolding := false
if (!MacroRunning)
	goto Idle
tooltip, Action: Waiting For Bobber (%WaitForBobberDelay%ms), %TooltipX%, %Tooltip8%, 8
sleep %WaitForBobberDelay%
if (!MacroRunning)
	goto Idle

if (ShakeMode == "Disabled")
goto BarMinigame
else
goto NavigationShakeMode

;====================================================================================================;

NavigationShakeFailsafe:
NavigationFailsafeCount++
tooltip, Failsafe: %NavigationFailsafeCount%/%NavigationShakeFailsafe%, %TooltipX%, %Tooltip10%, 10
if (NavigationFailsafeCount >= NavigationShakeFailsafe)
	{
	settimer, NavigationShakeFailsafe, off
	CastFailCount++
	ForceReset := true
	}
return

NavigationShakeMode:

tooltip, Current Task: Shaking, %TooltipX%, %Tooltip7%, 7
tooltip, Attempt Count: 0, %TooltipX%, %Tooltip8%, 8

tooltip, Failsafe: 0/%NavigationShakeFailsafe%, %TooltipX%, %Tooltip10%, 10

MgInPlay := false
if (SpecialRod = "Tranquility")
	TqResetAll()
if (SpecialRod = "Stellarwave Melody")
	SwFightReset()
NavigationFailsafeCount := 0
NavigationCounter := 0
ForceReset := false
MinigameSeen := 0
MgScore := 0
MgConf := 0
settimer, NavigationShakeFailsafe, 1000
NavigationShakeModeRedo:
if (!MacroRunning)
	goto Idle
if (ForceReset == true)
	{
	tooltip, , , , 10
	goto RestartMacro
	}
sleep %NavigationSpamDelay%
if (SpecialRod = "Splitbranch Twig")
	gosub, TwigMaybePick
gosub, CaptureFishBar
if (SpecialRod = "Tranquility")
	{
	MinigameSeen := ManiaVisible() ? MinigameSeen + 1 : 0
	MinigameHit := (MinigameSeen >= 2)
	}
else if (SpecialRod = "Lullaby")
	{
	MinigameSeen := LullShown() ? MinigameSeen + 1 : 0
	MinigameHit := (MinigameSeen >= 2)
	}
else
	{
	MinigameHit := FishLineVisible()
	if (MinigameHit)
		MinigameSeen := 0
	else
		{
		MinigameSeen := MinigameVisible(6) ? MinigameSeen + 1 : 0
		if (MinigameSeen >= 2)
			MinigameHit := true
		}
	}
if (MinigameHit and (SpecialRod = "Tranquility" or SpecialRod = "Lullaby" or SpecialRod = "Stellarwave Melody" or UiStartGate()))
	{
	settimer, NavigationShakeFailsafe, off
	goto BarMinigame
	}
else
	{
	if (!MinigameHit)
		UiPhantomT := 0
	NavigationCounter++
	tooltip, Attempt Count: %NavigationCounter%, %TooltipX%, %Tooltip8%, 8
	sleep 1
	send {enter}
	goto NavigationShakeModeRedo
	}

;====================================================================================================;

CastChargeCheck:
if (MgCastCharged or WindowHeight < 100)
	return
PCSearchTop := Round(WindowHeight * 0.13)
PCSearchBottom := Round(WindowHeight * 0.90)
PCVerifyOff := false
Loop, 2
	{
	if (A_Index = 2)
		sleep 40
	PCLastGoodY := -1
	PCGreenY := -1
	if (!PerfectAcquireGreen() or PerfectTrackFrame() != 2)
		return
	}
MgCastCharged := true
return

TwigMaybePick:
if (!MacroRunning)
	return
DllCall("QueryPerformanceCounter", "Int64*", TwigNow)
if (TwigLastCheck and ((TwigNow - TwigLastCheck) / QpcFreq) < 0.30)
	return
TwigLastCheck := TwigNow
if (!TwigPrompt(TwigLX, TwigRX, TwigLabY))
	return
tooltip, Action: Splitbranch Twig - choosing a fish, %TooltipX%, %Tooltip8%, 8
MouseGetPos, TwigSaveX, TwigSaveY
TwigIconY := Round(WindowHeight * 0.493)
for TwigI, TwigT in [[TwigLX, TwigIconY], [TwigRX, TwigIconY], [TwigLX, TwigLabY], [TwigRX, TwigLabY]]
	{
	if (!MacroRunning)
		break
	TwigCX := TwigT[1]
	TwigCY := TwigT[2]
	MouseMove, %TwigCX%, %TwigCY%, 0
	sleep 40
	send {lbutton down}
	sleep 40
	send {lbutton up}
	sleep 260
	if (!TwigPrompt(TwigLX, TwigRX, TwigLabY))
		break
	}
MouseMove, %TwigSaveX%, %TwigSaveY%, 0
DllCall("QueryPerformanceCounter", "Int64*", TwigLastCheck)
return

BarCalculationFailsafe:
BarCalcFailsafeCounter++
BarCalcLimit := BarCalculationFailsafe
tooltip, Failsafe: %BarCalcFailsafeCounter%/%BarCalcLimit%, %TooltipX%, %Tooltip10%, 10
if (BarCalcFailsafeCounter >= BarCalcLimit)
	{
	settimer, BarCalculationFailsafe, off
	CastFailCount++
	ForceReEquip := true
	ForceReset := true
	}
return

BarMinigame:
MgInPlay := true
DbX0 := -1
DbSeenQ := 0
DbMoveQ := 0
DbInv := false
if (SpecialRod = "Stellarwave Melody" and ShakeMode == "Disabled")
	SwFightReset()
UiEdgeReset()
BarColRing := []
BarColT := 0
RemBarRing := []
HudWRing := []
HudWMed := 0

CastFailCount := 0
if (SpecialRod = "Tranquility")
	{
	tooltip, Current Task: Playing Notes, %TooltipX%, %Tooltip7%, 7
	tooltip, , , , 8
	tooltip, , , , 10
	ForceReset := false
	MinigameLost := 0
	DllCall("QueryPerformanceCounter", "Int64*", TqNowC)
	TqResetFight(TqNowC / QpcFreq)
	goto BarMinigame2
	}

tooltip, Current Task: Calculating Bar Size, %TooltipX%, %Tooltip7%, 7
tooltip, Bar Size: Not Found, %TooltipX%, %Tooltip8%, 8
tooltip, Failsafe: 0/%BarCalculationFailsafe%, %TooltipX%, %Tooltip10%, 10

ForceReset := false
BarCalcFailsafeCounter := 0
MgFightMode := false
MgOverWhy := ""
settimer, BarCalculationFailsafe, 1000

if (SpecialRod = "Noiseform")
	{
	NoiseWCal := 0
	NoiseWCnt := {}
	NoiseWVote := 0
	NoisePrevC := -1
	NoisePrevT := 0
	NoiseVelC := 0
	NoiseCoastN := 0
	NoiseStillX := -1
	NoiseStillC := 0
	NoiseLostN := 0
	NoiseEHist := []
	NoiseBandT := -99
	NoiseBandB := -99
	NoiseRlW := 0
	NoiseRlN := 0
	NoiseFishPrev := -1
	NoiseFishT := 0
	NoiseFoundStreak := 0
	NoiseJumpHold := 0
	NoiseStuckN := 0
	NoiseStuckRel := 0
	NoiseStaleN := 0
	NoiseStaleBlk := 0
	NoiseOnZoneN := 0
	NoiseLastBarX := -1
	NoiseAltW := 0
	NoiseAltN := 0
	NoiseZSeenT := 0
	NoiseRate := 1
	NoiseRateT := 0
	NoiseN6 := 6
	NoiseN8 := 8
	NoiseN15 := 15
	NoiseN45 := 45
	HudZoneShown := false
	HudDirty := true
	}

BarMinigameRedo:
if (!MacroRunning)
	goto Idle
if (SpecialRod = "Splitbranch Twig")
	gosub, TwigMaybePick
if (ForceReset == true)
	{
	tooltip, , , , 10
	goto RestartMacro
	}
gosub, CaptureFishBar
if (SpecialRod = "Lullaby")
	{
	MinigameSeen := LullShown() ? MinigameSeen + 1 : 0
	if (MinigameSeen >= 2)
		{
		WhiteBarSize := Round(CaptureW * 0.4)
		BarWCal := WhiteBarSize
		BarWTrust := WhiteBarSize
		goto BarMinigameSingle
		}
	sleep 1
	goto BarMinigameRedo
	}
if (BarPresent() and (SpecialRod = "Stellarwave Melody" or UiStartGate()))
	{
	if (SpecialRod = "Dreambreaker" and !DbSeenQ)
		DllCall("QueryPerformanceCounter", "Int64*", DbSeenQ)
	BarWidthSamples := []
	BarWidthSamples.Push(RunWidth)
	NoiseEntryFish := NoiseFishFresh ? 1 : 0
	Loop, 8
		{
		if (!MacroRunning)
			goto Idle
		sleep 12
		gosub, CaptureFishBar
		if (BarPresent())
			BarWidthSamples.Push(RunWidth)
		if (NoiseFishFresh)
			NoiseEntryFish := NoiseEntryFish + 1
		}
	if (BarWidthSamples.MaxIndex() >= 3 and (SpecialRod != "Noiseform" or NoiseEntryFish >= 2))
		{
		WhiteBarSize := MedianOf(BarWidthSamples)
		BarWCal := WhiteBarSize
		BarWTrust := WhiteBarSize
		goto BarMinigameSingle
		}
	}
sleep 1
goto BarMinigameRedo

;====================================================================================================;

BarMinigameSingle:

MgFightMode := true
BarCalcFailsafeCounter := 0
MgCastCharged := false
UiEdgeStart()
tooltip, Current Task: Playing Bar Minigame, %TooltipX%, %Tooltip7%, 7
tooltip, Bar Size: %WhiteBarSize%, %TooltipX%, %Tooltip8%, 8


HalfBarSize := WhiteBarSize/2
MgLastSig := -1
MgStaticN := 0
BarSizeBadN := 0
BarSizePend := 0
BarSizePendN := 0
DllCall("QueryPerformanceCounter", "Int64*", MgStaticAt)
SideDelay := 0
AnkleBreakDelay := 0
DirectionalToggle := "Disabled"
AtLeastFindWhiteBar := false
LastFishX := -1
LastBarL := -1
LastBarR := -1
MinigameLost := 0
BelNoStrong := 0
BelPrevT := [0,0]
BelVel := [0,0]
BelBVel := [0,0]
BelSide := [0,0]
BelAcc := [0,0]
BelBias := [0,0]
HudFish2Tgt := -1
HudFish2Cur := -1
HudBar2Tgt := -1
HudBar2Cur := -1
HudBar2W := 0
NoisePrevC := -1
NoisePrevT := 0
NoiseFishPrev := -1
NoiseFishT := 0
NoiseStillX := -1
NoiseStillC := 0
NoiseWCal := 0
NoiseJumpN := 0
NoiseJumpHold := 0
NoiseStuckN := 0
NoiseStuckRel := 0
NoiseStaleN := 0
NoiseStaleBlk := 0
NoiseOnZoneN := 0
NoiseLastBarX := -1
NoiseRate := 1
NoiseRateT := 0
NoiseN6 := 6
NoiseN8 := 8
NoiseN15 := 15
NoiseN45 := 45
NoiseAltW := 0
NoiseAltN := 0
NoiseZSeenT := 0
NoiseWCnt := {}
NoiseWVote := 0
NoiseLastD := 0
NoiseOscN := 0
NoiseVelC := 0
NoiseLostN := 0
NoiseRowOff := 0
NoiseCoastN := 0
NoiseWBase := 0
NoiseWBaseML := 0
NoiseWDthr := 6
NoiseZoneTgt := -1
NoiseZoneT := 0
NoiseZoneKind := ""
NoiseZScanT := 0
NoiseZFreshT := 0
NoisePendKind := ""
NoisePendT := 0
NoiseWNow := ""
NoiseWBlk := 0
NoiseDkRing := []
NoiseMlRing := []
NoiseD6Ring := []
NoiseDkIdx := 0
NoiseDkN := 0
NoiseWGT := 0
DkI := 0
while (DkI < 32)
	{
	NoiseDkRing[DkI] := -1
	NoiseMlRing[DkI] := -1
	NoiseD6Ring[DkI] := -1
	DkI := DkI + 1
	}
NoiseMissN := 0
NoiseMissT := 0
WMissN := 0
WMissT := 0
WRW := 0
WRH := 0
WRN := 0
WRIdx := 0
WRSkip := 0
NoiseZWx := -1
NoiseZGx := -1
NoiseZKx := -1
NoiseZOK := false
NfPW := -1
NfPG := -1
NfPK := -1
NfCW := -1
NfCG := -1
NfCK := -1
NfIconN := 0
NfGoneN := 0
NfLatchKind := ""
NfLatchT := 0
NfRingN := 0
NfRingIdx := 0
NfWhy := ""
NoiseEHist := []
NoiseBandT := -99
NoiseBandB := -99
NoiseRlW := 0
NoiseRlN := 0
RelLock := 0
DutyAvg := 0.5
DarkAcc := 0
NoteAcc := 0
DarkHoldN := 0
DarkFlashing := false
NoteLockX := -1
NoteLockN := 0
NoteNextX := -1
NoteNextY := -1
NoteLockY := -1
NoteHoldX := -1
PnState := 0
PnFall := 0
PnFallN := 0
PnRes := 0
PnGlueAt := 0
PnGlueLo := 0
PnGlueHi := 0
PnAwayAt := 0
PnTwoN := 0
PnResBlockUntil := 0
PnPrevT := 0
PnPrevY := -1
PnPrevX := -1
PnProg := -1
PnNoteX := -1
PnCoverX := -1
PnImpactAt := 0
PnWhy := ""
PnSeenY := -1
PnSeenAt := 0
PnLandAt := 0
PnLeaveAt := 0
PnGone := false
PnTipAt := 0
LullReset()
LullStartT := RodNow()
NoteAllN := 0
LineBarW := -1
LineBarAge := 99

MaxLeftToggle := false
MaxRightToggle := false

PrevBarX := -1
PrevFishX := -1
PrevSampleT := 0
BarVel := 0.0
FishVel := 0.0
PrevPosAbs := -1
PrecisionDown := false
PrecisionResendAt := 0
BarLostAt := 0
NoFishAt := 0
BlindAcc := 0
BarWOutFirst := 0
BarWCal := WhiteBarSize
BarWRing := []
BarWMed := 0
BarWOutN := 0
HudWRing := []
HudWMed := 0
BarWidthTrusted := true
BarLiveL := -1
BarLiveR := -1
BarLiveMiss := 0
BarWLive := -1
BarLiveOnlyAt := 0
CastBlindN := 0
CastPrevL := -1
CastPrevW := -1
CastPrevF := -1
CastSameN := 0
CastSameT := 0
CastStatic := false
RemWhiteX := -1
RemBlackX := -1
RemTargetX := -1
CtrAcc := 0
CtrBias := 0
MiguLastX := -1
NoiseFoundStreak := 0
ZoneInset := WhiteBarSize*SideBarRatio
ZoneInsetMax := (TrackRight-TrackLeft)*0.4
if (ZoneInset > ZoneInsetMax)
	ZoneInset := ZoneInsetMax
MaxLeftBar := TrackLeft+ZoneInset
MaxRightBar := TrackRight-ZoneInset
if (SpecialRod = "Black Fairy")
	FairyReset()
if (SpecialRod = "Recordbreaker")
	{
	RbReset()
	RbCursorPark()
	}

gosub, ShowHud
gosub, UpdateHud

BarMinigame2:
if (!MacroRunning)
	goto Idle
if (ForceReset == true)
	{
	MgOverWhy := "forcereset"
	goto BarMinigameOver
	}
DllCall("QueryPerformanceCounter", "Int64*", PfA)
PfDt := PfPrev ? Round((PfA - PfPrev) * 1000.0 / QpcFreq, 1) : 0
PfPrev := PfA
sleep 0
if (SwPressK)
	SwPressTick()
RodKeyTick()
DllCall("QueryPerformanceCounter", "Int64*", PfB)
gosub, CaptureFishBar
DllCall("QueryPerformanceCounter", "Int64*", PfC)
PfSleep := Round((PfB - PfA) * 1000.0 / QpcFreq, 1)
PfCap := Round((PfC - PfB) * 1000.0 / QpcFreq, 1)
if (SpecialRod = "Black Fairy" or SpecialRod = "Recordbreaker")
	{
	DllCall("QueryPerformanceCounter", "Int64*", RodNowC)
	if (SpecialRod = "Black Fairy")
		FairyStep(RodNowC / QpcFreq)
	else
		RbStep(RodNowC / QpcFreq)
	}
if (SpecialRod != "Tranquility" and SpecialRod != "Lullaby" and SpecialRod != "Stellarwave Melody" and UiEdgeTick() = "gone")
	{
	MgOverWhy := "uigone"
	goto BarMinigameOver
	}
if (UiHandsOff(false))
	{
	sleep 10
	goto BarMinigame2
	}
if (SpecialRod = "Lullaby")
	{
	LullNow := RodNow()
	if (LullPlay(LullNow))
		{
		LullClicks := LullClicks + 1
		LullTip := (LbO.state = "on") ? " and moving the bar" : ""
		tooltip, Lullaby: %LullClicks% notes clicked%LullTip%, %TooltipX%, %Tooltip9%, 9
		}
	if (LullNow - (LullSeenT ? LullSeenT : LullStartT) > (LullSeenT ? 0.6 : 3))
		{
		MgOverWhy := "lullaby-done"
		goto BarMinigameOver
		}
	goto BarMinigame2
	}

if (SpecialRod = "Tranquility")
	{
	DllCall("QueryPerformanceCounter", "Int64*", TqNowC)
	if (!ManiaStep(TqNowC / QpcFreq))
		{
		if (TqExpired)
			{
			CastFailCount++
			ForceReEquip := true
			tooltip, , , , 10
			goto RestartMacro
			}
		goto BarMinigameOver
		}
	goto BarMinigame2
	}

if (SpecialRod = "Bellona's Waraxe")
	{
	BelRes := BellonaScan()
	if (BelRes = 2)
		BelNoStrong := 0
	else
		BelNoStrong++
	if (BelRes = 0)
		{
		MinigameLost++
		if (MinigameLost = 1)
			BellonaRelease()
		if (MinigameLost >= 8)
			goto BarMinigameOver
		goto BarMinigame2
		}
	MinigameLost := 0
	if (BelNoStrong >= 150)
		{
		BellonaRelease()
		goto BarMinigameOver
		}
	BellonaDrive(1)
	BellonaDrive(2)
	if (BelOK[1])
		{
		if (BelF[1] >= 0)
			MoveHudFish(FishBarLeft + BelF[1])
		MoveHudBarSpan(FishBarLeft + BelA[1], BelB[1] - BelA[1])
		}
	if (BelOK[2])
		{
		if (BelF[2] >= 0)
			MoveHudFish2(FishBarLeft + BelF[2])
		MoveHudBar2Span(FishBarLeft + BelA[2], BelB[2] - BelA[2])
		}
	if (HudNoteX >= 0)
		MoveHudNote(-1)
	if (HudNote2X >= 0)
		MoveHudNote2(-1)
	if (HudZoneShown)
		{
		HudZoneShown := false
		HudDirty := true
		}
	goto BarMinigame2
	}

FoundBar := BarPresent()
if (FoundBar and (SpecialRod = "None" or SpecialRod = "Splitbranch Twig" or SpecialRod = "Black Fairy" or SpecialRod = "Recordbreaker") and BarWCal > 0 and RunWidth < BarWCal * 0.2)
	{
	FoundBar := false
	}
LineSeen := FishLineVisible()
if (!FoundBar and !LineSeen and SpecialRod != "Remembrance" and SpecialRod != "MiguRod" and SpecialRod != "Halibut Harpoon"
	and SpecialRod != "Tryhard Rod" and SpecialRod != "Stellarwave Melody" and SpecialRod != "Recordbreaker")
	LineSeen := (FindArrowX() >= 0)
if (!FoundBar and !LineSeen)
	{
	NoiseFoundStreak := 0
	MinigameLost++
	if (MinigameLost = 1)
		{
		if (UiState != 2 and !SwPressK)
			gosub, CastChargeCheck
		if (!SwPressK)
			send {lbutton up}
		SwWantK := 0
		PrecisionDown := false
		DllCall("QueryPerformanceCounter", "Int64*", BarLostAt)
		HudLossHidden := false
		}
	DllCall("QueryPerformanceCounter", "Int64*", BarLostNow)
	if (!HudLossHidden and BarLostAt and ((BarLostNow - BarLostAt) * 1000.0 / QpcFreq) > 150)
		{
		gosub, HideHud
		HudLossHidden := true
		}
	if (BarLostAt and ((BarLostNow - BarLostAt) * 1000.0 / QpcFreq) > 750)
		{
		MgOverWhy := "barlost"
		goto BarMinigameOver
		}
	goto BarMinigame2
	}
if (MinigameLost and HudBuilt and HudLossHidden)
	gosub, ShowHud
HudLossHidden := false
MinigameLost := 0
BarLostAt := 0
NoiseFoundStreak := NoiseFoundStreak + 1

if (FoundBar and RunWidth > 0)
	{
	if (BarWidthTrusted and !(BarWCal > 0 and RunWidth > BarWCal * 1.3))
		{
		if (BarWMed <= 0 or Abs(RunWidth - BarWMed) <= (BarWMed * 0.25))
			{
			BarWPush(RunWidth)
			BarWOutN := 0
			BarWOutFirst := 0
			}
		else
			{
			if (BarWOutN > 0 and BarWOutFirst > 0 and Abs(RunWidth - BarWOutFirst) <= (BarWOutFirst * 0.15))
				BarWOutN := BarWOutN + 1
			else
				{
				BarWOutFirst := RunWidth
				BarWOutN := 1
				}
			if (BarWOutN >= 4)
				{
				BarWRing := []
				BarWMed := 0
				BarWOutN := 0
				BarWOutFirst := 0
				BarWPush(RunWidth)
				}
			}
		}
	NewBarSize := (BarWMed > 0) ? BarWMed : RunWidth
	if (SpecialRod = "Noiseform" and NoiseWCal >= 40)
		NewBarSize := NoiseWCal
	if (!HudZoneShown and HudBuilt and (SpecialRod != "Noiseform" or NoiseWCal >= 40))
		{
		HudZoneShown := true
		HudDirty := true
		}
	BarWTrust := (BarWMed > 0 and Abs(RunWidth - BarWMed) <= (BarWMed * 0.25)) ? RunWidth : NewBarSize
	if (BarWidthTrusted and Abs(NewBarSize - WhiteBarSize) > (WhiteBarSize * 0.2))
		{
		WhiteBarSize := NewBarSize
		HalfBarSize := WhiteBarSize/2
		ZoneInset := WhiteBarSize*SideBarRatio
		ZoneInsetMax := (TrackRight-TrackLeft)*0.4
		if (ZoneInset > ZoneInsetMax)
			ZoneInset := ZoneInsetMax
		MaxLeftBar := TrackLeft+ZoneInset
		MaxRightBar := TrackRight-ZoneInset
		gosub, UpdateHud
		}
	}

DllCall("QueryPerformanceCounter", "Int64*", PfD)
FishX := GetFishPos()
DllCall("QueryPerformanceCounter", "Int64*", PfE)
if (SpecialRod = "Stellarwave Melody")
	SwClickStep()

if (SpecialRod != "Tranquility" and SpecialRod != "Lullaby" and SpecialRod != "Noiseform")
	{
	if (FishX >= 0)
		NoFishAt := 0
	else if (!NoFishAt)
		NoFishAt := A_TickCount
	else if ((A_TickCount - NoFishAt) > 8000)
		{
		MgOverWhy := "nofishline"
		goto BarMinigameOver
		}
	}

NoteAt := NoteTarget()
TargetIsNote := false
DllCall("QueryPerformanceCounter", "Int64*", PfF)
PfFish := Round((PfE - PfD) * 1000.0 / QpcFreq, 1)
PfNote := Round((PfF - PfE) * 1000.0 / QpcFreq, 1)
MoveHudNote(DarkFlashing ? FishX : ((SpecialRod = "Pinions Aria" and NoteAt < 0 and NoteBias >= 100) ? NoteHoldX : NoteAt))
if (SpecialRod = "Remembrance")
	MoveHudNote(RemBlackX)
MoveHudNote2((SpecialRod = "Pinions Aria" and !DarkFlashing) ? NoteNextX : -1)
if (FishX >= 0)
	MoveHudFish(FishX)
if (SpecialRod = "Pinions Aria")
	{
	FishX := PinionPlan(FishX, NoteAt, TargetIsNote)
	DllCall("QueryPerformanceCounter", "Int64*", PnTipNow)
	if (!PnTipAt or ((PnTipNow - PnTipAt) / QpcFreq) >= 0.2)
		{
		PnTipAt := PnTipNow
		PnTipTxt := "Pinions: progress "
		if (PnProg >= 0)
			PnTipTxt .= Round(PnProg * 100) . "%"
		else
			PnTipTxt .= "?"
		PnTipTxt .= "  |  " . PnWhy
		tooltip, %PnTipTxt%, %TooltipX%, %Tooltip13%, 13
		}
	}
else if (NoteAt >= 0)
	{
	NoteW2 := NoteBias
	if (SpecialRod = "Noiseform" or SpecialRod = "Halibut Harpoon")
		NoteW2 := 100
	if (NoteW2 < 0)
		NoteW2 := 0
	if (NoteW2 > 100)
		NoteW2 := 100
	if (SpecialRod = "Halibut Harpoon" and FishX >= 0 and RunWidth > 0)
		NoteAt := Min(Max(NoteAt, FishX - RunWidth * 0.42), FishX + RunWidth * 0.42)
	if (FishX >= 0)
		FishX := ((NoteAt * NoteW2) + (FishX * (100 - NoteW2))) / 100
	else if (SpecialRod != "Noiseform" and SpecialRod != "Halibut Harpoon")
		FishX := NoteAt
	if (SpecialRod = "Pinions Aria")
		{
		NoteHoldX := NoteAt
		DllCall("QueryPerformanceCounter", "Int64*", NoteHoldAt)
		}
	TargetIsNote := (NoteW2 >= 60)
	}
else if (SpecialRod = "Pinions Aria" and NoteBias >= 100 and NoteHoldX >= 0)
	{
	DllCall("QueryPerformanceCounter", "Int64*", NoteHoldNow)
	if (NoteHoldAt and ((NoteHoldNow - NoteHoldAt) * 1000.0 / QpcFreq) < 220)
		{
		FishX := NoteHoldX
		TargetIsNote := true
		}
	else
		NoteHoldX := -1
	}
if (DarkFlashing)
	{
	DarkAcc := DarkAcc + DutyAvg
	if (DarkAcc >= 1)
		{
		DarkAcc := DarkAcc - 1
		gosub, PrecisionHold
		}
	else
		gosub, PrecisionRelease
	goto BarMinigame2
	}
if (FishX >= 0 and RunWidth > 0)
	{
	DutyErr := Abs(FishX - (RunLeft + RunWidth / 2))
	DutyNear := TargetIsNote ? NoteHoldZone(RunWidth) : 30
	if (DutyNear < 30)
		DutyNear := 30
	if (DutyErr < DutyNear)
		DutyAvg := DutyAvg * 0.9 + (PrecisionDown ? 0.1 : 0)
	}
if (FishX < 0 and SpecialRod = "Noiseform")
	{
	NoiseLostN := NoiseLostN + 1
	if (NoiseLostN = 1)
		NoiseLostAt := A_TickCount

	gosub, PrecisionRelease
	if (NoiseLostN >= 60 and (A_TickCount - NoiseLostAt) >= 2000)
		{
		MgOverWhy := "nofish60"
		goto BarMinigameOver
		}
	goto BarMinigame2
	}
if (SpecialRod = "Noiseform")
	NoiseLostN := 0
if (FishX >= 0)
	{
	if (ControlMode = "Precision" or ControlMode = "Lines" or SpecialRod = "Requiem")
		goto BarPrecisionControl
	if (FishX < MaxLeftBar)
		{
		if (MaxLeftToggle == false)
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			DirectionalToggle := "Right"
			MaxLeftToggle := true
			send {lbutton up}
			sleep 1
			send {lbutton up}
			sleep %SideDelay%
			AnkleBreakDelay := 0
			SideDelay := 0
			}
		goto BarMinigame2
		}
	else if (FishX > MaxRightBar)
		{
		if (MaxRightToggle == false)
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			DirectionalToggle := "Left"
			MaxRightToggle := true
			send {lbutton down}
			sleep 1
			send {lbutton down}
			sleep %SideDelay%
			AnkleBreakDelay := 0
			SideDelay := 0
			}
		goto BarMinigame2
		}
	MaxLeftToggle := false
	MaxRightToggle := false
	if (FoundBar)
		{
		AtLeastFindWhiteBar := true
		BarX := RunLeft+(RunWidth/2)
		if (BarX > FishX)
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			Difference := (BarX-FishX)*ResolutionScaling*StableLeftMultiplier
			CounterDifference := Difference/StableLeftDivision
			send {lbutton up}
			if (DirectionalToggle == "Right")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*LeftAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/LeftAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Left", false)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX < MaxLeftBar)
				goto BarMinigame2
			send {lbutton down}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Left"
			}
		else
			{
			MoveHudBarSpan(RunLeft, RunWidth)
			Difference := (FishX-BarX)*ResolutionScaling*StableRightMultiplier
			CounterDifference := Difference/StableRightDivision
			send {lbutton down}
			if (DirectionalToggle == "Left")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*RightAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/RightAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Right", false)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX > MaxRightBar)
				goto BarMinigame2
			send {lbutton up}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Right"
			}
		}
	else
		{
		tooltip, Bar NOT FOUND, %TooltipX%, %Tooltip9%, 9
		if (AtLeastFindWhiteBar == false)
			{
			if (FishLineVisible() or FindArrowX() >= 0)
				{
				send {lbutton down}
				send {lbutton up}
				}
			goto BarMinigame2
			}

		ArrowX := FindArrowX()
		if (ArrowX < 0)
			ArrowX := FindColorX(0x878584, ArrowColorTolerance)
		if (ArrowX < 0)
			goto BarMinigame2
		if (ArrowX > FishX)
			{
			MoveHudBarC(ArrowX)
			Difference := HalfBarSize*UnstableLeftMultiplier
			CounterDifference := Difference/UnstableLeftDivision
			send {lbutton up}
			if (DirectionalToggle == "Right")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*LeftAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/LeftAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Left", true)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX < MaxLeftBar)
				goto BarMinigame2
			send {lbutton down}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Left"
			}
		else
			{
			MoveHudBarC(ArrowX)
			Difference := HalfBarSize*UnstableRightMultiplier
			CounterDifference := Difference/UnstableRightDivision
			send {lbutton down}
			if (DirectionalToggle == "Left")
				{
				sleep %AnkleBreakDelay%
				AnkleBreakDelay := 0
				}
			else
				{
				AnkleBreakDelay := AnkleBreakDelay+(Difference-CounterDifference)*RightAnkleBreakMultiplier
				SideDelay := AnkleBreakDelay/RightAnkleBreakMultiplier*SideBarWaitMultiplier
				}
			SleepTrack(Difference, "Right", true)
			CounterDifference := CounterDifference*HeldFraction
			gosub, CaptureFishBar
			FishX := GetFishPos()
			if (UiHandsOff(true))
				goto BarMinigame2
			if (FishX > MaxRightBar)
				goto BarMinigame2
			send {lbutton up}
			sleep %CounterDifference%
			gosub, StabilizeBurst
			DirectionalToggle := "Right"
			}
		}
	goto BarMinigame2
	}

BlindAcc := BlindAcc + DutyAvg
if (BlindAcc >= 1)
	{
	BlindAcc := BlindAcc - 1
	gosub, PrecisionHold
	}
else
	gosub, PrecisionRelease
goto BarMinigame2

BarPrecisionControl:

if (!FoundBar)
	{
	if (SpecialRod = "Castbound" and CastBlindN < 40)
		{
		CastBlindN := CastBlindN + 1
		NoteAcc := NoteAcc + DutyAvg
		if (NoteAcc >= 1)
			{
			NoteAcc := NoteAcc - 1
			WantDown := true
			}
		else
			WantDown := false
		goto PrecisionApply
		}
	if (SpecialRod = "Remembrance" or SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon" or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker")
		{
		gosub, PrecisionRelease
		goto BarMinigame2
		}
	ArrowX := FindArrowX()
	if (ArrowX < 0)
		{
		gosub, PrecisionRelease
		goto BarMinigame2
		}
	MoveHudBarC(ArrowX)
	WantDown := (ArrowX > FishX) ? false : true
	goto PrecisionApply
	}

BarX := RunLeft + (RunWidth/2)
CastBlindN := 0
MoveHudBarSpan(RunLeft, RunWidth)
if (SpecialRod = "Dreambreaker" and !DbInv)
	{
	DllCall("QueryPerformanceCounter", "Int64*", DbNowQ)
	if (DbX0 < 0)
		{
		DbX0 := BarX
		if (!DbSeenQ)
			DbSeenQ := DbNowQ
		}
	else if (!DbMoveQ and Abs(BarX - DbX0) > Max(6, 12 * WindowHeight / 1440))
		DbMoveQ := DbNowQ
	}

; --- velocities -------------------------------------------------------------------------------
DllCall("QueryPerformanceCounter", "Int64*", tNowP)
if (PrevSampleT > 0)
	{
	dtP := (tNowP - PrevSampleT) / QpcFreq
	if (dtP > 0.0005)
		{
		rawBarVel := (BarX - PrevBarX) / dtP
		rawFishVel := (FishX - PrevFishX) / dtP
		if (Abs(FishX - PrevFishX) > 100)
			{
			rawFishVel := 0
			FishVel := 0
			}
		if (TargetIsNote)
			{
			rawFishVel := 0
			FishVel := 0
			}
		VsA := VelocitySmoothing
		if (SpecialRod = "Noiseform" and NoiseRate > 1 and VsA > 0 and VsA < 1)
			VsA := 1 - ((1 - VsA) ** NoiseRate)
		if (SpecialRod != "Noiseform" and VsA < 0.6)
			VsA := 0.6
		BarVel := VsA*rawBarVel + (1-VsA)*BarVel
		FishVel := VsA*rawFishVel + (1-VsA)*FishVel
		PrevBarX := BarX
		PrevFishX := FishX
		PrevSampleT := tNowP
		}
	}
else
	{
	PrevBarX := BarX
	PrevFishX := FishX
	PrevSampleT := tNowP
	}

PosError := BarX - FishX             
RelVel := BarVel - FishVel

SteadyTarget := (TargetIsNote and SpecialRod != "Halibut Harpoon")

if (SpecialRod = "Noiseform")
	{
	StopDist := Abs(RelVel) * StoppingDistanceMultiplier * 0.04
	if (StopDist < CaptureW * 0.01)
		StopDist := CaptureW * 0.01
	if (StopDist > RunWidth * 0.5)
		StopDist := RunWidth * 0.5
	}
else
	StopDist := Abs(RelVel) * StoppingDistanceMultiplier
if (SteadyTarget and SpecialRod != "Noiseform")
	StopDist := StopDist * 1.6

; --- reachable span ---------------------------------------------------------------------------
HalfW := RunWidth/2
MinReach := TrackLeft + HalfW
MaxReach := TrackRight - HalfW
CtrRs := (ResolutionScaling > 0) ? ResolutionScaling : 1
CtrZoneE := 36 / CtrRs
if (CtrZoneE > RunWidth * 0.35)
	CtrZoneE := RunWidth * 0.35
CtrZoneV := 120 / CtrRs
CtrHold := (SpecialRod != "Requiem" and !SteadyTarget
	and Abs(PosError) <= CtrZoneE and Abs(RelVel) <= CtrZoneV)
if (SpecialRod = "Noiseform" and (FishX < RunLeft or FishX > RunLeft + RunWidth))
	{
	if (NoiseFishFresh)
		NoiseStaleN := 0
	NoiseStuckN := 0
	NoiseStuckRel := 0
	NoiseLastBarX := Round(BarX)
	}


if (SpecialRod = "Castbound" and CastStatic
	and RunLeft > FishBarLeft + 2 and (RunLeft + RunWidth) < FishBarRight - 2
	and Abs(PosError) <= RunWidth * 0.5)
	{
	NoteAcc := NoteAcc + 0.5
	if (NoteAcc >= 1)
		{
		NoteAcc := NoteAcc - 1
		WantDown := true
		}
	else
		WantDown := false
	}
else if (FishX < MinReach)
	{
	WantDown := false
	}
else if (FishX > MaxReach)
	{
	WantDown := true
	}
else if (CtrHold)
	{
	CtrKp := 0.0122 * CtrRs
	CtrKd := 0.00488 * CtrRs
	if (dtP > 0 and dtP < 0.1)
		{
		CtrBias := CtrBias - (0.25 * CtrKp * PosError * dtP)
		if (CtrBias > 0.2)
			CtrBias := 0.2
		if (CtrBias < -0.2)
			CtrBias := -0.2
		}
	CtrDuty := 0.463 + CtrBias - (CtrKp * PosError) - (CtrKd * RelVel)
	if (CtrDuty < 0)
		CtrDuty := 0
	if (CtrDuty > 1)
		CtrDuty := 1
	CtrAcc := CtrAcc + CtrDuty
	if (CtrAcc >= 1)
		{
		CtrAcc := CtrAcc - 1
		WantDown := true
		}
	else
		WantDown := false
	}
else if (SpecialRod = "Castbound")
	{
	CastSdm := StoppingDistanceMultiplier
	if (CastSdm <= 0)
		CastSdm := 3.0
	CastStopA := 1000.0 * (3.0 / CastSdm)
	CastSigma := PosError + ((RelVel * Abs(RelVel)) / (2 * CastStopA))
	CastDead := RunWidth * 0.02
	if (CastDead < 2)
		CastDead := 2
	if (CastSigma > CastDead)
		WantDown := false
	else if (CastSigma < -CastDead)
		WantDown := true
	else
		WantDown := PrecisionDown
	}
else if (SpecialRod = "Halibut Harpoon" and TargetIsNote)
	{
	HaliSigma := PosError + (RelVel * 0.55)
	HaliDead := RunWidth * 0.02
	if (HaliDead < 2)
		HaliDead := 2
	if (HaliSigma > HaliDead)
		WantDown := false
	else if (HaliSigma < -HaliDead)
		WantDown := true
	else
		WantDown := PrecisionDown
	}
else if (FishX >= RunLeft and FishX <= (RunLeft + RunWidth))
	{
	if (SpecialRod = "Noiseform")
		{
		if (NoiseFishFresh)
			NoiseStaleN := 0
		else
			NoiseStaleN := NoiseStaleN + 1
		if (PrecisionDown and Abs(Round(BarX) - NoiseLastBarX) <= 2 and Abs(PosError) > 100)
			NoiseStuckN := NoiseStuckN + 1
		else if (Abs(Round(BarX) - NoiseLastBarX) > 2)
			{
			NoiseStuckN := 0
			NoiseLastBarX := Round(BarX)
			}
		if (NoiseStuckN >= NoiseN6 and !PrecisionDown)
			{
			NoiseStuckRel := NoiseStuckRel + 1
			if (NoiseStuckRel >= 12)
				{
				NoiseStuckN := 0
				NoiseStuckRel := 0
				NoiseLastBarX := Round(BarX)
				}
			}
		else
			NoiseStuckRel := 0
		ZoneSlack := 0
		if (NoiseZoneTgt >= 0)
			ZoneSlack := Round(CaptureW * 0.030)
		if (NoiseZoneTgt >= 0 and ZoneSlack > 0 and Abs(PosError) <= ZoneSlack)
			NoiseOnZoneN := NoiseOnZoneN + 1
		else
			NoiseOnZoneN := 0
		if (ZoneSlack > 0 and Abs(PosError) <= ZoneSlack)
			WantDown := ((PosError + (RelVel * 0.12)) > 0) ? false : true
		else
			{
			ControlOut := Kp*PosError + Kd*RelVel*0.60
			WantDown := (ControlOut > 0) ? false : true
			}
		}
	else if (SteadyTarget and Abs(PosError) <= NoteHoldZone(RunWidth))
		{
		NoteDuty := DutyAvg - (PosError / (NoteHoldZone(RunWidth) * 5.4)) - (BarVel * 0.0016)
		if (NoteDuty < 0)
			NoteDuty := 0
		if (NoteDuty > 1)
			NoteDuty := 1
		NoteAcc := NoteAcc + NoteDuty
		if (NoteAcc >= 1)
			{
			NoteAcc := NoteAcc - 1
			WantDown := true
			}
		else
			WantDown := false
		}
	else if (PosError < -StopDist)
		WantDown := true
	else if (PosError > StopDist)
		WantDown := false
	else
		{
		NoteAcc := 0
		CtrLook := (Kp > 0) ? (Kd / Kp) : 0.12
		if (CtrLook < 0.02)
			CtrLook := 0.02
		CtrMax := SteadyTarget ? 0.25 : 1.50
		if (CtrLook > CtrMax)
			CtrLook := CtrMax
		WantDown := ((PosError + (RelVel * CtrLook)) > 0) ? false : true
		}
	}
else
	{
	if (SpecialRod = "Noiseform")
		ControlOut := Kp*PosError + Kd*RelVel*0.60
	else if (SteadyTarget)
		{
		OutLook := (Kp > 0) ? (Kd / Kp) : 0.12
		if (OutLook < 0.02)
			OutLook := 0.02
		if (OutLook > 0.25)
			OutLook := 0.25
		ControlOut := Kp * (PosError + (RelVel * OutLook))
		}
	else
		ControlOut := Kp*PosError + Kd*RelVel
	WantDown := (ControlOut > 0) ? false : true
	}

PrecisionApply:
if (SpecialRod = "Noiseform" and WantDown and !PrecisionDown and NoiseFoundStreak < NoiseN6)
	WantDown := false
if (SpecialRod = "Noiseform" and NoiseStuckN >= NoiseN6)
	WantDown := false
if (SpecialRod = "Noiseform" and WantDown and !PrecisionDown and NoiseStaleN >= NoiseN6
	and !(NoiseZoneTgt >= 0 and NoiseZOK))
	{
	NoiseStaleBlk := NoiseStaleBlk + 1
	if (NoiseStaleBlk < NoiseN15)
		WantDown := false
	else
		NoiseStaleBlk := 0
	}
else
	NoiseStaleBlk := 0
if (SpecialRod = "Dreambreaker" and !DbInv and DbSeenQ)
	{
	DllCall("QueryPerformanceCounter", "Int64*", DbNowQ)
	if ((DbMoveQ and (DbNowQ - DbMoveQ) / QpcFreq >= 1.4) or ((DbNowQ - DbSeenQ) / QpcFreq >= 3.1))
		DbInv := true
	}
if (SpecialRod = "Dreambreaker" and DbInv)
	WantDown := !WantDown
if (WantDown)
	gosub, PrecisionHold
else
	gosub, PrecisionRelease
goto BarMinigame2

PrecisionHold:
if (SpecialRod = "Stellarwave Melody" and (SwPressK or SwWantK))
	return
if (!PrecisionDown)
	{
	SwMinRel := (SpecialRod = "Requiem") ? ReelMinRelease : ((SpecialRod = "Stellarwave Melody" and SwPhase) ? ((SwDwell and (SwRetryClicks ? (SwPressN + SwRetry < 3 and SwClickSlot != SwOverS) : !SwPressN)) ? 500 : (SwPreK ? 320 : (SwFastClicks ? 250 : 100))) : 0)
	if (SwMinRel > 0 and PrecisionUpAt)
		{
		DllCall("QueryPerformanceCounter", "Int64*", ReelNow)
		if (((ReelNow - PrecisionUpAt) * 1000.0 / QpcFreq) < SwMinRel)
			return
		}
	if (SwPreK)
		{
		SwPreEnd("reel")
		return
		}
	if (SwParkAt and SwParkWait())
		return
	send {lbutton down}
	PrecisionDown := true
	DllCall("QueryPerformanceCounter", "Int64*", PrecisionDownAt)
	PrecisionResendAt := PrecisionDownAt
	return
	}
DllCall("QueryPerformanceCounter", "Int64*", ReelNow)
if (!GetKeyState("LButton") or ((ReelNow - PrecisionResendAt) * 1000.0 / QpcFreq) >= 400)
	{
	if (SwPreK)
		{
		SwPreEnd("reel")
		return
		}
	if (SwParkAt and SwParkWait())
		return
	send {lbutton down}
	PrecisionResendAt := ReelNow
	}
return

PrecisionRelease:
if (PrecisionDown)
	{
	SwMinHold := (SpecialRod = "Requiem") ? ReelMinHold : ((SpecialRod = "Stellarwave Melody" and SwPhase) ? 250 : 0)
	if (SwMinHold > 0 and PrecisionDownAt)
		{
		DllCall("QueryPerformanceCounter", "Int64*", ReelNow)
		if (((ReelNow - PrecisionDownAt) * 1000.0 / QpcFreq) < SwMinHold)
			return
		}
	send {lbutton up}
	PrecisionDown := false
	DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
	return
	}
if (GetKeyState("LButton") and !SwPressK)
	send {lbutton up}
return

StabilizeBurst:
if (SpecialRod = "Requiem" or (SpecialRod = "Stellarwave Melody" and SwPhase))
	return
gosub, CaptureFishBar
if (!BarPresent() and !FishLineVisible() and FindArrowX() < 0)
	return
if (UiHandsOff(true))
	return
loop, %StabilizerLoop%
	{
	send {lbutton down}
	send {lbutton up}
	}
return

;====================================================================================================;

BarMinigameOver:
if (SwPressK)
	SwPressEnd()
SwWantK := 0
RodKeyEnd()
NoFishAt := 0
BarLiveL := -1
BarLiveR := -1
BarLiveMiss := 0
BarWLive := -1
BarLiveOnlyAt := 0
NoFishAt := 0
if (!MgCastCharged and GetKeyState("LButton"))
	gosub, CastChargeCheck
send {lbutton up}
send {rbutton up}
PrecisionDown := false
MgInPlay := false
WhCatches := WhCatches + 1
KbCatches := KbCatches + 1
WhLastCatchTick := A_TickCount
WhStalled := false
if (WebhookOnCatch)
	WhEvent("catch")
settimer, BarCalculationFailsafe, off
send {lbutton up}
send {rbutton up}
if (MgCastCharged)
	{
	MgCastCharged := false
	if (RodSlotKey != "")
		ForceReEquip := true
	}

tooltip, , , , 10
tooltip, , , , 11
tooltip, , , , 12
tooltip, , , , 13
tooltip, , , , 15
gosub, HideHud
sleep %RestartDelay%
goto RestartMacro

;====================================================================================================;

KeeperRun:

KbBusy := true
SetBatchLines, -1
KbLastResult := ""
KbStatus := "opening"
KbRecharged := 0
MouseGetPos, KbSaveX, KbSaveY
send {lbutton up}
send {rbutton up}
tooltip, Current Task: Keeperbound Recharge, %TooltipX%, %Tooltip7%, 7

if (KeeperRelicKey = "")
	{
	KbLastResult := "no relic key set"
	goto KeeperBail
	}
if (RobloxHwnd)
	{
	WinActivate, ahk_id %RobloxHwnd%
	WinWaitActive, ahk_id %RobloxHwnd%, , 3
	sleep 300
	}

gosub, KeeperClearDialog

KbWant := Round(KeeperRecharges)
if (KbWant < 1)
	KbWant := 1
if (KbWant > 20)
	KbWant := 20

KbManual := (KbSpot("enchant", KbEx, KbEy) and KbSpot("confirm", KbCx, KbCy))
KbStatus := "recharging"

if (KbManual)
	{
	tooltip, Action: Open Inventory, %TooltipX%, %Tooltip8%, 8
	KbKey(KeeperInvKey)
	sleep %KeeperOpenDelay%

	tooltip, Action: Equip Relic, %TooltipX%, %Tooltip8%, 8
	KbKey(KeeperRelicKey)
	sleep %KeeperStepDelay%

	KbI := 0
	while (KbI < KbWant and MacroRunning)
		{
		KbI++
		tooltip, Action: Enchant Rod, %TooltipX%, %Tooltip8%, 8
		KbTapSaved(KbEx, KbEy)
		sleep %KeeperStepDelay%
		tooltip, Action: Confirm, %TooltipX%, %Tooltip8%, 8
		KbTapSaved(KbCx, KbCy)
		sleep %KeeperStepDelay%
		KbRecharged++
		if (KbI < KbWant)
			sleep %KeeperBetweenDelay%
		}
	KbLastResult := "pressed " . KbRecharged . " of " . KbWant
	goto KeeperBail
	}

; ---- no saved positions: find the buttons instead ------------------------------------------
tooltip, Action: Open Inventory, %TooltipX%, %Tooltip8%, 8
if (!KbWaitFor("enchant", KbEx, KbEy, 700))
	{
	KbKey(KeeperInvKey)
	if (!KbWaitFor("enchant", KbEx, KbEy, KeeperOpenDelay + 3000))
		{
		KbKey(KeeperInvKey)
		if (!KbWaitFor("enchant", KbEx, KbEy, KeeperOpenDelay + 3000))
			{
			KbLastResult := "could not open the inventory"
			goto KeeperBail
			}
		}
	}

tooltip, Action: Equip Relic, %TooltipX%, %Tooltip8%, 8
KbKey(KeeperRelicKey)
sleep %KeeperStepDelay%

KbGuard := 0
Loop
	{
	KbGuard++
	if (KbGuard > 24 or !MacroRunning or KbRecharged >= KbWant)
		break
	tooltip, Action: Enchant Rod, %TooltipX%, %Tooltip8%, 8
	KbTap(KbEx, KbEy)
	if (!KbWaitFor("confirm", KbCx, KbCy, 3500))
		{
		KbLastResult := "Enchant Rod did nothing - try setting the button positions"
		break
		}
	sleep 300
	tooltip, Action: Confirm, %TooltipX%, %Tooltip8%, 8
	KbTap(KbCx, KbCy)
	sleep %KeeperStepDelay%
	if (!KbGone("confirm", 3000))
		gosub, KeeperClearDialog
	KbRecharged++
	KbLastResult := ""
	if (KbRecharged < KbWant)
		sleep %KeeperBetweenDelay%
	}
if (KbLastResult != "")
	KbLastResult := "recharged " . KbRecharged . " of " . KbWant . " - " . KbLastResult
else
	KbLastResult := "recharged " . KbRecharged . " of " . KbWant

KeeperBail:
gosub, KeeperClearDialog
tooltip, Action: Close Inventory, %TooltipX%, %Tooltip8%, 8
KbGuard := 0
while (KbGuard < 4)
	{
	KbGuard++
	if (KbGone("enchant", 1200))
		break
	KbKey(KeeperInvKey)
	sleep %KeeperOpenDelay%
	}
if (!KbGone("enchant", 1200))
	KbLastResult .= " (inventory still open)"

tooltip, Action: Select Rod, %TooltipX%, %Tooltip8%, 8
sleep 300
ForceReEquip := true
MouseMove, KbSaveX, KbSaveY
tooltip, , , , 8
KbStatus := (KbRecharged > 0) ? "done" : "failed"
WhEvent("keeper", ((KbStatus = "done") ? "Done: " : "Failed: ") . KbLastResult)
KbCatches := 0
KbBusy := false
SetBatchLines, -1
return

;====================================================================================================;

KeeperClearDialog:
KbClr := 0
while (KbClr < 4 and KbFind("confirm", KbCx, KbCy))
	{
	KbClr++
	if (KbFind("confirm", KbRx, KbRy, "red"))
		KbTap(KbRx, KbRy)
	else
		break
	sleep 900
	}
return

;====================================================================================================;

AquariumRun:

AqBusy := true
SetBatchLines, -1
AqBuys := 0
AqUses := 0
AqUseOnly := false
AqHoverOk := false
AqLastResult := ""
AqStatus := "opening"
MouseGetPos, AqSaveX, AqSaveY
send {lbutton up}
send {rbutton up}
tooltip, Current Task: Auto Aquarium, %TooltipX%, %Tooltip7%, 7
tooltip, Action: Open Aquariums, %TooltipX%, %Tooltip8%, 8

if (RobloxHwnd)
	{
	WinActivate, ahk_id %RobloxHwnd%
	WinWaitActive, ahk_id %RobloxHwnd%, , 3
	sleep 350
	}

if (!AqPanelSure())
	{
	AqTap(AqNavX, AqNavY)
	AqWaitPanel(1)
	}
if (!AqPanelSure())
	AqRecoverRow()
if (!AqPanelSure())
	{
	AqLastResult := "could not find the fish food panel"
	AqStatus := "failed"
	WhEvent("aquarium", "Failed: " . AqLastResult)
	MouseMove, AqSaveX, AqSaveY
	tooltip, , , , 8
	AqNextTick := A_TickCount + (Round(AquariumEveryMin) * 60000)
	AqBusy := false
	SetBatchLines, -1
	return
	}

AqStatus := "feeding"
AqCap := Round(AquariumFoodCount)
if (AqCap < 10)
	AqCap := 10

tooltip, Action: Scroll To Start, %TooltipX%, %Tooltip8%, 8
AqMeasurePitch()

AqUseOnly := false
gosub, AquariumSweep

if (AqBuys > 0 and MacroRunning)
	{
	tooltip, Action: Use New Fish Food, %TooltipX%, %Tooltip8%, 8
	AqUseOnly := true
	gosub, AquariumSweep
	}

tooltip, Action: Back To Start, %TooltipX%, %Tooltip8%, 8
AqScrollHome()

AqLastResult := "bought " . AqBuys . ", used " . AqUses
AqStatus := "done"

AquariumClose:
tooltip, Action: Close Aquariums, %TooltipX%, %Tooltip8%, 8
if (AqPanelSure())
	{
	AqTap(AqNavX, AqNavY)
	AqWaitPanel(0)
	}
MouseMove, AqSaveX, AqSaveY
tooltip, , , , 8
AqNextTick := A_TickCount + (Round(AquariumEveryMin) * 60000)
if (AqStatus = "done")
	WhEvent("aquarium", "Done: " . AqLastResult)
else
	WhEvent("aquarium", "Stopped: " . ((AqLastResult != "") ? AqLastResult : AqStatus))
AqBusy := false
SetBatchLines, -1
return

;====================================================================================================;

;====================================================================================================;

AquariumSweep:
AqDone := 0
AqHitShop := false
AqScrollHome()

AqShiftAcc := 0
AqSeenMax := -999999
AqHalf := AqCardPitch // 2
if (AqHalf < 20)
	AqHalf := 20
AqStep := 1
AqStall := 0
AqGuard := 0
AqScan()
Loop
	{
	AqGuard++
	if (AqGuard > 60 or !MacroRunning or AqDone >= AqCap)
		break
	gosub, AquariumHandleNew
	if (AqHitShop)
		break
	AqPrevLeft := AqLeftX()
	AqOldX := []
	AqOldN := AqBtnN
	AqI := 1
	while (AqI <= AqOldN)
		{
		AqOldX.Push(AqBtnCX[AqI])
		AqI++
		}
	tooltip, Action: Next Fish Food, %TooltipX%, %Tooltip8%, 8
	if (!AqWheel(AqStep, 1))
		break
	if (AqScan() < 1)
		{
		AqBack := 0
		while (AqBack < AqStep + 3)
			{
			AqBack++
			if (!AqWheel(1, -1))
				break
			if (AqScan() >= 1)
				break
			}
		if (AqBtnN >= 1)
			{
			AqShiftAcc := AqShiftAcc + AqShiftBetween(AqOldX, AqOldN, AqBtnCX, AqBtnN, AqCardPitch)
			gosub, AquariumHandleNew
			}
		break
		}
	if (AqLeftX() = AqPrevLeft)
		{
		AqStall++
		if (AqStall >= 5)
			break
		}
	else
		AqStall := 0
	AqMoved := AqShiftBetween(AqOldX, AqOldN, AqBtnCX, AqBtnN, AqCardPitch)
	AqShiftAcc := AqShiftAcc + AqMoved
	}
return

;====================================================================================================;

AquariumHandleNew:
AqLstN := AqBtnN
AqLstX := []
AqLstY := []
AqLstK := []
AqI := 1
while (AqI <= AqLstN)
	{
	AqLstX.Push(AqBtnCX[AqI])
	AqLstY.Push(AqBtnCY[AqI])
	AqLstK.Push(AqBtnKind[AqI])
	AqI++
	}

AqI := 1
while (AqI <= AqLstN)
	{
	if (!MacroRunning or AqDone >= AqCap)
		break
	AqCx := AqLstX[AqI]
	AqCy := AqLstY[AqI]
	AqKind := AqLstK[AqI]
	AqContentX := AqCx + AqShiftAcc
	if (AqContentX <= AqSeenMax + AqHalf)
		{
		AqI++
		continue
		}
	AqSeenMax := AqContentX
	if (AqKind = "buy" and AqUseOnly)
		{
		AqHitShop := true
		break
		}
	if (AqKind = "buy" and AqBuys >= AquariumMaxBuys)
		{
		AqI++
		continue
		}
	AqDone++
	if (AqKind = "buy")
		{
		tooltip, Action: Buy Fish Food, %TooltipX%, %Tooltip8%, 8
		AqBuys++
		}
	else
		{
		tooltip, Action: Use Fish Food, %TooltipX%, %Tooltip8%, 8
		AqUses++
		}
	AqTap(AqCx, AqCy)
	sleep %AquariumStepDelay%
	AqScan()
	AqI++
	}
AqScan()
return

;====================================================================================================;

StopSweep:
StopSweepTicks++
Loop, 10
	tooltip, , , , % A_Index + 6
gosub, HideHud
if (StopSweepTicks >= 60)
	{
	settimer, StopSweep, off
	gosub, RefreshHints
	}
return

;====================================================================================================;

Idle:

if (SwPressK)
	SwPressEnd()
SwWantK := 0
RodKeyEnd()
if (SpecialRod = "Black Fairy")
	FairyReset()
if (SpecialRod = "Recordbreaker")
	RbReset()
send {lbutton up}
send {rbutton up}
PrecisionDown := false
if (SwPreK)
	SwPreEnd("stop")
AqBusy := false
KbBusy := false
MacroPreview := false
MgInPlay := false
settimer, WhTick, off
if (WhStartTick)
	WhEvent("stop")
WhStartTick := 0
settimer, runtime, off
settimer, NavigationShakeFailsafe, off
settimer, BarCalculationFailsafe, off

GuiControl, 1:, StartStopDisplay, ▶ Start
gosub, RefreshRunChip

send {lbutton up}
send {rbutton up}
send {shift up}

tooltip, , , , 6
tooltip, , , , 7
tooltip, , , , 8
tooltip, , , , 9
tooltip, , , , 10
tooltip, , , , 11
tooltip, , , , 12
tooltip, , , , 13
tooltip, , , , 14
tooltip, , , , 15
tooltip, , , , 16
gosub, HideHud
gosub, RefreshHints

return

;====================================================================================================;

RefreshHints:
if (DetTesting)
	return
if (MacroRunning)
	{
	tooltip, Press "%StartStopKey%" to Stop, %TooltipX%, %Tooltip4%, 4
	tooltip, Press "%ReloadKey%" to Reload, %TooltipX%, %Tooltip5%, 5
	tooltip, , , , 6
	}
else
	{
	tooltip, Press "%StartStopKey%" to Start, %TooltipX%, %Tooltip4%, 4
	tooltip, Press "%ReloadKey%" to Reload, %TooltipX%, %Tooltip5%, 5
	tooltip, Press "%ExitKey%" to Exit, %TooltipX%, %Tooltip6%, 6
	}
return

;====================================================================================================;

EnsureConfigFiles:

if !InStr(FileExist(ProfilesDir), "D")
	FileCreateDir, %ProfilesDir%

if !FileExist(DefaultProfileFile)
	gosub, BuildDefaultProfile

if !FileExist(SettingsFile)
	{
	IniWrite, Default, %SettingsFile%, Profiles, ActiveProfile
	IniWrite, p, %SettingsFile%, Hotkeys, StartStop
	IniWrite, o, %SettingsFile%, Hotkeys, Reload
	IniWrite, m, %SettingsFile%, Hotkeys, Exit
	IniWrite, 0, %SettingsFile%, GUI, AlwaysOnTop
	IniWrite, 0, %SettingsFile%, GUI, KeepOpen
	IniWrite, 0, %SettingsFile%, GUI, AutoSave
	IniWrite, 0, %SettingsFile%, Meta, FirstRunDone
	}

return

;====================================================================================================;

DFCheckForUpdate:
DFLatest := ""
try
	{
	whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	whr.SetTimeouts(2000, 2000, 1500, 1500)
	whr.Open("GET", "https://raw.githubusercontent.com/yatonomacro/DeepFish/main/version.txt", false)
	whr.Send()
	if (whr.Status = 200)
		DFLatest := RegExReplace(whr.ResponseText, "[^0-9.]", "")
	}
catch e
	return
if (DFLatest = "" or DFLatest = DFBetaVersion)
	return
if (!DFVersionNewer(DFLatest, DFBetaVersion))
	return
MsgBox, 0x1024, DeepFish Update Available, % "A new version of DeepFish is available.`n`nYou have: " . DFBetaVersion . "`nLatest: " . DFLatest . "`n`nDownload and install it now?"
IfMsgBox, No
	return
gosub, DFInstallUpdate
return

DFInstallUpdate:
DFTmp := A_ScriptDir . "\DeepFishUpdate.tmp"
DFBak := A_ScriptFullPath . ".bak"
FileDelete, %DFTmp%
DFGot := false
try
	{
	whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	whr.SetTimeouts(5000, 5000, 15000, 30000)
	whr.Open("GET", "https://raw.githubusercontent.com/yatonomacro/DeepFish/main/DeepFish%20BETA%20v" . DFLatest . ".ahk", false)
	whr.Send()
	if (whr.Status = 200)
		{
		ado := ComObjCreate("ADODB.Stream")
		ado.Type := 1
		ado.Open()
		ado.Write(whr.ResponseBody)
		ado.SaveToFile(DFTmp, 2)
		ado.Close()
		DFGot := true
		}
	}
catch e
	DFGot := false
if (!DFGot or !FileExist(DFTmp))
	{
	FileDelete, %DFTmp%
	gosub, DFUpdateManual
	return
	}
FileGetSize, DFSz, %DFTmp%
FileRead, DFChk, %DFTmp%
DFValid := (DFSz > 200000 and InStr(DFChk, "DFBetaVersion := """ . DFLatest . """"))
DFChk := ""
if (!DFValid)
	{
	FileDelete, %DFTmp%
	gosub, DFUpdateManual
	return
	}
FileDelete, %DFBak%
FileCopy, %A_ScriptFullPath%, %DFBak%, 1
FileCopy, %DFTmp%, %A_ScriptFullPath%, 1
if (ErrorLevel)
	{
	if (FileExist(DFBak))
		FileCopy, %DFBak%, %A_ScriptFullPath%, 1
	FileDelete, %DFTmp%
	FileDelete, %DFBak%
	gosub, DFUpdateManual
	return
	}
FileDelete, %DFTmp%
FileDelete, %DFBak%
MsgBox, 0x1040, DeepFish, % "Updated to " . DFLatest . ".`n`nDeepFish will now restart."
Reload
return

DFUpdateManual:
MsgBox, 0x1034, DeepFish, % "The update could not be installed automatically.`n`nOpen the download page instead?"
IfMsgBox, Yes
	Run, https://github.com/yatonomacro/DeepFish
return

DFVersionNewer(a, b) {
	StringSplit, aP, a, .
	StringSplit, bP, b, .
	Loop, 4
		{
		av := aP%A_Index%
		bv := bP%A_Index%
		if (av = "")
			av := 0
		if (bv = "")
			bv := 0
		if (av + 0 > bv + 0)
			return true
		if (av + 0 < bv + 0)
			return false
		}
	return false
}

FirstRunGate:

IniRead, FirstRunDone, %SettingsFile%, Meta, FirstRunDone, 0
if (FirstRunDone = 1)
	return

GateMsg := "IMPORTANT DISCLAIMER`n`n"
GateMsg .= "This will Auto-Subscribe you to the channel.`n`n"
GateMsg .= "OK  =  I understand, continue`n"
GateMsg .= "Cancel  =  Exit"

MsgBox, 0x2021, DeepFish BETA — First Time Setup, %GateMsg%
IfMsgBox, Cancel
	ExitApp

Run, https://www.youtube.com/@yatoark?sub_confirmation=1

Sleep, 3000

WinGetPos,,, W, H, A

CenterX := W // 2
CenterY := H // 2

Click, %CenterX%, %CenterY%

Sleep, 100
Send, {Tab}
Sleep, 100
Send, {Tab}
Sleep, 300
Send, {Enter}
Sleep, 500
Send, {Enter}

IniWrite, 1, %SettingsFile%, Meta, FirstRunDone
FirstRunDone := 1
return

;====================================================================================================;

LoadSettingsFile:

IniRead, ActiveProfile, %SettingsFile%, Profiles, ActiveProfile, Default
IniRead, TotemGlobal, %SettingsFile%, Totem, Global, 0
IniRead, StartStopKey, %SettingsFile%, Hotkeys, StartStop, p
IniRead, ReloadKey, %SettingsFile%, Hotkeys, Reload, o
IniRead, ExitKey, %SettingsFile%, Hotkeys, Exit, m
IniRead, GuiAlwaysOnTop, %SettingsFile%, GUI, AlwaysOnTop, 0
if (GuiAlwaysOnTop != 1)
	GuiAlwaysOnTop := 0
IniRead, GuiKeepOpen, %SettingsFile%, GUI, KeepOpen, 0
if (GuiKeepOpen != 1)
	GuiKeepOpen := 0
IniRead, GuiAutoSave, %SettingsFile%, GUI, AutoSave, 0
if (GuiAutoSave != 1)
	GuiAutoSave := 0
IniRead, ReadThisAccepted, %SettingsFile%, GUI, ReadThisAccepted, 0
if (ReadThisAccepted != 1)
	ReadThisAccepted := 0
hReadThisLockMsg := 0
IniRead, WebhookURL, %SettingsFile%, Webhook, URL, %A_Space%
if (WebhookURL = "ERROR")
	WebhookURL := ""
IniRead, WebhookOn, %SettingsFile%, Webhook, Enabled, 0
IniRead, WebhookShot, %SettingsFile%, Webhook, Screenshot, 0
IniRead, WebhookSummaryMin, %SettingsFile%, Webhook, SummaryMinutes, 10
IniRead, WebhookStallMin, %SettingsFile%, Webhook, StallMinutes, 10
IniRead, WebhookOnCatch, %SettingsFile%, Webhook, OnCatch, 0
IniRead, WebhookOnAlert, %SettingsFile%, Webhook, OnAlert, 0
if (WebhookOn != 1)
	WebhookOn := 0
if (WebhookShot != 1)
	WebhookShot := 0
if (WebhookOnCatch != 1)
	WebhookOnCatch := 0
if (WebhookOnAlert != 1)
	WebhookOnAlert := 0
if (WebhookSummaryMin < 1)
	WebhookSummaryMin := 10
if (WebhookStallMin < 1)
	WebhookStallMin := 10

ActiveProfileFile := ProfilesDir . "\" . ActiveProfile . ".ini"
if !FileExist(ActiveProfileFile)
	{
	ActiveProfile := "Default"
	ActiveProfileFile := DefaultProfileFile
	IniWrite, Default, %SettingsFile%, Profiles, ActiveProfile
	}

return

;====================================================================================================;

LoadActiveProfile:

ConfigWarnings := ""

for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	def := f[3]
	type := f[4]
	SrcFile := (sec = "Aquarium" or sec = "Keeper" or (TotemGlobal and sec = "Totem")) ? SettingsFile : ActiveProfileFile
	IniRead, val, %SrcFile%, %sec%, %key%, %def%
	if (val = "ERROR" and def = "")
		val := ""
	if (val = "" and def != "")
		val := def
	if (!ProfFieldOk(type, val))
		{
		ConfigWarnings .= key . "`n"
		val := def
		IniWrite, %val%, %SrcFile%, %sec%, %key%
		}
	if (type = "bool")
		val := (val = "true") ? true : false
	%key% := val
	}

TotemSelSanitize()
if (ConfigWarnings != "")
	msgbox, 4144, DeepFish - Config Notice, One or more settings in "%ActiveProfile%.ini" were invalid and have been reset to defaults:`n`n%ConfigWarnings%

gosub, AstraMigrateColours
gosub, RefreshControlModes

return

;====================================================================================================;

ProfFieldOk(type, ByRef val) {
	if (type = "bool")
		return (val = "true" or val = "false")
	if (type = "shakemode")
		{
		if (val = "Click")
			val := "Navigation"
		return (val = "Navigation" or val = "Disabled")
		}
	if (type = "specialrod")
		{
		if (val = "Pinion Aria")
			val := "Pinions Aria"
		return (val = "None" or val = "Pinions Aria" or val = "Requiem" or val = "Darkheart" or val = "Bellona's Waraxe" or val = "Dreambreaker" or val = "Tranquility" or val = "Noiseform" or val = "Verdant Oath" or val = "Lullaby" or val = "Castbound" or val = "Remembrance" or val = "MiguRod" or val = "Halibut Harpoon" or val = "Splitbranch Twig" or val = "Astraenus Serenade" or val = "Tryhard Rod" or val = "Chasm Stalker" or val = "Stellarwave Melody" or val = "Black Fairy" or val = "Recordbreaker")
		}
	if (type = "remembrancemode")
		return (val = "Living" or val = "Departed")
	if (type = "rodkey")
		return (val = "Shift" or val = "Ctrl" or val = "Alt" or val = "Space" or val = "F")
	if (type = "controlmode")
		{
		if (val = "Classic")
			val := "Manual"
		return (val = "Manual" or val = "Precision" or val = "Lines")
		}
	if (type = "castmode")
		return (val = "Normal" or val = "Perfect")
	if (type = "totemsel")
		return (val = "None" or val = "Day" or val = "Night" or val = "Clearcast" or val = "Aurora" or val = "Starfall" or val = "Eclipse" or val = "Tempest" or val = "Windset" or val = "Smokescreen" or val = "Shiny" or val = "Sparkling" or val = "Mutation")
	if (type = "num")
		{
		if val is number
			return true
		return false
		}
	return true
}

MgShareFields() {
	global ProfileFields
	static Cached := ""
	if (IsObject(Cached))
		return Cached
	Cached := []
	for i, f in ProfileFields
		{
		if (f[1] = "Minigame" or f[1] = "Tuning" or f[2] = "FishBarColorTolerance")
			Cached.Push(f)
		}
	return Cached
}

MgShareHash(txt) {
	h := 2166136261
	Loop, Parse, txt
		{
		h := h ^ Asc(A_LoopField)
		h := (h * 16777619) & 0xFFFFFFFF
		}
	return Format("{:04X}", (h ^ (h >> 16)) & 0xFFFF)
}

MgShareSig() {
	sig := ""
	for i, f in MgShareFields()
		sig .= f[2] . ","
	return MgShareHash(sig)
}

BuildDefaultProfile:

for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	val := f[3]
	IniWrite, %val%, %DefaultProfileFile%, %sec%, %key%
	}

return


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

PerfectCastLoop:
if (!MacroRunning)
	{
	tooltip, , , , 8
	gosub, HideCastHud
	return
	}
DllCall("QueryPerformanceCounter", "Int64*", PCNow)
PCElapsed := (PCNow - PCStart) / QpcFreq
if (PCElapsed > PerfectFailTimeout)
	{
	tooltip, Action: Perfect cast timed out - released, %TooltipX%, %Tooltip8%, 8
	gosub, HideCastHud
	return
	}

if (PCGreenY < 0)
	{
	PCVerifyOff := (PCElapsed > 1.5)
	if (!PerfectAcquireGreen())
		{
		tooltip, Action: Looking for cast bar, %TooltipX%, %Tooltip8%, 8
		goto PerfectCastLoop
		}
	PCLostCount := 0
	gosub, ShowCastHud
	}

PCState := PerfectTrackFrame()
if (PCState = 0)
	{
	PCLostCount++
	if (PCLostCount >= 6)
		{
		PCGreenY := -1
		PCLostCount := 0
		}
	goto PerfectCastLoop
	}
PCLostCount := 0
if (PCState = 1)
	{
	tooltip, Action: Perfect cast - bar empty`, waiting, %TooltipX%, %Tooltip8%, 8
	goto PerfectCastLoop
	}

PCTotal := PCWhiteBottom - PCGreenY
if (PCTotal <= 0)
	goto PerfectCastLoop

PCFill := (1 - ((PCWhiteTop - PCGreenY) / PCTotal)) * 100

if (PCFill >= 90)
	PCSawTop := true
if (PCSawTop and PCFill <= 10)
	{
	PCCycles++
	PCSawTop := false
	}

PCOffset := 0.0
if (PCLastFill >= 0)
	{
	PCdt := (PCCapT - PCLastT) / QpcFreq
	if (PCdt > 0.0005)
		{
		PCFrameDt := PCdt
		PCChange := PCFill - PCLastFill
		if (PCChange > 0.5)
			PCDir := 1
		else if (PCChange < -0.5)
			PCDir := -1
		if (PCChange < -50)
			{
			PCSpeedSum := 0.0
			PCSpeedCount := 0
			PCReachedBottom := false
			PCValidFrames := 0
			PCLastFill := -1
			}
		else
			{
			if (PCChange > 0)
				{
				PCSpeedSum += PCChange / PCdt
				PCSpeedCount++
				if (PCSpeedCount > 20)
					{
					PCSpeedSum := PCSpeedSum * 20 / PCSpeedCount
					PCSpeedCount := 20
					}
				}
			if (PCSpeedCount > 0)
				{
				PCAvgSpeed := PCSpeedSum / PCSpeedCount
				PCOffset := 1.5 * Ln(1 + PCAvgSpeed / 25.0)
				if (PerfectReleaseTiming < 0)
					{
					PCBaseMult := 1.0 - (PerfectReleaseTiming / 5.0)
					PCScale := (PCAvgSpeed / 100.0) ** 2
					if (PCScale > 6.0)
						PCScale := 6.0
					PCOffset := PCOffset * (PCBaseMult + (PCBaseMult - 1.0) * PCScale)
					}
				if (PCOffset > 50.0)
					PCOffset := 50.0
				}
			}
		}
	}

PCPredicted := PCFill + PCOffset

if (!PCReachedBottom)
	{
	PCValidFrames++
	if (PCPredicted <= (5.0 + PCOffset) or PCValidFrames >= 3)
		{
		PCReachedBottom := true
		PCLastFill := -1
		PCSpeedSum := 0.0
		PCSpeedCount := 0
		}
	}

if (PerfectReleaseTiming <= 0)
	PCThreshold := 95.5
else
	{
	PCThreshold := 95.5 + (PerfectReleaseTiming / 50.0) * 4.5
	if (PCThreshold > 100)
		PCThreshold := 100
	}

if (PCReachedBottom and PCCycles >= PCWaitN and PCDir > 0 and PCPredicted >= PCThreshold)
	{
	send {lbutton up}
	PCReleased := true
	gosub, HideCastHud
	return
	}

if (PCReachedBottom and PCCycles >= PCWaitN and PCDir > 0 and PCSpeedCount >= 3 and PCAvgSpeed > 1 and PCFrameDt > 0)
	{
	PCLead := ((PCThreshold - PCPredicted) / PCAvgSpeed) + 0.010
	DllCall("QueryPerformanceCounter", "Int64*", PCNowR)
	PCLatency := (PCNowR - PCCapT) / QpcFreq
	if (PCLead < PCFrameDt + PCLatency)
		{
		PCWaitMs := (PCLead - PCLatency) * 1000
		if (PCWaitMs > 250)
			PCWaitMs := 250
		if (PCWaitMs > 0)
			PreciseSleep(PCWaitMs)
		send {lbutton up}
		PCReleased := true
		gosub, HideCastHud
		return
		}
	}

CastHudMark(PCGreenY, Round(PCWhiteTop - (PCOffset / 100.0) * PCTotal), PCWhiteBottom, PCGreenL, PCGreenR)
if ((PCCapT - PCTipT) / QpcFreq >= 0.12)
	{
	PCTipT := PCCapT
	PCFillDbg := Round(PCPredicted)
	PCGateDbg := PCReachedBottom ? "armed" : "arming"
	if (PCCycles < PCWaitN)
		PCGateDbg := "watching swing " . (PCCycles + 1) . "/" . PCWaitN
	tooltip, Action: Perfect %PCFillDbg%`% / %PCThreshold%`% (%PCGateDbg%), %TooltipX%, %Tooltip8%, 8
	}

PCLastFill := PCFill
PCLastT := PCCapT
goto PerfectCastLoop

;====================================================================================================;

PerfectAcquireGreen() {
	global PCGreenY, PCGreenL, PCGreenR, PerfectGreenColor, PerfectGreenTolerance
	global PCSearchTop, PCSearchBottom, WindowLeft, WindowTop, WindowWidth
	global hPCFullDC, hPCFullBM, pPCFullBits, PCFullW, PCFullH, hPCFullOld
	global PCLastGoodY, PCPrmG, PCPrmGI

	pFn := PcFindPixFn()
	if (!pFn)
		return PerfectAcquireGreenAhk()

	w := WindowWidth
	h := PCSearchBottom - PCSearchTop
	if (w < 8 or h < 8)
		return false

	if (PCFullW != w or PCFullH != h or !hPCFullDC)
		{
		if (hPCFullDC)
			{
			DllCall("SelectObject", "Ptr", hPCFullDC, "Ptr", hPCFullOld)
			DllCall("DeleteObject", "Ptr", hPCFullBM)
			DllCall("DeleteDC", "Ptr", hPCFullDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hPCFullDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hPCFullBM := DllCall("CreateDIBSection", "Ptr", hPCFullDC, "Ptr", &bi, "UInt", 0, "Ptr*", pPCFullBits, "Ptr", 0, "UInt", 0, "Ptr")
		hPCFullOld := DllCall("SelectObject", "Ptr", hPCFullDC, "Ptr", hPCFullBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		PCFullW := w
		PCFullH := h
		}

	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("BitBlt", "Ptr", hPCFullDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft, "Int", WindowTop + PCSearchTop, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	PcSetPrm(PCPrmG, PerfectGreenColor, PerfectGreenTolerance, 1, 0)
	PcSetPrm(PCPrmGI, PerfectGreenColor, PerfectGreenTolerance, 1, 1)

	gRow := -1
	gl := -1
	gr := -1
	Loop, 2
		{
		narrow := (A_Index = 1 and PCLastGoodY >= 0)
		if (narrow)
			{
			y0 := PCLastGoodY - PCSearchTop - 70
			if (y0 < 0)
				y0 := 0
			y1 := PCLastGoodY - PCSearchTop + 70
			if (y1 > h)
				y1 := h
			}
		else
			{
			y0 := 0
			y1 := h
			}
		y := y0
		while (y < y1)
			{
			if (DllCall(pFn, "Ptr", pPCFullBits + y * w * 4, "Int", w, "Int", 4, "Ptr", &PCPrmG, "Int") < 0)
				{
				y++
				continue
				}
			if (!PcRowRun(pPCFullBits + y * w * 4, w, PCPrmG, PCPrmGI, lo, hi))
				{
				y++
				continue
				}
			if ((hi - lo + 1) >= 6 and (hi - lo + 1) < 60 and PcCapVerify(y, lo, hi))
				{
				gRow := y
				gl := lo
				gr := hi
				break
				}
			y++
			while (y < h and PcFind(pPCFullBits + y * w * 4, w, 4, PCPrmG) >= 0)
				y++
			}
		if (gRow >= 0 or !narrow)
			break
		}
	if (gRow < 0)
		return false

	PCGreenY := PCSearchTop + gRow
	PCGreenL := gl
	PCGreenR := gr
	PCLastGoodY := PCGreenY
	return true
}

PerfectTrackFrame() {
	global PCGreenY, PCGreenL, PCGreenR, PCWhiteTop, PCWhiteBottom, PCSearchBottom, PCCapT
	global PerfectGreenColor, PerfectWhiteColor, PerfectGreenTolerance, PerfectWhiteTolerance
	global WindowLeft, WindowTop, WindowWidth
	global hPCColDC, hPCColBM, pPCColBits, PCColW, PCColH, hPCColOld
	global PCPrmG, PCPrmGI, PCPrmW, PCPrmWI

	if (!PcFindPixFn())
		return PerfectTrackFrameAhk()

	w := 160
	mid := Round((PCGreenL + PCGreenR) / 2)
	sx := mid - 80
	if (sx < 0)
		sx := 0
	if (sx + w > WindowWidth)
		sx := WindowWidth - w
	if (sx < 0)
		return 0

	sy := PCGreenY - 50
	if (sy < 0)
		sy := 0
	h := PCSearchBottom - sy
	if (h < 8)
		return 0

	if (PCColW != w or PCColH != h or !hPCColDC)
		{
		if (hPCColDC)
			{
			DllCall("SelectObject", "Ptr", hPCColDC, "Ptr", hPCColOld)
			DllCall("DeleteObject", "Ptr", hPCColBM)
			DllCall("DeleteDC", "Ptr", hPCColDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hPCColDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hPCColBM := DllCall("CreateDIBSection", "Ptr", hPCColDC, "Ptr", &bi, "UInt", 0, "Ptr*", pPCColBits, "Ptr", 0, "UInt", 0, "Ptr")
		hPCColOld := DllCall("SelectObject", "Ptr", hPCColDC, "Ptr", hPCColBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		PCColW := w
		PCColH := h
		}

	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("QueryPerformanceCounter", "Int64*", PCCapT)
	DllCall("BitBlt", "Ptr", hPCColDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft + sx, "Int", WindowTop + sy, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	PcSetPrm(PCPrmG, PerfectGreenColor, PerfectGreenTolerance, 1, 0)
	PcSetPrm(PCPrmGI, PerfectGreenColor, PerfectGreenTolerance, 1, 1)
	PcSetPrm(PCPrmW, PerfectWhiteColor, PerfectWhiteTolerance, 2, 0)
	PcSetPrm(PCPrmWI, PerfectWhiteColor, PerfectWhiteTolerance, 2, 1)

	scanTo := (h < 110) ? h : 110
	gRow := -1
	gl := -1
	gr := -1
	yPrev := PCGreenY - sy
	for i, y in [yPrev, yPrev - 1, yPrev + 1, yPrev - 2, yPrev + 2]
		{
		if (y < 0 or y >= scanTo)
			continue
		if (PcRowRun(pPCColBits + y * w * 4, w, PCPrmG, PCPrmGI, lo, hi) and (hi - lo + 1) >= 6 and (hi - lo + 1) < 60)
			{
			gRow := y
			gl := lo
			gr := hi
			break
			}
		}
	if (gRow < 0)
		{
		y := 0
		while (y < scanTo)
			{
			if (PcRowRun(pPCColBits + y * w * 4, w, PCPrmG, PCPrmGI, lo, hi) and (hi - lo + 1) >= 6 and (hi - lo + 1) < 60)
				{
				gRow := y
				gl := lo
				gr := hi
				break
				}
			y++
			}
		}
	if (gRow < 0)
		return 0

	PCGreenY := sy + gRow
	PCGreenL := sx + gl
	PCGreenR := sx + gr

	cx := (gl + gr) // 2
	x0 := cx - 6
	if (x0 < 0)
		x0 := 0
	x1 := cx + 5
	if (x1 > w - 1)
		x1 := w - 1
	top := -1
	x := x0
	while (x <= x1)
		{
		k := PcFind(pPCColBits + (gRow * w + x) * 4, h - gRow, w * 4, PCPrmW)
		if (k >= 0 and (top < 0 or gRow + k < top))
			top := gRow + k
		x++
		}
	if (top < 0)
		return 1

	bot := top
	x := x0
	while (x <= x1)
		{
		cb := top - 1
		y := top
		Loop
			{
			k := PcFind(pPCColBits + (y * w + x) * 4, (h - y < 17) ? (h - y) : 17, w * 4, PCPrmW)
			if (k < 0 or k > 16)
				break
			y := y + k
			j := PcFind(pPCColBits + ((y + 1) * w + x) * 4, h - y - 1, w * 4, PCPrmWI)
			if (j < 0)
				{
				cb := h - 1
				break
				}
			cb := y + j
			y := cb + 1
			}
		if (cb > bot)
			bot := cb
		x++
		}

	PCWhiteTop := sy + top
	PCWhiteBottom := sy + bot
	return 2
}

; ---- pixel finder -------------------------------------------------------------------------------------

PcSetPrm(ByRef prm, rgbHex, tol, mode, inv) {
	bgr := ToBGR(ColMain(rgbHex))
	VarSetCapacity(prm, 24, 0)
	NumPut((bgr >> 16) & 0xFF, prm, 0, "Int")
	NumPut((bgr >> 8) & 0xFF, prm, 4, "Int")
	NumPut(bgr & 0xFF, prm, 8, "Int")
	NumPut(tol, prm, 12, "Int")
	NumPut(mode, prm, 16, "Int")
	NumPut(inv, prm, 20, "Int")
}

PcFind(p, n, stride, ByRef prm) {
	if (n <= 0)
		return -1
	pFn := PcFindPixFn()
	if (pFn)
		return DllCall(pFn, "Ptr", p, "Int", n, "Int", stride, "Ptr", &prm, "Int")
	return PcFindPixAhk(p, n, stride, NumGet(prm, 0, "Int"), NumGet(prm, 4, "Int"), NumGet(prm, 8, "Int"), NumGet(prm, 12, "Int"), NumGet(prm, 16, "Int"), NumGet(prm, 20, "Int"))
}

PcRowRun(rowP, w, ByRef prm, ByRef prmInv, ByRef lo, ByRef hi) {
	lo := -1
	hi := -1
	x := 0
	while (x < w)
		{
		i := PcFind(rowP + x * 4, w - x, 4, prm)
		if (i < 0)
			break
		rs := x + i
		re := rs
		Loop
			{
			j := PcFind(rowP + (re + 1) * 4, w - re - 1, 4, prmInv)
			if (j < 0)
				{
				re := w - 1
				break
				}
			re := re + j
			k := PcFind(rowP + (re + 1) * 4, (w - re - 1 < 3) ? (w - re - 1) : 3, 4, prm)
			if (k < 0 or k > 2)
				break
			re := re + 1 + k
			}
		if (re - rs + 1 > hi - lo + 1)
			{
			lo := rs
			hi := re
			}
		x := re + 2
		}
	return (lo >= 0)
}

PcCapVerify(gRow, lo, hi) {
	global pPCFullBits, PCFullW, PCFullH, WindowHeight, PCVerifyOff
	if (PCVerifyOff)
		return true
	w := PCFullW
	cx := (lo + hi) // 2
	edge := Round(w * 0.0023)
	if (edge < 4)
		edge := 4
	if (lo - edge < 0 or hi + edge >= w or hi - lo < 3)
		return false
	ok := 0
	tried := 0
	for i, fr in [0.020, 0.040, 0.070, 0.100, 0.145, 0.190]
		{
		y := gRow + Round(WindowHeight * fr)
		if (y >= PCFullH)
			break
		tried++
		p := pPCFullBits + (y * w * 4)
		li := (lo + 2 < cx) ? lo + 2 : cx
		ri := (hi - 2 > cx) ? hi - 2 : cx
		if (!PcBarPx(p, cx) or !PcBarPx(p, li) or !PcBarPx(p, ri))
			continue
		if (Abs(PcLumPx(p, lo + 1) - PcLumPx(p, lo - edge)) < 25)
			continue
		if (Abs(PcLumPx(p, hi - 1) - PcLumPx(p, hi + edge)) < 25)
			continue
		ok++
		}
	if (tried < 3)
		return (ok > 0 and ok = tried)
	return (ok >= 3)
}

PcBarPx(p, x) {
	px := NumGet(p + 0, x * 4, "UInt")
	b := px & 0xFF
	g := (px >> 8) & 0xFF
	r := (px >> 16) & 0xFF
	mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
	mn := (r < g) ? ((r < b) ? r : b) : ((g < b) ? g : b)
	return ((mx < 100 or mn > 150) and (mx - mn) < 45)
}

PcLumPx(p, x) {
	px := NumGet(p + 0, x * 4, "UInt")
	return ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
}

TwigPrompt(ByRef lcx, ByRef rcx, ByRef labY) {
	global WindowLeft, WindowTop, WindowWidth, WindowHeight
	global hTwigDC, hTwigBM, pTwigBits, TwigW, TwigH, hTwigOld
	w := Round(WindowWidth * 0.20)
	h := Round(WindowHeight * 0.41)
	if (w < 60 or h < 60)
		return false
	x0 := Round(WindowWidth * 0.40)
	y0 := Round(WindowHeight * 0.17)
	if (TwigW != w or TwigH != h or !hTwigDC)
		{
		if (hTwigDC)
			{
			DllCall("SelectObject", "Ptr", hTwigDC, "Ptr", hTwigOld)
			DllCall("DeleteObject", "Ptr", hTwigBM)
			DllCall("DeleteDC", "Ptr", hTwigDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hTwigDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hTwigBM := DllCall("CreateDIBSection", "Ptr", hTwigDC, "Ptr", &bi, "UInt", 0, "Ptr*", pTwigBits, "Ptr", 0, "UInt", 0, "Ptr")
		hTwigOld := DllCall("SelectObject", "Ptr", hTwigDC, "Ptr", hTwigBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		TwigW := w
		TwigH := h
		}
	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("BitBlt", "Ptr", hTwigDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft + x0, "Int", WindowTop + y0, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	pbH := Round(h * 0.17)
	white := 0
	y := 0
	while (y < pbH)
		{
		p := pTwigBits + (y * w * 4)
		x := 0
		while (x < w)
			{
			px := NumGet(p + 0, x * 4, "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
			mn := (r < g) ? ((r < b) ? r : b) : ((g < b) ? g : b)
			if (mn > 225 and (mx - mn) < 30)
				white++
			x += 2
			}
		y += 2
		}
	if (white * 4 < (pbH * w) * 0.04)
		return false

	yb := Round(h * 0.878)
	half := w // 2
	lN := 0
	rN := 0
	lSum := 0
	rSum := 0
	ySum := 0
	y := yb
	while (y < h)
		{
		p := pTwigBits + (y * w * 4)
		x := 3
		while (x < w - 3)
			{
			px := NumGet(p + 0, x * 4, "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
			if (mx > 185)
				{
				dark := false
				d := 1
				while (d <= 3)
					{
					q := NumGet(p + 0, (x - d) * 4, "UInt")
					if ((q & 0xFF) < 70 and ((q >> 8) & 0xFF) < 70 and ((q >> 16) & 0xFF) < 70)
						dark := true
					q := NumGet(p + 0, (x + d) * 4, "UInt")
					if ((q & 0xFF) < 70 and ((q >> 8) & 0xFF) < 70 and ((q >> 16) & 0xFF) < 70)
						dark := true
					d++
					}
				if (dark)
					{
					if (x < half)
						{
						lN++
						lSum += x
						}
					else
						{
						rN++
						rSum += x
						}
					ySum += y
					}
				}
			x += 2
			}
		y += 2
		}
	slot := ((h - yb) * half) * 0.035
	if (lN * 4 < slot or rN * 4 < slot)
		return false
	lcx := x0 + Round(lSum / lN)
	rcx := x0 + Round(rSum / rN)
	labY := y0 + Round(ySum / (lN + rN))
	return true
}

PcFindPixAhk(p, n, stride, tB, tG, tR, tol, mode, inv) {
	i := 0
	while (i < n)
		{
		px := NumGet(p + i * stride, 0, "UInt"), b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
		hit := (Abs(b - tB) <= tol and Abs(g - tG) <= tol and Abs(r - tR) <= tol)
		if (!hit and mode = 1 and g > 80 and g - r > 22 and g - b > 22)
			hit := true
		if (!hit and mode = 2 and r > 200 and g > 200 and b > 200)
			{
			mx := r > g ? (r > b ? r : b) : (g > b ? g : b)
			mn := r < g ? (r < b ? r : b) : (g < b ? g : b)
			if (mx - mn < 32)
				hit := true
			}
		if ((hit ? 1 : 0) != inv)
			return i
		i++
		}
	return -1
}

PcFindPixFn() {
	static pFn := "", Hex := "5356575531C04889CE4D63C039D00F8D180100000FB61E0FB66E010FB67E024189DA452B11790341F7DA453B510C0F8F310000004189EA452B5104790341F7DA453B510C0F8F1B0000004189FA452B5108790341F7DA453B510C0F8F05000000E9A2000000458B51104183FA010F852E00000083FD500F8E9B0000004189EA4129FA4183FA160F8E8B0000004189EA4129DA4183FA160F8E7B000000E9660000004183FA020F856C00000081FFC80000000F8E6000000081FDC80000000F8E5400000081FBC80000000F8E480000004189DA4189DB4439D57E034189EA4439DD7D034189EB4439D77E034189FA4439DF7D034189FB4529DA4183FA200F8D15000000E90000000041837914000F841F000000E90B00000041837914000F850F000000FFC04C01C6E9E0FEFFFFB8FFFFFFFF5D5F5E5BC3"
	if (pFn != "")
		return pFn
	pFn := 0
	if (A_PtrSize != 8)
		return 0
	n := StrLen(Hex) // 2
	p := DllCall("VirtualAlloc", "Ptr", 0, "Ptr", n, "UInt", 0x3000, "UInt", 0x04, "Ptr")
	if (!p)
		return 0
	Loop, %n%
		NumPut("0x" . SubStr(Hex, 2 * A_Index - 1, 2), p + 0, A_Index - 1, "UChar")
	if (!DllCall("VirtualProtect", "Ptr", p, "Ptr", n, "UInt", 0x20, "UIntP", oldProt))
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	tw := 240
	VarSetCapacity(tBits, tw * 4, 0)
	seed := 4242
	Loop, %tw%
		{
		seed := Mod(seed * 1103515245 + 12345, 2147483648)
		v := (seed >> 8) & 0xFFFFFF
		m := Mod(A_Index, 23)
		if (m = 3)
			v := 0x61AC4A
		else if (m = 9)
			v := 0xF8FCFF
		else if (m = 14)
			v := 0x30C030
		else if (m = 19)
			v := 0xE0FFE0
		NumPut(v, tBits, (A_Index - 1) * 4, "UInt")
		}
	VarSetCapacity(prm, 24, 0)
	same := true
	sawHit := false
	sawMiss := false
	for i, pt in [[0x4A,0xAC,0x61,20,1,0], [0x4A,0xAC,0x61,20,1,1], [0xF3,0xFE,0xFF,25,2,0], [0xF3,0xFE,0xFF,25,2,1], [0x4A,0xAC,0x61,5,0,0], [0x10,0x20,0x30,0,0,0]]
		{
		Loop, 6
			NumPut(pt[A_Index], prm, (A_Index - 1) * 4, "Int")
		for j, S in [[0, 4], [tw - 1, -4], [5, 12]]
			{
			Loop, 8
				{
				st := S[1] + ((S[2] > 0) ? (A_Index - 1) * 5 : -(A_Index - 1) * 5)
				c := (S[2] > 0) ? ((tw - 1 - st) // (S[2] // 4) + 1) : (st + 1)
				a := DllCall(p, "Ptr", &tBits + st * 4, "Int", c, "Int", S[2], "Ptr", &prm, "Int")
				b := PcFindPixAhk(&tBits + st * 4, c, S[2], pt[1], pt[2], pt[3], pt[4], pt[5], pt[6])
				if (a != b)
					same := false
				if (a >= 0)
					sawHit := true
				else
					sawMiss := true
				}
			}
		}
	if (!same or !sawHit or !sawMiss)
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	pFn := p
	return pFn
}

PerfectAcquireGreenAhk() {
	global PCGreenY, PCGreenL, PCGreenR, PerfectGreenColor, PerfectGreenTolerance
	global PerfectWhiteColor, PerfectWhiteTolerance
	global PCSearchTop, PCSearchBottom, WindowLeft, WindowTop, WindowWidth
	global hPCFullDC, hPCFullBM, pPCFullBits, PCFullW, PCFullH, hPCFullOld
	global PCLastGoodY

	w := WindowWidth
	h := PCSearchBottom - PCSearchTop
	if (w < 8 or h < 8)
		return false

	if (PCFullW != w or PCFullH != h or !hPCFullDC)
		{
		if (hPCFullDC)
			{
			DllCall("SelectObject", "Ptr", hPCFullDC, "Ptr", hPCFullOld)
			DllCall("DeleteObject", "Ptr", hPCFullBM)
			DllCall("DeleteDC", "Ptr", hPCFullDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hPCFullDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hPCFullBM := DllCall("CreateDIBSection", "Ptr", hPCFullDC, "Ptr", &bi, "UInt", 0, "Ptr*", pPCFullBits, "Ptr", 0, "UInt", 0, "Ptr")
		hPCFullOld := DllCall("SelectObject", "Ptr", hPCFullDC, "Ptr", hPCFullBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		PCFullW := w
		PCFullH := h
		}

	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("BitBlt", "Ptr", hPCFullDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft, "Int", WindowTop + PCSearchTop, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	bgr := ToBGR(ColMain(PerfectGreenColor))
	tB := (bgr >> 16) & 0xFF
	tG := (bgr >> 8) & 0xFF
	tR := bgr & 0xFF
	tol := PerfectGreenTolerance

	wbgr := ToBGR(ColMain(PerfectWhiteColor))
	wB := (wbgr >> 16) & 0xFF
	wG := (wbgr >> 8) & 0xFF
	wR := wbgr & 0xFF
	wtol := PerfectWhiteTolerance

	gRow := -1
	gl := -1
	gr := -1
	Loop, 2
		{
		narrow := (A_Index = 1 and PCLastGoodY >= 0)
		if (narrow)
			{
			y0 := PCLastGoodY - PCSearchTop - 70
			if (y0 < 0)
				y0 := 0
			y1 := PCLastGoodY - PCSearchTop + 70
			if (y1 > h)
				y1 := h
			}
		else
			{
			y0 := 0
			y1 := h
			}
		y := y0
		while (y < y1 and gRow < 0)
		{
		rowOff := y * w * 4
		lo := -1
		hi := -1
		runStart := -1
		runEnd := -1
		miss := 0
		x := 0
		while (x < w)
			{
			px := NumGet(pPCFullBits + 0, rowOff + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			if ((g > 80 and g > r + 22 and g > b + 22)
				or (Abs(b - tB) <= tol and Abs(g - tG) <= tol and Abs(r - tR) <= tol))
				{
				if (runStart < 0)
					runStart := x
				runEnd := x
				miss := 0
				}
			else if (runStart >= 0)
				{
				miss++
				if (miss > 1)
					{
					if (runEnd - runStart + 1 > hi - lo + 1)
						{
						lo := runStart
						hi := runEnd
						}
					runStart := -1
					miss := 0
					}
				}
			x += 2
			}
		if (runStart >= 0 and runEnd - runStart + 1 > hi - lo + 1)
			{
			lo := runStart
			hi := runEnd
			}
		if (lo >= 0 and (hi - lo + 1) >= 6 and (hi - lo + 1) < 60)
			{
			gRow := y
			gl := lo
			gr := hi
			}
		else if (lo >= 0)
			{
			skip := y
			while (skip < h)
				{
				rOff := skip * w * 4
				any := false
				x2 := 0
				while (x2 < w)
					{
					p2 := NumGet(pPCFullBits + 0, rOff + (x2*4), "UInt")
					b2 := p2 & 0xFF
					g2 := (p2 >> 8) & 0xFF
					r2 := (p2 >> 16) & 0xFF
					if ((g2 > 80 and g2 > r2 + 22 and g2 > b2 + 22)
						or (Abs(b2 - tB) <= tol and Abs(g2 - tG) <= tol and Abs(r2 - tR) <= tol))
						{
						any := true
						break
						}
					x2 += 2
					}
				if (!any)
					break
				skip++
				}
			y := skip
			continue
			}
		y++
		}
		if (gRow >= 0 or !narrow)
			break
		}
	if (gRow < 0)
		return false

	PCGreenY := PCSearchTop + gRow
	PCGreenL := gl
	PCGreenR := gr
	PCLastGoodY := PCGreenY
	return true
}


PerfectTrackFrameAhk() {
	global PCGreenY, PCGreenL, PCGreenR, PCWhiteTop, PCWhiteBottom, PCSearchBottom, PCCapT
	global PerfectGreenColor, PerfectWhiteColor, PerfectGreenTolerance, PerfectWhiteTolerance
	global WindowLeft, WindowTop, WindowWidth
	global hPCColDC, hPCColBM, pPCColBits, PCColW, PCColH, hPCColOld

	w := 160
	mid := Round((PCGreenL + PCGreenR) / 2)
	sx := mid - 80
	if (sx < 0)
		sx := 0
	if (sx + w > WindowWidth)
		sx := WindowWidth - w
	if (sx < 0)
		return 0

	sy := PCGreenY - 50
	if (sy < 0)
		sy := 0
	h := PCSearchBottom - sy
	if (h < 8)
		return 0

	if (PCColW != w or PCColH != h or !hPCColDC)
		{
		if (hPCColDC)
			{
			DllCall("SelectObject", "Ptr", hPCColDC, "Ptr", hPCColOld)
			DllCall("DeleteObject", "Ptr", hPCColBM)
			DllCall("DeleteDC", "Ptr", hPCColDC)
			}
		hSD := DllCall("GetDC", "Ptr", 0, "Ptr")
		hPCColDC := DllCall("CreateCompatibleDC", "Ptr", hSD, "Ptr")
		VarSetCapacity(bi, 40, 0)
		NumPut(40, bi, 0, "UInt")
		NumPut(w, bi, 4, "Int")
		NumPut(-h, bi, 8, "Int")
		NumPut(1, bi, 12, "UShort")
		NumPut(32, bi, 14, "UShort")
		NumPut(0, bi, 16, "UInt")
		hPCColBM := DllCall("CreateDIBSection", "Ptr", hPCColDC, "Ptr", &bi, "UInt", 0, "Ptr*", pPCColBits, "Ptr", 0, "UInt", 0, "Ptr")
		hPCColOld := DllCall("SelectObject", "Ptr", hPCColDC, "Ptr", hPCColBM, "Ptr")
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD)
		PCColW := w
		PCColH := h
		}

	hSD2 := DllCall("GetDC", "Ptr", 0, "Ptr")
	DllCall("QueryPerformanceCounter", "Int64*", PCCapT)
	DllCall("BitBlt", "Ptr", hPCColDC, "Int", 0, "Int", 0, "Int", w, "Int", h
		, "Ptr", hSD2, "Int", WindowLeft + sx, "Int", WindowTop + sy, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hSD2)

	gbgr := ToBGR(ColMain(PerfectGreenColor))
	gB := (gbgr >> 16) & 0xFF
	gG := (gbgr >> 8) & 0xFF
	gR := gbgr & 0xFF
	gtol := PerfectGreenTolerance

	gRow := -1
	gl := -1
	gr := -1
	scanTo := (h < 110) ? h : 110
	y := 0
	while (y < scanTo and gRow < 0)
		{
		p := pPCColBits + (y * w * 4)
		lo := -1
		hi := -1
		runStart := -1
		runEnd := -1
		miss := 0
		x := 0
		while (x < w)
			{
			px := NumGet(p + 0, 0, "UInt"), bb := px & 0xFF, gg := (px >> 8) & 0xFF, rr := (px >> 16) & 0xFF, p += 4
			if ((gg > 80 and gg > rr + 22 and gg > bb + 22) or (Abs(bb - gB) <= gtol and Abs(gg - gG) <= gtol and Abs(rr - gR) <= gtol))
				runStart := (runStart < 0) ? x : runStart, runEnd := x, miss := 0
			else if (runStart >= 0 and ++miss > 2)
				{
				if (runEnd - runStart + 1 > hi - lo + 1)
					lo := runStart, hi := runEnd
				runStart := -1, miss := 0
				}
			x++
			}
		if (runStart >= 0 and runEnd - runStart + 1 > hi - lo + 1)
			{
			lo := runStart
			hi := runEnd
			}
		if (lo >= 0)
			{
			gRow := y
			gl := lo
			gr := hi
			}
		y++
		}
	if (gRow < 0)
		return 0

	if ((gr - gl + 1) < 6 or (gr - gl + 1) >= 60)
		return 0

	PCGreenY := sy + gRow
	PCGreenL := sx + gl
	PCGreenR := sx + gr

	wbgr := ToBGR(ColMain(PerfectWhiteColor))
	wB := (wbgr >> 16) & 0xFF
	wG := (wbgr >> 8) & 0xFF
	wR := wbgr & 0xFF
	wtol := PerfectWhiteTolerance

	top := -1
	bot := -1
	y := gRow
	while (y < h and (top < 0 or y - bot <= 16))
		{
		p := pPCColBits + ((y * w + 74) * 4)
		pe := p + 48
		while (p < pe)
			{
			px := NumGet(p + 0, 0, "UInt"), bb := px & 0xFF, gg := (px >> 8) & 0xFF, rr := (px >> 16) & 0xFF, p += 4
			if ((rr > 200 and gg > 200 and bb > 200 and ((rr > gg) ? ((rr > bb) ? rr : bb) : ((gg > bb) ? gg : bb)) - ((rr < gg) ? ((rr < bb) ? rr : bb) : ((gg < bb) ? gg : bb)) < 32) or (Abs(bb - wB) <= wtol and Abs(gg - wG) <= wtol and Abs(rr - wR) <= wtol))
				{
				if (top < 0)
					top := y
				bot := y
				break
				}
			}
		y++
		}

	if (top < 0)
		return 1
	PCWhiteTop := sy + top
	PCWhiteBottom := sy + bot
	return 2
}

;====================================================================================================;


SetupCapture:

if (hCaptureMemDC)
	{
	DllCall("SelectObject", "Ptr", hCaptureMemDC, "Ptr", hCaptureOldBitmap)
	DllCall("DeleteObject", "Ptr", hCaptureBitmap)
	DllCall("DeleteDC", "Ptr", hCaptureMemDC)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hCaptureScreenDC)
	}

CaptureW := Round(FishBarRight - FishBarLeft)
if (CaptureW < 1)
	CaptureW := 1
CaptureH := Round(FishBarBottom - FishBarTop) + 1
CapExtra := (SpecialRod = "Pinions Aria") ? Round(WindowHeight * 0.035) : 0
PnProgRow := Round(WindowHeight * 0.9111) - Round(FishBarTop)
if (!CapExtra or PnProgRow < 4 or PnProgRow + 4 >= CaptureH + 20 + CapExtra)
	PnProgRow := -1
PcSetPrm(PnPrmW, "0xDEE4FA", 28, 2, 0)
PcSetPrm(PnPrmWI, "0xDEE4FA", 28, 2, 1)
PcSetPrm(PnPrmP, "0x998FE4", 30, 0, 0)
PcSetPrm(PnPrmPI, "0x998FE4", 30, 0, 1)
if (CaptureH < 1)
	CaptureH := 1

hCaptureScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
hCaptureMemDC := DllCall("CreateCompatibleDC", "Ptr", hCaptureScreenDC, "Ptr")

VarSetCapacity(CaptureBMI, 40, 0)
NumPut(40, CaptureBMI, 0, "UInt")
NumPut(CaptureW, CaptureBMI, 4, "Int")
NumPut(-(CaptureH + 38 + CapExtra), CaptureBMI, 8, "Int")
NumPut(1, CaptureBMI, 12, "UShort")
NumPut(32, CaptureBMI, 14, "UShort")
NumPut(0, CaptureBMI, 16, "UInt")

hCaptureBitmap := DllCall("CreateDIBSection", "Ptr", hCaptureScreenDC, "Ptr", &CaptureBMI, "UInt", 0, "Ptr*", pCaptureBits, "Ptr", 0, "UInt", 0, "Ptr")
hCaptureOldBitmap := DllCall("SelectObject", "Ptr", hCaptureMemDC, "Ptr", hCaptureBitmap, "Ptr")
pUiEdgeOwn := pCaptureBits
pCaptureOwn := pCaptureBits + (18 * CaptureW * 4)
pCaptureBits := pCaptureOwn

UiTopRows := 29
UiBotRows := 33
UiBotOff := CaptureH + 5
UiEdgeH := CaptureH + 38
UiEdgeOn := true
UiTopStart := 18 - Round(WindowHeight * 0.0095)
if (UiTopStart < 2)
	UiTopStart := 2
UiGateN := 0
UiLatchMs := (SpecialRod = "Pinions Aria" or SpecialRod = "Darkheart") ? 500 : 130
UiResumeF := (SpecialRod = "Pinions Aria" or SpecialRod = "Darkheart") ? 0 : 0.75
if (hUiGrnDC)
	{
	DllCall("SelectObject", "Ptr", hUiGrnDC, "Ptr", hUiGrnOld)
	DllCall("DeleteObject", "Ptr", hUiGrnBM)
	DllCall("DeleteDC", "Ptr", hUiGrnDC)
	}
UiGrnW := Round(WindowWidth * 0.045)
UiGrnH := Round(WindowHeight * 0.10)
if (UiGrnW < 8)
	UiGrnW := 8
if (UiGrnH < 8)
	UiGrnH := 8
hUiGrnDC := DllCall("CreateCompatibleDC", "Ptr", hCaptureScreenDC, "Ptr")
VarSetCapacity(UiGrnBMI, 40, 0)
NumPut(40, UiGrnBMI, 0, "UInt")
NumPut(UiGrnW, UiGrnBMI, 4, "Int")
NumPut(-UiGrnH, UiGrnBMI, 8, "Int")
NumPut(1, UiGrnBMI, 12, "UShort")
NumPut(32, UiGrnBMI, 14, "UShort")
hUiGrnBM := DllCall("CreateDIBSection", "Ptr", hCaptureScreenDC, "Ptr", &UiGrnBMI, "UInt", 0, "Ptr*", pUiGrnBits, "Ptr", 0, "UInt", 0, "Ptr")
hUiGrnOld := DllCall("SelectObject", "Ptr", hUiGrnDC, "Ptr", hUiGrnBM, "Ptr")
UiState := 0
UiEdgesKnownGood := false

if (hNoteMemDC)
	{
	DllCall("SelectObject", "Ptr", hNoteMemDC, "Ptr", hNoteOldBitmap)
	DllCall("DeleteObject", "Ptr", hNoteBitmap)
	DllCall("DeleteDC", "Ptr", hNoteMemDC)
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hNoteScreenDC)
	}

NoteW := CaptureW
NoteH := Round(NoteRegionHeight)
if (SpecialRod = "Tranquility" and NoteH < Round(WindowHeight * 0.55))
	NoteH := Round(WindowHeight * 0.55)
if (SpecialRod = "Noiseform" and NoteH < Round(WindowHeight * 0.50))
	NoteH := Round(WindowHeight * 0.50)
if (SpecialRod = "Halibut Harpoon")
	NoteH := Round(WindowHeight * 0.075)
if (SpecialRod = "Black Fairy")
	NoteH := Ceil(FishBarTop - FairyTopY()) + 4
if (SpecialRod = "Recordbreaker")
	NoteH := Ceil(FishBarTop - RbTopY()) + 4
if (SpecialRod = "Lullaby")
	NoteH := Ceil(FishBarTop - LullTopY()) + 4
if (NoteH < 20)
	NoteH := 20
if (NoteH > 1400)
	NoteH := 1400
NoteTop := Round(FishBarTop) - NoteH
if (NoteTop < 0)
	{
	NoteTop := 0
	NoteH := Round(FishBarTop)
	if (NoteH < 20)
		NoteH := 20
	}
if (SpecialRod = "Noiseform")
	{
	nfTop := Round(WindowHeight * 0.5194) - Round(WindowHeight * 0.135) - 2
	if (nfTop > NoteTop and nfTop < Round(FishBarTop) - 80)
		{
		NoteTop := nfTop
		NoteH := Round(FishBarTop) - NoteTop
		}
	}

NoteIndep := false
NoteNeeded := (SpecialRod = "Pinions Aria" or SpecialRod = "Noiseform"
	or SpecialRod = "Tranquility" or SpecialRod = "Lullaby" or SpecialRod = "Halibut Harpoon"
	or SpecialRod = "Stellarwave Melody" or SpecialRod = "Black Fairy" or SpecialRod = "Recordbreaker")
NoteOriginX := Round(FishBarLeft)
NoteOriginY := NoteTop
if (SpecialRod = "Pinions Aria")
	{
	nrx := Round(ClickShakeLeft)
	nrw := Round(ClickShakeRight - ClickShakeLeft)
	nry := Round(ClickShakeTop)
	nrh := Round(ClickShakeBottom - ClickShakeTop)
	if (nry + nrh > Round(FishBarTop))
		nrh := Round(FishBarTop) - nry
	if (nrw >= 20 and nrh >= 40)
		{
		NoteIndep := true
		NoteOriginX := nrx
		NoteOriginY := nry
		NoteW := nrw
		NoteH := nrh
		}
	}
if (SpecialRod = "Stellarwave Melody")
	{
	NoteIndep := true
	NoteOriginX := Round(WindowWidth * 0.20)
	NoteOriginY := Round(WindowHeight * 0.69)
	NoteW := Round(WindowWidth * 0.60)
	NoteH := Round(WindowHeight * 0.10)
	if (NoteH < 20)
		NoteH := 20
	}

hNoteScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
hNoteMemDC := DllCall("CreateCompatibleDC", "Ptr", hNoteScreenDC, "Ptr")

VarSetCapacity(NoteBMI, 40, 0)
NumPut(40, NoteBMI, 0, "UInt")
NoteFullH := NoteIndep ? NoteH : (NoteH + CaptureH + 20)
if (!NoteIndep)
	NoteFullH := NoteFullH + CapExtra
if (SpecialRod = "Lullaby")
	NoteFullH := Max(NoteFullH, Ceil(0.88251 * WindowHeight - 15.39 + 52 * WindowWidth / 2560.0) - NoteTop)
if (SpecialRod = "Stellarwave Melody" and NoteIndep and Round(FishBarTop) - 18 >= NoteOriginY and Round(FishBarLeft) >= NoteOriginX and Round(FishBarLeft) - NoteOriginX + CaptureW <= NoteW)
	NoteFullH := Max(NoteH, Round(FishBarTop) - 18 + CaptureH + 38 + CapExtra - NoteOriginY)
NumPut(NoteW, NoteBMI, 4, "Int")
NumPut(-NoteFullH, NoteBMI, 8, "Int")
NumPut(1, NoteBMI, 12, "UShort")
NumPut(32, NoteBMI, 14, "UShort")
NumPut(0, NoteBMI, 16, "UInt")

hNoteBitmap := DllCall("CreateDIBSection", "Ptr", hNoteScreenDC, "Ptr", &NoteBMI, "UInt", 0, "Ptr*", pNoteBits, "Ptr", 0, "UInt", 0, "Ptr")
hNoteOldBitmap := DllCall("SelectObject", "Ptr", hNoteMemDC, "Ptr", hNoteBitmap, "Ptr")

return

;====================================================================================================;

CaptureFishBar:
CaptureStrip()
CaptureEdgeStrips()
RbReelScanned := false
LineScanned := false
NoiseScanned := false
CastScanned := false
RemScanned := false
RemBarScanned := false
MiguScanned := false
MiguBarScanned := false
HaliBarScanned := false
TryScanned := false
SwScanned := false
return

;====================================================================================================;

BuildHud:
gosub, HudDestroySurface
if (HudBuilt)
	Gui, Hud:Destroy
HudW := Round(TrackRight - TrackLeft)
if (HudW < 40)
	HudW := 40
HudH := 34
Gui, Hud:New, +AlwaysOnTop -Caption +ToolWindow +E0x80020 +HwndhHudGui
Gui, Hud:Color, 010101
Gui, Hud:Margin, 0, 0
Gui, Hud:Show, NoActivate Hide, DeepFishHud
HudBuilt := true
HudGpOk := HudSurfaceMake(HudW, HudH)
HudFishTgt := -1
HudBarTgt := -1
HudFishCur := -1
HudBarCur := -1
HudNoteX := -1
HudNote2X := -1
HudFish2Tgt := -1
HudFish2Cur := -1
HudBar2Tgt := -1
HudBar2Cur := -1
HudBar2W := 0
HudZoneShown := false
BarWTrust := 0
HudWRing := []
HudWMed := 0
HudDirty := true
HudLastKey := ""
HudPrevT := 0
return

;====================================================================================================;
;====================================================================================================;

HudGdipStart() {
	global HudGdipToken
	if (HudGdipToken)
		return true
	if (!DllCall("GetModuleHandle", "Str", "gdiplus", "Ptr"))
		{
		if (!DllCall("LoadLibrary", "Str", "gdiplus", "Ptr"))
			return false
		}
	VarSetCapacity(gsi, A_PtrSize = 8 ? 24 : 16, 0)
	NumPut(1, gsi, 0, "UInt")
	if (DllCall("gdiplus\GdiplusStartup", "Ptr*", gtk, "Ptr", &gsi, "Ptr", 0, "UInt") != 0)
		return false
	HudGdipToken := gtk
	return true
}

HudSurfaceMake(w, h) {
	global hHudDC, hHudBM, hHudOldBM, pHudBits, pHudGfx, pHudBmp, HudSurfW, HudSurfH
	gosub, HudDestroySurface
	if (!HudGdipStart())
		return false
	hdcS := DllCall("GetDC", "Ptr", 0, "Ptr")
	hHudDC := DllCall("CreateCompatibleDC", "Ptr", hdcS, "Ptr")
	DllCall("ReleaseDC", "Ptr", 0, "Ptr", hdcS)
	if (!hHudDC)
		return false
	VarSetCapacity(hbi, 40, 0)
	NumPut(40, hbi, 0, "UInt")
	NumPut(w, hbi, 4, "Int")
	NumPut(-h, hbi, 8, "Int")
	NumPut(1, hbi, 12, "UShort")
	NumPut(32, hbi, 14, "UShort")
	NumPut(0, hbi, 16, "UInt")
	hHudBM := DllCall("CreateDIBSection", "Ptr", hHudDC, "Ptr", &hbi, "UInt", 0, "Ptr*", pHudBits, "Ptr", 0, "UInt", 0, "Ptr")
	if (!hHudBM)
		return false
	hHudOldBM := DllCall("SelectObject", "Ptr", hHudDC, "Ptr", hHudBM, "Ptr")

	if (DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", w*4
		, "Int", 0xE200B, "Ptr", pHudBits, "Ptr*", pbm) != 0)
		return false
	pHudBmp := pbm
	if (DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", pHudBmp, "Ptr*", pg) != 0)
		return false
	pHudGfx := pg
	DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", pHudGfx, "Int", 4)
	DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", pHudGfx, "Int", 2)
	HudSurfW := w
	HudSurfH := h
	return true
}

HudWPush(w) {
	global HudWRing, HudWMed
	if (w <= 0)
		return
	if (!IsObject(HudWRing))
		HudWRing := []
	HudWRing.Push(w)
	if (HudWRing.MaxIndex() > 5)
		HudWRing.RemoveAt(1)
	n := HudWRing.MaxIndex()
	srt := []
	Loop, %n%
		srt.Push(HudWRing[A_Index])
	i := 2
	while (i <= n)
		{
		v := srt[i]
		j := i - 1
		while (j >= 1 and srt[j] > v)
			{
			srt[j+1] := srt[j]
			j--
			}
		srt[j+1] := v
		i++
		}
	HudWMed := srt[(n // 2) + 1]
}

HudBarW() {
	global BarWTrust, WhiteBarSize, RunWidth, HudWMed, HudWRing
	if (HudWMed > 8 and IsObject(HudWRing) and HudWRing.MaxIndex() >= 3)
		return HudWMed
	if (WhiteBarSize > 8)
		return WhiteBarSize
	if (BarWTrust > 8)
		return BarWTrust
	return (RunWidth > 8) ? RunWidth : 8
}

HudRoundRect(x, y, w, h, r, argb) {
	global pHudGfx
	if (w <= 0 or h <= 0)
		return
	if (r*2 > h)
		r := h/2
	if (r*2 > w)
		r := w/2
	if (r < 0.5)
		r := 0.5
	d := r*2
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", pth)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y, "Float", d, "Float", d, "Float", 180, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y, "Float", d, "Float", d, "Float", 270, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y+h-d, "Float", d, "Float", d, "Float", 0, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y+h-d, "Float", d, "Float", d, "Float", 90, "Float", 90)
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", pth)
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
	DllCall("gdiplus\GdipFillPath", "Ptr", pHudGfx, "Ptr", br, "Ptr", pth)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
	DllCall("gdiplus\GdipDeletePath", "Ptr", pth)
}

HudRoundOutline(x, y, w, h, r, argb, thick) {
	global pHudGfx
	if (w <= 0 or h <= 0)
		return
	if (r*2 > h)
		r := h/2
	if (r*2 > w)
		r := w/2
	if (r < 0.5)
		r := 0.5
	d := r*2
	DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", pth)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y, "Float", d, "Float", d, "Float", 180, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y, "Float", d, "Float", d, "Float", 270, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x+w-d, "Float", y+h-d, "Float", d, "Float", d, "Float", 0, "Float", 90)
	DllCall("gdiplus\GdipAddPathArc", "Ptr", pth, "Float", x, "Float", y+h-d, "Float", d, "Float", d, "Float", 90, "Float", 90)
	DllCall("gdiplus\GdipClosePathFigure", "Ptr", pth)
	DllCall("gdiplus\GdipCreatePen1", "UInt", argb, "Float", thick, "Int", 2, "Ptr*", pen)
	DllCall("gdiplus\GdipDrawPath", "Ptr", pHudGfx, "Ptr", pen, "Ptr", pth)
	DllCall("gdiplus\GdipDeletePen", "Ptr", pen)
	DllCall("gdiplus\GdipDeletePath", "Ptr", pth)
}

HudEllipse(cx, cy, rx, ry, argb) {
	global pHudGfx
	DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", br)
	DllCall("gdiplus\GdipFillEllipse", "Ptr", pHudGfx, "Ptr", br, "Float", cx-rx, "Float", cy-ry, "Float", rx*2, "Float", ry*2)
	DllCall("gdiplus\GdipDeleteBrush", "Ptr", br)
}

HudRender() {
	global pHudGfx, pHudBmp, hHudDC, hHudGui, HudSurfW, HudSurfH, HudGpOk, HudBuilt
	global HudFishCur, HudBarCur, HudNoteX, HudNote2X, HudZoneShown, HudFish2Cur, HudBar2Cur, HudBar2W, TrackLeft, TrackRight
	global FishBarLeft, FishBarRight, MaxLeftBar, MaxRightBar, RunWidth, WhiteBarSize
	bx := -1
	bw := -1
	if (!HudBuilt or !HudGpOk or !pHudGfx)
		return
	W := HudSurfW
	H := HudSurfH

	DllCall("gdiplus\GdipSetCompositingMode", "Ptr", pHudGfx, "Int", 1)
	DllCall("gdiplus\GdipGraphicsClear", "Ptr", pHudGfx, "UInt", 0x00000000)
	DllCall("gdiplus\GdipSetCompositingMode", "Ptr", pHudGfx, "Int", 0)

	trY := 9
	trH := 16
	trR := trH / 2

	; --- track ---------------------------------------------------------------------------------
	HudRoundRect(0, trY, W, trH, trR, 0xDC0A0D13)
	HudRoundOutline(0.75, trY + 0.75, W - 1.5, trH - 1.5, trR, 0x8C3A465A, 1.5)

	; --- edge zones the macro will not chase into ----------------------------------------------
	if (HudZoneShown)
		{
		zl := Round(MaxLeftBar - TrackLeft)
		zr := Round(MaxRightBar - TrackLeft)
		if (zl > 2)
			{
			HudRoundRect(0, trY, zl, trH, trR, 0x4DF59E0B)
			HudRoundRect(zl - 1.25, trY - 2, 2.5, trH + 4, 1.25, 0xE6FBB63C)
			}
		if (zr < W - 2)
			{
			HudRoundRect(zr, trY, W - zr, trH, trR, 0x4DF59E0B)
			HudRoundRect(zr - 1.25, trY - 2, 2.5, trH + 4, 1.25, 0xE6FBB63C)
			}
		}

	; --- the reeling bar, at its true width -----------------------------------------------------
	if (HudBarCur >= 0)
		{
		bw := HudBarW()
		if (bw > W)
			bw := W
		bx := Round(HudBarCur - TrackLeft - (bw / 2))
		if (bx < 0)
			bx := 0
		if (bx + bw > W)
			bx := W - bw
		HudRoundRect(bx, trY - 3, bw, trH + 6, (trH + 6) / 2, 0x4C5EA6FF)
		HudRoundOutline(bx + 1, trY - 2, bw - 2, trH + 4, (trH + 4) / 2, 0xE64EA1F7, 1.6)
		HudRoundRect(bx + (bw / 2) - 0.5, trY + 1, 1, trH - 2, 0.5, 0x805EA6FF)
		}
	if (HudBar2Cur >= 0 and HudBar2W > 0)
		{
		bw2 := HudBar2W
		if (bw2 > W)
			bw2 := W
		bx2 := Round(HudBar2Cur - TrackLeft - (bw2 / 2))
		if (bx2 < 0)
			bx2 := 0
		if (bx2 + bw2 > W)
			bx2 := W - bw2
		HudRoundRect(bx2, trY - 3, bw2, trH + 6, (trH + 6) / 2, 0x4C5EA6FF)
		HudRoundOutline(bx2 + 1, trY - 2, bw2 - 2, trH + 4, (trH + 4) / 2, 0xE64EA1F7, 1.6)
		HudRoundRect(bx2 + (bw2 / 2) - 0.5, trY + 1, 1, trH - 2, 0.5, 0x805EA6FF)
		}

	; --- notes ----------------------------------------------------------------------------------
	if (HudNote2X >= 0)
		{
		nx := Min(Max(Round(HudNote2X - TrackLeft), 0), W)
		HudRoundRect(nx - 1.5, trY + 1, 3, trH - 2, 1.5, 0xCC8C1856)
		}
	if (HudNoteX >= 0)
		{
		nx := Min(Max(Round(HudNoteX - TrackLeft), 0), W)
		HudRoundRect(nx - 2, trY - 1, 4, trH + 2, 2, 0xF2FF2D9B)
		}

	; --- the fish --------------------------------------------------------------------------------
	if (HudFishCur >= 0)
		{
		fx := Min(Max(HudFishCur - TrackLeft, 0), W)
		cy := trY + (trH / 2)
		HudEllipse(fx, cy, 11, 11, 0x2622C55E)
		HudEllipse(fx, cy, 6.5, 6.5, 0x4D22C55E)
		HudRoundRect(fx - 1.5, trY - 5, 3, trH + 10, 1.5, 0xE622C55E)
		HudEllipse(fx, cy, 3.6, 3.6, 0xFF34D96F)
		HudEllipse(fx - 1, cy - 1.2, 1.2, 1.2, 0xB3FFFFFF)
		}
	if (HudFish2Cur >= 0)
		{
		fx := Min(Max(HudFish2Cur - TrackLeft, 0), W)
		cy := trY + (trH / 2)
		HudEllipse(fx, cy, 11, 11, 0x2622C55E)
		HudEllipse(fx, cy, 6.5, 6.5, 0x4D22C55E)
		HudRoundRect(fx - 1.5, trY - 5, 3, trH + 10, 1.5, 0xE622C55E)
		HudEllipse(fx, cy, 3.6, 3.6, 0xFF34D96F)
		HudEllipse(fx - 1, cy - 1.2, 1.2, 1.2, 0xB3FFFFFF)
		}

	; --- push to screen ---------------------------------------------------------------------------
	DllCall("gdiplus\GdipFlush", "Ptr", pHudGfx, "Int", 0)
	VarSetCapacity(hsz, 8, 0)
	NumPut(W, hsz, 0, "Int")
	NumPut(H, hsz, 4, "Int")
	VarSetCapacity(hpt, 8, 0)
	VarSetCapacity(hbf, 4, 0)
	NumPut(0, hbf, 0, "UChar")
	NumPut(0, hbf, 1, "UChar")
	NumPut(255, hbf, 2, "UChar")
	NumPut(1, hbf, 3, "UChar")
	DllCall("UpdateLayeredWindow", "Ptr", hHudGui, "Ptr", 0, "Ptr", 0, "Ptr", &hsz
		, "Ptr", hHudDC, "Ptr", &hpt, "UInt", 0, "Ptr", &hbf, "UInt", 2)
}

HudDestroySurface:
if (pHudGfx)
	{
	DllCall("gdiplus\GdipDeleteGraphics", "Ptr", pHudGfx)
	pHudGfx := 0
	}
if (pHudBmp)
	{
	DllCall("gdiplus\GdipDisposeImage", "Ptr", pHudBmp)
	pHudBmp := 0
	}
if (hHudDC)
	{
	if (hHudOldBM)
		DllCall("SelectObject", "Ptr", hHudDC, "Ptr", hHudOldBM)
	DllCall("DeleteDC", "Ptr", hHudDC)
	hHudDC := 0
	hHudOldBM := 0
	}
if (hHudBM)
	{
	DllCall("DeleteObject", "Ptr", hHudBM)
	hHudBM := 0
	}
pHudBits := 0
return

;====================================================================================================;

ShowHud:
if (!HudBuilt)
	gosub, BuildHud
HudNeedW := Round(TrackRight - TrackLeft)
if (HudNeedW < 40)
	HudNeedW := 40
if (HudNeedW != HudSurfW or !HudGpOk)
	{
	HudW := HudNeedW
	HudGpOk := HudSurfaceMake(HudW, HudH)
	}
RobloxClientRect(RobloxHwnd, HudRX, HudRY)
HudX := HudRX + Round(TrackLeft)
HudY := HudRY + Round(FishBarTooltipHeight) - 11
Gui, Hud:Show, x%HudX% y%HudY% w%HudW% h%HudH% NoActivate
HudDirty := true
HudLastKey := ""
HudPrevT := 0
HudRenderAvg := 0
HudTickMs := 16
HudTickN := 0
settimer, HudSmooth, 16
return


HideHud:
settimer, HudSmooth, off
if (HudBuilt)
	Gui, Hud:Cancel
return

;====================================================================================================;

HudSmooth:
if (!HudBuilt or !HudGpOk)
	return
DllCall("QueryPerformanceCounter", "Int64*", HudNowT)
HudDt := HudPrevT ? ((HudNowT - HudPrevT) / QpcFreq) : 0.008
HudPrevT := HudNowT
if (HudDt > 0.1)
	HudDt := 0.1
HudEase := 1 - Exp(-HudDt / 0.030)
if (HudFishTgt >= 0)
	{
	if (HudFishCur < 0)
		HudFishCur := HudFishTgt
	else
		HudFishCur := HudFishCur + ((HudFishTgt - HudFishCur) * HudEase)
	}
if (HudBarTgt >= 0)
	{
	if (HudBarCur < 0)
		HudBarCur := HudBarTgt
	else
		HudBarCur := HudBarCur + ((HudBarTgt - HudBarCur) * HudEase)
	}
if (HudFish2Tgt >= 0)
	{
	if (HudFish2Cur < 0)
		HudFish2Cur := HudFish2Tgt
	else
		HudFish2Cur := HudFish2Cur + ((HudFish2Tgt - HudFish2Cur) * HudEase)
	}
if (HudBar2Tgt >= 0)
	{
	if (HudBar2Cur < 0)
		HudBar2Cur := HudBar2Tgt
	else
		HudBar2Cur := HudBar2Cur + ((HudBar2Tgt - HudBar2Cur) * HudEase)
	}
HudKey := Round(HudFishCur) . "|" . Round(HudBarCur) . "|" . Round(HudNoteX) . "|" . Round(HudNote2X)
	. "|" . Round(RunWidth) . "|" . (HudZoneShown ? Round(MaxLeftBar) . "," . Round(MaxRightBar) : "-")
	. "|" . Round(HudFish2Cur) . "|" . Round(HudBar2Cur) . "|" . Round(HudBar2W)
if (!HudDirty and HudKey = HudLastKey)
	return
HudLastKey := HudKey
HudDirty := false
DllCall("QueryPerformanceCounter", "Int64*", HudR0)
HudRender()
DllCall("QueryPerformanceCounter", "Int64*", HudR1)
HudRenderMs := (HudR1 - HudR0) * 1000.0 / QpcFreq
HudRenderAvg := (HudRenderAvg > 0) ? ((HudRenderAvg * 0.9) + (HudRenderMs * 0.1)) : HudRenderMs
HudTickN := HudTickN + 1
if (Mod(HudTickN, 30) = 0)
	{
	HudWant := (HudRenderAvg > 4.0) ? 50 : ((HudRenderAvg > 2.0) ? 33 : 16)
	if (HudWant != HudTickMs)
		{
		HudTickMs := HudWant
		settimer, HudSmooth, %HudTickMs%
		}
	}
return

MoveHudFish(wx) {
	global HudBuilt, HudFishTgt, HudFishCur
	if (!HudBuilt or wx < 0)
		return
	HudFishTgt := wx
	if (HudFishCur < 0 or Abs(wx - HudFishCur) > 150)
		HudFishCur := wx
}

MoveHudFish2(wx) {
	global HudBuilt, HudFish2Tgt, HudFish2Cur
	if (!HudBuilt or wx < 0)
		return
	HudFish2Tgt := wx
	if (HudFish2Cur < 0 or Abs(wx - HudFish2Cur) > 150)
		HudFish2Cur := wx
}

MoveHudBar2Span(l, w) {
	global HudBuilt, HudBar2Tgt, HudBar2Cur, HudBar2W
	if (!HudBuilt or l < 0 or w <= 0)
		return
	HudBar2W := w
	HudBar2Tgt := l + (w / 2)
	if (HudBar2Cur < 0)
		HudBar2Cur := HudBar2Tgt
}

MoveHudNote(wx) {
	global HudBuilt, HudNoteX, HudDirty
	if (!HudBuilt)
		return
	nv := (wx < 0) ? -1 : wx
	if (nv >= 0 and HudNoteX >= 0 and Abs(nv - HudNoteX) < 2)
		return
	HudNoteX := nv
	HudDirty := true
}

MoveHudNote2(wx) {
	global HudBuilt, HudNote2X, HudDirty
	if (!HudBuilt)
		return
	nv := (wx < 0) ? -1 : wx
	if (nv >= 0 and HudNote2X >= 0 and Abs(nv - HudNote2X) < 2)
		return
	HudNote2X := nv
	HudDirty := true
}

MoveHudBarSpan(l, w) {
	global WhiteBarSize, FishX, HudWMed
	if (l < 0 or w <= 0)
		return
	HudWPush(w)
	if (HudWMed > 0 and Abs(w - HudWMed) > (HudWMed * 0.6))
		return
	MoveHudBarC(l + (w / 2))
}

MoveHudBarC(wx) {
	global HudBuilt, HudBarTgt, HudBarCur, FishBarLeft, FishBarRight, RunWidth, WhiteBarSize, TrackLeft, TrackRight
	if (!HudBuilt or wx < 0)
		return
	bw := HudBarW()
	lo := TrackLeft + (bw / 2)
	hi := TrackRight - (bw / 2)
	if (hi < lo)
		hi := lo
	if (wx < lo)
		wx := lo
	else if (wx > hi)
		wx := hi
	if (HudBarCur >= 0)
		{
		maxStep := (TrackRight - TrackLeft) * 0.15
		if (maxStep > 8)
			{
			if (wx > HudBarCur + maxStep)
				wx := HudBarCur + maxStep
			else if (wx < HudBarCur - maxStep)
				wx := HudBarCur - maxStep
			}
		}
	HudBarTgt := wx
	if (HudBarCur < 0)
		HudBarCur := wx
}

UpdateHud:
if (!HudBuilt)
	return
HudDirty := true
return

RobloxClientRect(hwnd, ByRef rcx, ByRef rcy, ByRef rcw := "", ByRef rch := "") {
	VarSetCapacity(rcr, 16, 0)
	VarSetCapacity(rcp, 8, 0)
	if (!hwnd or !DllCall("GetClientRect", "Ptr", hwnd, "Ptr", &rcr) or !DllCall("ClientToScreen", "Ptr", hwnd, "Ptr", &rcp))
		{
		WinGetPos, rcx, rcy, rcw, rch, ahk_id %hwnd%
		return false
		}
	rcx := NumGet(rcp, 0, "Int")
	rcy := NumGet(rcp, 4, "Int")
	rcw := NumGet(rcr, 8, "Int")
	rch := NumGet(rcr, 12, "Int")
	return true
}

CaptureNoteRegion() {
	global hNoteMemDC, hNoteScreenDC, NoteW, NoteFullH, NoteOriginX, NoteOriginY, RobloxHwnd
	if (!hNoteMemDC)
		return
	RobloxClientRect(RobloxHwnd, nwx, nwy)
	DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
		, "Ptr", hNoteScreenDC, "Int", nwx + NoteOriginX, "Int", nwy + NoteOriginY, "UInt", 0x00CC0020)
}

NoteParseColors() {
	global NoteColor, NoteColorCached, NoteColR, NoteColG, NoteColB, NoteColN
	if (NoteColor = NoteColorCached)
		return NoteColN
	NoteColorCached := NoteColor
	NoteColR := []
	NoteColG := []
	NoteColB := []
	NoteColN := 0
	Loop, Parse, NoteColor, `,; , %A_Space%%A_Tab%
		{
		s := A_LoopField
		if (s = "")
			continue
		if (SubStr(s, 1, 2) = "0x")
			s := SubStr(s, 3)
		if (!RegExMatch(s, "^[0-9a-fA-F]{6}$"))
			continue
		v := "0x" . s
		NoteColN := NoteColN + 1
		NoteColR.Push((v >> 16) & 0xFF)
		NoteColG.Push((v >> 8) & 0xFF)
		NoteColB.Push(v & 0xFF)
		}
	return NoteColN
}

NoteScanFind(lockX) {
	global pNoteBits, NoteW, NoteH, NoteColorTolerance
	global NoteColR, NoteColG, NoteColB, NoteColN
	global NoteDbgPx, NoteDbgRun, NoteDbgBest
	NoteDbgPx := 0
	NoteDbgRun := 0
	NoteDbgBest := "-"
	if (!pNoteBits)
		return -1
	if (NoteParseColors() < 1)
		return -1
	tol := NoteColorTolerance
	if (tol < 6)
		tol := 6
	if (tol > 25)
		tol := 25
	yStep := (lockX >= 0) ? 8 : 16
	xFrom := 0
	xTo := NoteW
	if (lockX >= 0)
		{
		xFrom := Round(lockX) - 80
		xTo := Round(lockX) + 80
		if (xFrom < 0)
			xFrom := 0
		if (xTo > NoteW)
			xTo := NoteW
		}
	y := NoteH - 13
	while (y >= 0)
		{
		off := y * NoteW * 4
		runs := []
		runStart := -1
		x := xFrom
		while (x < xTo)
			{
			v := NumGet(pNoteBits + 0, off + (x*4), "UInt")
			b := v & 0xFF
			g := (v >> 8) & 0xFF
			r := (v >> 16) & 0xFF
			ok := false
			ci := 1
			while (ci <= NoteColN)
				{
				if (Abs(r - NoteColR[ci]) <= tol and Abs(g - NoteColG[ci]) <= tol and Abs(b - NoteColB[ci]) <= tol)
					{
					ok := true
					break
					}
				ci++
				}
			if (ok)
				{
				NoteDbgPx := NoteDbgPx + 1
				if (runStart < 0)
					runStart := x
				}
			else if (runStart >= 0)
				{
				if (x - runStart > NoteDbgRun)
					{
					NoteDbgRun := x - runStart
					NoteDbgBest := "x" . runStart . "y" . y
					}
				if (x - runStart >= 8)
					runs.Push(runStart, x - 1)
				runStart := -1
				}
			x += 4
			}
		if (runStart >= 0 and xTo - runStart >= 8)
			runs.Push(runStart, xTo - 1)

		n := runs.Length() // 2
		if (n > 0)
			{
			gi := 1
			while (gi <= n)
				{
				gl := runs[(gi-1)*2 + 1]
				gr := runs[(gi-1)*2 + 2]
				gj := gi + 1
				while (gj <= n)
					{
					nl := runs[(gj-1)*2 + 1]
					if (nl - gr > 45)
						break
					gr := runs[(gj-1)*2 + 2]
					gj++
					}
				w := gr - gl + 1
				if (w >= 8 and w <= 120)
					{
					cx := gl + (w / 2)
					if (lockX < 0 or Abs(cx - lockX) <= 55)
						return cx
					}
				gi := gj
				}
			}
		y -= yStep
		}
	return -1
}

LullReset() {
	global LullTn, LullDk, LullV, LullLay, LullIv, LullHitT, LullSpd, LullSps, LullBT, LullBA, LullDir, LullAltT, LullAltA, LullMissN
	global LullSeenT, LullFirstT, LullGaps, LullPrevT, LullFrT, LullSig, LullClicks, LullStrict, LullClickAt, LullMoveT, LullPickT, LullAltLay, LullPicks, LullStrictT, LullShift, LullShF
	LullShF := LullShift
	LullStrictT := 0
	LullPicks := 0
	LullMoveT := 0
	LullPickT := 0
	LullAltLay := 0
	LullForget()
	LullV := []
	LullLay := 0
	LullIv := []
	LullHitT := []
	LullSpd := 0
	LullSps := []
	LullBT := []
	LullBA := []
	LullDir := 0
	LullAltT := 0
	LullAltA := -1
	LullMissN := 0
	LullSeenT := 0
	LullFirstT := 0
	LullGaps := []
	LullPrevT := 0
	LullFrT := []
	LullSig := -1
	LullClicks := 0
	LullStrict := false
	LullClickAt := 0
	LbReset()
}

LullPivotY() {
	global WindowWidth, WindowHeight
	return 0.88251 * WindowHeight - 15.39 - 29.4 * WindowWidth / 2560.0
}

LullTopY() {
	global WindowWidth
	return LullPivotY() - 240 * WindowWidth / 2560.0
}

LullSetup() {
	global LullKey, LullRingB, LullMoonB, LullShift, LullReady, WindowWidth, WindowHeight, FishBarLeft, NoteTop, NoteW, NoteFullH
	if LullShift is not number
		LullShift := 0
	lkNew := WindowWidth . "," . WindowHeight . "," . NoteTop . "," . NoteW . "," . NoteFullH . "," . LullShift
	if (LullKey = lkNew)
		return LullReady
	LullKey := lkNew
	LullReady := false
	sc := WindowWidth / 2560.0
	cx := WindowWidth / 2.0 - 0.5 - Round(FishBarLeft)
	cy := LullPivotY() - NoteTop + LullShift * sc
	VarSetCapacity(LullRingB, 83 * 3 * 4, 0)
	VarSetCapacity(LullMoonB, 11 * 3 * 4, 0)
	k := 0
	while (k < 83)
		{
		th := (8 + 2 * k) * 0.01745329252
		for j, rr in [190, 197, 204]
			{
			x := Round(cx + rr * sc * Cos(th))
			y := Round(cy - rr * sc * Sin(th))
			if (x < 0 or x >= NoteW or y < 0 or y >= NoteFullH)
				return false
			NumPut((y * NoteW + x) * 4, LullRingB, (k * 3 + j - 1) * 4, "UInt")
			}
		k++
		}
	k := 0
	while (k < 11)
		{
		th := (20 + 14 * k) * 0.01745329252
		for j, rr in [130, 168, 197]
			{
			x := Round(cx + rr * sc * Cos(th))
			y := Round(cy - rr * sc * Sin(th))
			if (x < 0 or x >= NoteW or y < 0 or y >= NoteFullH)
				return false
			NumPut((y * NoteW + x) * 4, LullMoonB, (k * 3 + j - 1) * 4, "UInt")
			}
		k++
		}
	LullReady := true
	return true
}

LullLum(off) {
	global pNoteBits
	px := NumGet(pNoteBits + off, 0, "UInt")
	return ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
}

LullLook(lkBeam) {
	global pNoteBits, LullRingB, LullMoonB, LullV, LullStrict, LullSigNow, LullDarkN
	LullStrict := false
	if (!pNoteBits or !LullSetup())
		return false
	lit := 0
	edge := 0
	k := 0
	while (k < 11)
		{
		a := LullLum(NumGet(LullMoonB, k * 12, "UInt"))
		b := LullLum(NumGet(LullMoonB, k * 12 + 4, "UInt"))
		if (a >= 100)
			lit++
		if (b >= 100)
			lit++
		if (lkBeam and b - LullLum(NumGet(LullMoonB, k * 12 + 8, "UInt")) >= 25)
			edge++
		k++
		}
	if (lit < 13)
		return false
	dark := 0
	black := 0
	sig := 0
	q := &LullRingB
	base := pNoteBits + 1
	k := 1
	while (k <= 83)
		{
		m := NumGet(base + NumGet(q + 0, 0, "UInt"), 0, "UChar")
		v := NumGet(base + NumGet(q + 4, 0, "UInt"), 0, "UChar")
		if (v > m)
			m := v
		v := NumGet(base + NumGet(q + 8, 0, "UInt"), 0, "UChar")
		if (v > m)
			m := v
		LullV[k] := m
		sig += m * k
		if (m <= 45)
			dark++
		if (m <= 16)
			black++
		q += 12
		k++
		}
	LullSigNow := sig
	LullDarkN := dark
	LullStrict := (dark >= 18 and black >= 5)
	return (LullStrict or (lkBeam and edge >= 2))
}

LullShown() {
	global LullShift, LullShiftN
	if LullShiftN is not number
		LullShiftN := 0
	if (LullLook(false))
		return true
	LullShiftN := Mod(LullShiftN + 1, 6)
	LullShift := (LullShiftN < 4) ? 0 : ((LullShiftN = 4) ? -14 : 14)
	return false
}

LullCentre() {
	global LullShift, LullShF, pNoteBits, WindowWidth, WindowHeight, FishBarLeft, NoteTop, NoteW, NoteFullH
	if (!pNoteBits)
		return false
	was := LullShift
	sc := WindowWidth / 2560.0
	cx := WindowWidth / 2.0 - 0.5 - Round(FishBarLeft)
	cy := LullPivotY() - NoteTop
	bestN := 0
	zeroN := 0
	shS := 0
	shN := 0
	for i, sh in [0, -7, 7, -14, 14, -21, 21]
		{
		n := 0
		a := 46
		while (a <= 134)
			{
			ca := Cos(a * 0.01745329252) * sc
			sa := Sin(a * 0.01745329252) * sc
			ok := 1
			for j, rr in [184, 210]
				{
				x := Round(cx + rr * ca)
				y := Round(cy + sh * sc - rr * sa)
				if (x < 0 or x >= NoteW or y < 0 or y >= NoteFullH)
					ok := 0
				else if (NumGet(pNoteBits + (y * NoteW + x) * 4 + 1, 0, "UChar") > 45)
					ok := 0
				}
			n += ok
			a += 4
			}
		if (!sh)
			zeroN := n
		if (n > bestN)
			bestN := n, shS := sh, shN := 1
		else if (n = bestN and n)
			shS += sh, shN += 1
		}
	if (bestN < 5)
		return false
	sh := (zeroN >= bestN - 1) ? 0 : shS / shN
	if (Abs(sh - LullShF) >= 6)
		{
		LullShF := sh
		LullShift := Round(sh)
		return LullShift != was
		}
	LullShF += 0.2 * (sh - LullShF)
	LullShift := Round(LullShF)
	return false
}

LullForget() {
	global LullTn, LullDk
	LullTn := 0
	LullDk := []
	Loop, 83
		LullDk[A_Index] := 0
}

LullLayouts() {
	static LayT := [[227, [[-1, 22], [80, 101], [158, 181]]], [426, [[87, 181]]], [216, [[77, 103]]], [431, [[-1, 93]]], [420, [[-1, 22], [158, 181]]]]
	return LayT
}

LullPickLay() {
	global LullTn, LullDk, LullLay, LullIv, LullHitT, LullSpd, LullSps, LullAltLay, LullPicks
	best := 0
	bestSc := 0
	curSc := 0
	for li, lay in LullLayouts()
		{
		n := 0
		ok := 0
		k := 1
		while (k <= 83)
			{
			d := 6 + 2 * k
			want := 0
			skip := false
			for pi, p in lay[2]
				{
				if (Abs(d - p[1]) < 3.5 or Abs(d - p[2]) < 3.5)
					skip := true
				if (d > p[1] and d < p[2])
					want := 1
				}
			if (!skip)
				{
				n++
				if ((LullDk[k] < LullTn * 0.5) = want)
					ok++
				}
			k++
			}
		s := ok / n
		if (li = LullLay)
			curSc := s
		if (s > bestSc)
			bestSc := s, best := li
		}
	if (LullLay)
		LullForget()
	if (bestSc < 0.93 or best = LullLay or (LullLay and curSc > bestSc - 0.05))
		{
		LullAltLay := 0
		return
		}
	if (LullLay and LullPicks > 2 and LullAltLay != best)
		{
		LullAltLay := best
		return
		}
	LullForget()
	LullAltLay := 0
	LullLay := best
	lay := LullLayouts()[best]
	LullSpd := lay[1]
	LullSps := []
	LullIv := []
	LullHitT := []
	for pi, p in lay[2]
		{
		if (p[1] <= 5.5)
			LullIv.Push([340 - (p[2] - 7), 2 * (p[2] - 7)])
		else if (p[2] >= 175.5)
			LullIv.Push([p[1] - 4, 2 * (174 - p[1])])
		else
			{
			LullIv.Push([p[1] - 4, p[2] - p[1] - 3])
			LullIv.Push([340 - (p[2] - 7), p[2] - p[1] - 3])
			}
		}
}

LullPhase(ts) {
	global LullBT, LullBA, LullDir, LullSpd
	n := LullBT.Length()
	if (!n or !LullDir)
		return -1
	s := []
	for i, v in LullBT
		{
		c := LullBA[i] - LullDir * LullSpd * (v - LullBT[n])
		j := s.Length()
		while (j >= 1 and s[j] > c)
			j--
		s.InsertAt(j + 1, c)
		}
	c := (s[(n + 1) // 2] + s[n // 2 + 1]) / 2 - 5.5
	u := (LullDir > 0) ? c : 340 - c
	u := Mod(u + LullSpd * (ts - LullBT[n]) + 680, 340)
	return u
}

LullNeedle() {
	global LullV, LullLay, LullPredA
	best := -1
	bestD := 999
	lay := LullLayouts()[LullLay]
	z0 := 6
	pn := lay[2].Length()
	pi := 1
	while (pi <= pn + 1)
		{
		z1 := (pi <= pn) ? lay[2][pi][1] : 174
		if (z1 > 174)
			z1 := 174
		k0 := Ceil((z0 + 3 - 6) / 2)
		k1 := Floor((z1 - 3 - 6) / 2)
		if (k0 < 1)
			k0 := 1
		if (k1 > 83)
			k1 := 83
		a := 0
		k := k0
		while (k <= k1 + 4)
			{
			on := (k <= k1 and LullV[k] >= 70)
			if (on)
				{
				if (!a)
					a := k, nOn := 0
				b := k
				nOn++
				}
			else if (a and k - b > 3)
				{
				w := 2 * (b - a)
				if (a > k0 and b < k1 and nOn >= 3 and w >= 6 and w <= 24)
					{
					c := 6 + a + b
					e := (LullPredA >= 0) ? Abs(c - LullPredA) : 0
					if (e < bestD)
						bestD := e, best := c
					else if (LullPredA < 0)
						best := -1
					}
				a := 0
				}
			k++
			}
		if (pi <= pn)
			z0 := lay[2][pi][2]
		pi++
		}
	return best
}

LullSweepEnd() {
	global LullBT, LullBA, LullSpd, LullSps, LullLay
	n := LullBT.Length()
	if (n < 4 or Abs(LullBA[n] - LullBA[1]) < 35)
		return
	st := 0, sa := 0, stt := 0, sta := 0
	for i, t in LullBT
		{
		x := t - LullBT[1]
		st += x, sa += LullBA[i], stt += x * x, sta += x * LullBA[i]
		}
	dn := n * stt - st * st
	if (dn <= 0)
		return
	v := Abs((n * sta - st * sa) / dn)
	base := LullLayouts()[LullLay][1]
	if (v < base * 0.8 or v > base * 1.2)
		return
	LullSps.Push(v)
	if (LullSps.Length() > 7)
		LullSps.RemoveAt(1)
	if (LullSps.Length() >= 2)
		LullSpd := RbMed(LullSps)
}

LullTrack(ts) {
	global LullBT, LullBA, LullDir, LullSpd, LullAltT, LullAltA, LullMissN, LullPredA
	n := LullBT.Length()
	if (n and ts - LullBT[n] > 408 / LullSpd)
		{
		LullBT := []
		LullBA := []
		LullDir := 0
		n := 0
		}
	u := LullPhase(ts)
	dirNow := (u < 0) ? 0 : ((u < 170) ? 1 : -1)
	LullPredA := (u < 0) ? -1 : 5.5 + ((u < 170) ? u : 340 - u)
	a := LullNeedle()
	if (a < 0)
		return
	if (dirNow and Abs(a - LullPredA) <= 12)
		{
		LullMissN := 0
		LullAltT := 0
		if (dirNow != LullDir)
			{
			LullSweepEnd()
			LullBT := []
			LullBA := []
			LullDir := dirNow
			}
		LullBT.Push(ts)
		LullBA.Push(a)
		if (LullBT.Length() > 24)
			{
			LullBT.RemoveAt(1)
			LullBA.RemoveAt(1)
			}
		return
		}
	if (LullAltT and ts > LullAltT and ts - LullAltT < 0.25)
		{
		v := (a - LullAltA) / (ts - LullAltT)
		if (Abs(Abs(v) - LullSpd) <= LullSpd * 0.25 + 2 / (ts - LullAltT))
			{
			LullBT := [LullAltT, ts]
			LullBA := [LullAltA, a]
			LullDir := (v > 0) ? 1 : -1
			LullAltT := 0
			LullMissN := 0
			return
			}
		}
	LullAltT := ts
	LullAltA := a
	if (dirNow)
		{
		LullMissN++
		if (LullMissN >= 3)
			{
			LullBT := []
			LullBA := []
			LullDir := 0
			LullMissN := 0
			}
		}
}

LullStep(ts, held := false) {
	global LullLead, LullLate, LullGapW
	global LullTn, LullDk, LullV, LullLay, LullIv, LullHitT, LullSpd, LullSeenT, LullFirstT, LullGaps, LullPrevT, LullFrT, LullSig, LullSigNow, LullStrict, LullClickAt, LullMoveT, LullPickT, LullPicks, LullStrictT
	gap := RodGapAdd(LullGaps, LullPrevT ? ts - LullPrevT : 0)
	LullPrevT := ts
	LullGapW := gap
	if (!LullLay and LullCentre())
		{
		LullForget()
		LullMoveT := ts
		}
	if (!LullLook(LullStrictT and ts - LullFirstT > 0.3 and ts - LullStrictT < 0.7))
		return false
	LullSeenT := ts
	if (LullStrict)
		LullStrictT := ts
	if (!LullFirstT)
		LullFirstT := ts
	if (LullSigNow != LullSig)
		{
		LullSig := LullSigNow
		LullFrT.Push(ts)
		if (LullFrT.Length() > 14)
			LullFrT.RemoveAt(1)
		if (LullStrict)
			{
			LullTn++
			k := 1
			while (k <= 83)
				{
				if (LullV[k] <= 45)
					LullDk[k] := LullDk[k] + 1
				k++
				}
			if (!LullLay)
				{
				if (LullTn >= 5 and ts - LullFirstT >= 0.35 and ts - LullMoveT >= 0.2)
					{
					LullPickLay()
					LullPickT := ts
					LullPicks := 0
					}
				}
			else if (LullTn >= 12 and ts - LullPickT >= (LullPicks < 3 ? 0.5 : 1.2))
				{
				LullPicks++
				LullPickLay()
				LullPickT := ts
				}
			}
		if (LullLay)
			LullTrack(ts)
		}
	if (!LullLay)
		return false
	u := LullPhase(ts)
	if (u < 0)
		return false
	fd := RodFrame(LullFrT, gap)
	lead := RodKeyLead(0, gap, fd)
	LullLead := lead
	LullLate := 0.06 + 0.5 * fd
	if (held)
		return false
	bestT := 0
	bestI := 0
	for i, iv in LullIv
		{
		ins := Mod(u - iv[1] + 680, 340)
		dur := iv[2] / LullSpd
		te := (ins < iv[2]) ? ts - ins / LullSpd : ts + (340 - ins) / LullSpd
		if (LullHitT[i] and LullHitT[i] > te - 0.06)
			continue
		late := 0.06 + 0.5 * fd
		aim := te + ((0.5 * dur < late) ? 0.5 * dur : late) - lead
		if (aim < ts)
			{
			if (te + dur - lead - 0.012 < ts)
				continue
			aim := ts
			}
		if (!bestI or aim < bestT)
			bestT := aim, bestI := i
		}
	if (!bestI or bestT - ts > gap + 0.004)
		return false
	PreciseSleep((bestT - ts) * 1000.0)
	LullHitT[bestI] := bestT + lead
	LullClickAt := bestT
	return true
}

LbReset() {
	global LbO, LbHeld, LbUpAt
	LbHeld := false
	LbUpAt := 0
	LbO := {state: "look", why: "", m: "", has: 0, lit: 0, broad: 0, raw: 0, rawA: 0, rawB: 0, barA: 0, barB: 0, sig: "", p: -1}
	LbO.pose := []
	LbO.lits := []
	LbO.gone := []
	LbO.out := []
	LbO.dark := []
	LbO.ws := []
	LbO.strays := []
	LbO.short := 0
	LbO.home := 0
	LbO.seenT := 0
	LbO.broadN := 0
	LbO.lookT := 0
	LbO.width := 0
	LbO.wrongs := 0
	LbO.moves := 0
	LbO.pathT := 0
	LbO.pathLo := 0
	LbO.pathHi := 0
	LbO.e := ""
	LbO.refT := 0
	LbO.refN := 0
	LbO.farT := 0
	LbO.fish := ""
	LbO.fishT := 0
	LbO.dn := 0
	LbO.un := 0
}

LbSetup() {
	global LbG, LbKey, LbReady, WindowWidth, WindowHeight, FishBarLeft, NoteTop, NoteW, NoteFullH
	lkNew := WindowWidth . "," . WindowHeight . "," . Round(FishBarLeft) . "," . NoteTop . "," . NoteW . "," . NoteFullH
	if (LbKey = lkNew)
		return LbReady
	LbKey := lkNew
	LbReady := false
	lo := 0.29904 * WindowWidth - 1.15 - Round(FishBarLeft)
	ln := 0.40204 * WindowWidth - 0.59
	hi := lo + ln
	bt := 0.88251 * WindowHeight - 15.39 - NoteTop
	th := 0.01548 * WindowWidth + 0.24
	x0 := Max(0, Ceil(lo))
	x1 := Min(NoteW - 1, Floor(hi))
	n := x1 - x0 + 1
	if (n < 80 or n < 0.9 * ln)
		return false
	s := ln / 1029.0
	g := {x0: x0, n: n, lo: lo, hi: hi, ln: ln, s: s}
	g.st := Max(1, Round(ln / 343.0))
	g.mask := Round(14 * s)
	g.gap := Max(2, Round(0.075 * ln))
	g.rim := Max(1, Round(4 * s))
	for i, q in [0.28, 0.43, 0.58, 0.73]
		{
		y := Round(bt - th + 1 + q * th)
		if (y < 0 or y >= NoteFullH)
			return false
		g["r" . i] := (y * NoteW + x0) * 4
		}
	for i, q in [0.25, 0.38, 0.5]
		{
		y := Round(bt + q * th)
		if (y < 0 or y >= NoteFullH)
			return false
		g["f" . i] := (y * NoteW + x0) * 4
		}
	y := Round(bt + 48.0 * WindowWidth / 2560.0)
	g.pr := (y >= 0 and y < NoteFullH) ? y * NoteW * 4 : -1
	g.p0 := Round(0.3910 * WindowWidth) - Round(FishBarLeft)
	g.p1 := Round(0.6095 * WindowWidth) - Round(FishBarLeft)
	if (g.p0 < 0 or g.p1 >= NoteW)
		g.pr := -1
	g.ps := Max(1, (g.p1 - g.p0) / 140.0)
	LbG := g
	LbReady := true
	return true
}

LbCol(k) {
	global LbO, LbG, pNoteBits
	p := pNoteBits + k * 4
	v1 := NumGet(p + LbG.r1, 0, "UInt")
	v2 := NumGet(p + LbG.r2, 0, "UInt")
	v3 := NumGet(p + LbG.r3, 0, "UInt")
	v4 := NumGet(p + LbG.r4, 0, "UInt")
	rb := (v1 & 0xFF00FF) + (v2 & 0xFF00FF) + (v3 & 0xFF00FF) + (v4 & 0xFF00FF)
	dB := (rb & 0xFFFF) / 4 - LbO.e[1]
	dG := ((v1 & 0xFF00) + (v2 & 0xFF00) + (v3 & 0xFF00) + (v4 & 0xFF00)) / 1024 - LbO.e[2]
	dR := (rb >> 16) / 4 - LbO.e[3]
	s := (dB + dG + dR) / 3
	if (s >= 90)
		return 1
	return (s <= 40 and s >= -40 and Abs(dB - dG) + Abs(dR - dG) >= 16) ? 2 : 0
}

LbMid(f0, f1) {
	global LbG, pNoteBits
	bb := []
	gg := []
	rr := []
	Loop, 17
		{
		p := pNoteBits + Floor(LbG.n * (f0 + (f1 - f0) * (A_Index - 1) / 16.0)) * 4
		v1 := NumGet(p + LbG.r1, 0, "UInt")
		v2 := NumGet(p + LbG.r2, 0, "UInt")
		v3 := NumGet(p + LbG.r3, 0, "UInt")
		v4 := NumGet(p + LbG.r4, 0, "UInt")
		rb := (v1 & 0xFF00FF) + (v2 & 0xFF00FF) + (v3 & 0xFF00FF) + (v4 & 0xFF00FF)
		bb.Push((rb & 0xFFFF) / 4)
		gg.Push(((v1 & 0xFF00) + (v2 & 0xFF00) + (v3 & 0xFF00) + (v4 & 0xFF00)) / 1024)
		rr.Push((rb >> 16) / 4)
		}
	return [RbMed(bb), RbMed(gg), RbMed(rr)]
}

LbFar(a, b) {
	return Max(Abs(a[1] - b[1]), Abs(a[2] - b[2]), Abs(a[3] - b[3]))
}

LbLearn(t) {
	global LbO
	o := LbO
	lf := LbMid(0.08, 0.38)
	rt := LbMid(0.62, 0.92)
	if (!IsObject(o.e))
		{
		o.e := rt
		return
		}
	near := (LbFar(rt, o.e) <= 12) ? rt : ((LbFar(lf, o.e) <= 12) ? lf : "")
	if (IsObject(near))
		{
		Loop, 3
			o.e[A_Index] += 0.1 * (near[A_Index] - o.e[A_Index])
		o.refT := 0
		o.farT := 0
		return
		}
	if (!o.farT)
		o.farT := t
	if (LbFar(lf, rt) <= 12)
		{
		if (!o.refT)
			{
			o.refT := t
			o.refN := 0
			}
		o.refN := o.refN + 1
		if (t - o.refT >= 0.25 and o.refN >= 3)
			{
			o.e := [(lf[1] + rt[1]) / 2, (lf[2] + rt[2]) / 2, (lf[3] + rt[3]) / 2]
			o.refT := 0
			o.farT := 0
			}
		return
		}
	o.refT := 0
	if (t - o.farT >= 1.0)
		{
		o.e := rt
		o.farT := 0
		}
}

LbLum(k) {
	global LbG, pNoteBits
	p := pNoteBits + k * 4
	v1 := NumGet(p + LbG.f1, 0, "UInt")
	v2 := NumGet(p + LbG.f2, 0, "UInt")
	v3 := NumGet(p + LbG.f3, 0, "UInt")
	rb := (v1 & 0xFF00FF) + (v2 & 0xFF00FF) + (v3 & 0xFF00FF)
	return ((rb & 0xFFFF) + (rb >> 16) + (((v1 & 0xFF00) + (v2 & 0xFF00) + (v3 & 0xFF00)) >> 8)) / 9
}

LbFind(t) {
	global LbO, LbG, pNoteBits
	g := LbG
	st := g.st
	n := g.n
	p1 := pNoteBits + g.f1
	p2 := pNoteBits + g.f2
	p3 := pNoteBits + g.f3
	q := []
	md := []
	k := 0
	i := 0
	while (k < n)
		{
		v1 := NumGet(p1 + k * 4, 0, "UInt")
		v2 := NumGet(p2 + k * 4, 0, "UInt")
		v3 := NumGet(p3 + k * 4, 0, "UInt")
		rb := (v1 & 0xFF00FF) + (v2 & 0xFF00FF) + (v3 & 0xFF00FF)
		i++
		q[i] := ((rb & 0xFFFF) + (rb >> 16) + (((v1 & 0xFF00) + (v2 & 0xFF00) + (v3 & 0xFF00)) >> 8)) / 9
		if (Mod(i, 11) = 5)
			md.Push(q[i])
		k += st
		}
	bg := RbMed(md)
	if (bg < 120)
		return ""
	cut := bg - 70
	runs := []
	best := 999
	a := 0
	k := 1
	while (k <= i + 1)
		{
		on := (k <= i and q[k] <= cut)
		if (on)
			{
			if (!a)
				a := k, lw := 999
			if (q[k] < lw)
				lw := q[k]
			}
		else if (a)
			{
			w := (k - a) * st
			if (w >= 2 * g.s and w <= 34 * g.s + st)
				{
				runs.Push([a, k - 1, lw])
				if (lw < best)
					best := lw
				}
			a := 0
			}
		k++
		}
	if (!runs.Length())
		return ""
	last := (LbO.fish != "" and t - LbO.fishT <= 1.0) ? LbO.fish - g.x0 : ""
	pick := ""
	far := 99999
	for j, r in runs
		{
		if (last != "" and r[3] <= best + 15)
			{
			d := Abs((r[1] + r[2] - 2) * 0.5 * st - last)
			if (d < far)
				far := d, pick := r
			}
		else if (last = "" and r[3] = best and !IsObject(pick))
			pick := r
		}
	if (!IsObject(pick) or (last != "" and far > 0.12 * g.ln + (t - LbO.fishT) * g.ln))
		return ""
	k0 := Max(0, (pick[1] - 2) * st + 1)
	k1 := Min(n - 1, pick[2] * st - 1)
	lw := 999
	v := []
	k := k0
	while (k <= k1)
		{
		x := LbLum(k)
		v.Push(x)
		if (x < lw)
			lw := x
		k++
		}
	top := lw + 0.35 * (bg - lw)
	c0 := -1
	for j, x in v
		{
		if (x <= top)
			{
			if (c0 < 0)
				c0 := j
			c1 := j
			}
		}
	return g.x0 + k0 - 1 + (c0 + c1) / 2.0
}

LbProg() {
	global LbG, pNoteBits
	if (LbG.pr < 0)
		return -1
	p := pNoteBits + LbG.pr
	n := 0
	miss := 0
	Loop, 141
		{
		v := NumGet(p + Round(LbG.p0 + (A_Index - 1) * LbG.ps) * 4, 0, "UInt")
		if ((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF) >= 405)
			{
			n := A_Index
			miss := 0
			}
		else
			{
			miss++
			if (miss >= 3)
				break
			}
		}
	return n / 141.0
}

LbRead(t) {
	global LbO, LbG, pNoteBits
	o := LbO
	g := LbG
	o.has := 0
	o.raw := 0
	o.broad := 0
	o.lit := 0
	f := LbFind(t)
	if (f != "")
		{
		o.fish := f
		o.fishT := t
		}
	else if (o.fish != "" and t - o.fishT > 1.0)
		o.fish := ""
	LbLearn(t)
	st := g.st
	n := g.n
	gap := g.gap
	eB := o.e[1]
	eG := o.e[2]
	eR := o.e[3]
	p1 := pNoteBits + g.r1
	p2 := pNoteBits + g.r2
	p3 := pNoteBits + g.r3
	p4 := pNoteBits + g.r4
	f0 := (o.fish = "") ? -9999 : Round(o.fish) - g.x0
	m0 := f0 - g.mask
	m1 := f0 + g.mask
	loN := 0.2 * g.ln
	hiN := 0.6 * g.ln
	bA := -1
	tA := -1
	size := 0
	k := 0
	while (k < n + gap + 2 * st)
		{
		c := 0
		if (k < n and (k < m0 or k > m1))
			{
			v1 := NumGet(p1 + k * 4, 0, "UInt")
			v2 := NumGet(p2 + k * 4, 0, "UInt")
			v3 := NumGet(p3 + k * 4, 0, "UInt")
			v4 := NumGet(p4 + k * 4, 0, "UInt")
			rb := (v1 & 0xFF00FF) + (v2 & 0xFF00FF) + (v3 & 0xFF00FF) + (v4 & 0xFF00FF)
			dB := (rb & 0xFFFF) / 4 - eB
			dG := ((v1 & 0xFF00) + (v2 & 0xFF00) + (v3 & 0xFF00) + (v4 & 0xFF00)) / 1024 - eG
			dR := (rb >> 16) / 4 - eR
			s := (dB + dG + dR) / 3
			if (s >= 90)
				c := 1
			else if (s <= 40 and s >= -40 and Abs(dB - dG) + Abs(dR - dG) >= 16)
				c := 2
			}
		if (bA >= 0 and k - bB - st > gap)
			{
			w := bB - bA + 1
			if (w > hiN and w <= 0.95 * g.ln)
				o.broad := 1
			if (w >= loN and w <= hiN and w > size)
				size := w, a := bA, b := bB, lit := 1
			bA := -1
			}
		if (tA >= 0 and (k - tB - st > gap or (tB < f0 and k > f0 and c = 2)))
			{
			w := tB - tA + 1
			if (w >= loN and w <= hiN and w > size)
				size := w, a := tA, b := tB, lit := 0
			tA := -1
			}
		if (c = 1)
			{
			if (bA < 0)
				bA := k
			bB := k
			}
		else if (c = 2)
			{
			if (tA < 0)
				tA := k
			tB := k
			}
		k += st
		}
	if (!size)
		return 0
	kd := lit ? 1 : 2
	j := 1
	while (j < st and a > 0 and (a - 1 < m0 or a - 1 > m1) and LbCol(a - 1) = kd)
		a--, j++
	j := 1
	while (j < st and b < n - 1 and (b + 1 < m0 or b + 1 > m1) and LbCol(b + 1) = kd)
		b++, j++
	if (!lit)
		{
		j := 0
		while (a > 0 and j < g.rim and (a - 1 < m0 or a - 1 > m1) and LbCol(a - 1) = 1)
			a--, j++
		j := 0
		while (b < n - 1 and j < g.rim and (b + 1 < m0 or b + 1 > m1) and LbCol(b + 1) = 1)
			b++, j++
		}
	o.raw := 1
	o.rawA := g.x0 + a
	o.rawB := g.x0 + b
	atA := (o.fish != "" and Abs(a - (m1 + 1)) <= 4 + st)
	atB := (o.fish != "" and Abs(b - (m0 - 1)) <= 4 + st)
	cutA := (g.x0 + a <= g.lo + 20 * g.s)
	cutB := (g.x0 + b >= g.hi - 20 * g.s)
	w := b - a + 1
	if (!atA and !atB and !cutA and !cutB)
		LbWidth(w, t)
	wd := (o.ws.Length() >= 3) ? RbMed(o.ws) : 0
	if (wd and (Abs(w - wd) > 0.02 * wd or (atA != atB and wd - w >= 2) or (cutA != cutB and wd - w >= 2)))
		{
		if (cutA != cutB)
			keepA := cutB
		else if (o.fish = "")
			keepA := (atB or !atA)
		else if (atA != atB)
			keepA := atB
		else
			keepA := (Abs(f0 - a) > Abs(b - f0))
		if (keepA)
			b := a + wd - 1
		else
			a := b - wd + 1
		}
	o.barA := Max(g.lo, g.x0 + a)
	o.barB := Min(g.hi, g.x0 + b)
	o.lit := lit
	o.has := 1
	return 1
}

LbWidth(w, t) {
	global LbO
	o := LbO
	wd := (o.ws.Length() >= 3) ? RbMed(o.ws) : 0
	if (!wd or Abs(w - wd) <= 0.06 * wd)
		{
		o.ws.Push(w)
		if (o.ws.Length() > 15)
			o.ws.RemoveAt(1)
		o.strays := []
		return
		}
	keep := []
	for i, q in o.strays
		{
		if (Abs(q[2] - w) <= 0.03 * w)
			keep.Push(q)
		}
	keep.Push([t, w])
	o.strays := keep
	if (keep.Length() >= 5 and t - keep[1][1] >= 0.3)
		{
		o.ws := []
		for i, q in keep
			{
			if (i > keep.Length() - 15)
				o.ws.Push(q[2])
			}
		o.strays := []
		}
}

LbModel(t) {
	global LbG
	g := LbG
	m := {lo: g.lo, hi: g.hi, ln: g.ln, s: g.s, up: 0.97 * g.ln, down: 1.26 * g.ln, lag: 0.09}
	m.t := 0
	m.c := ""
	m.v := 0.0
	m.w := 0
	m.f := ""
	m.fv := 0.0
	m.fT := 0
	m.fX := 0
	m.lit := 0
	m.mT := 0
	m.mC := 0
	m.rT := 0
	m.dt := 0.012
	m.dn := t
	m.un := t
	m.past := []
	m.n1 := 0
	m.n2 := 0
	return m
}

LbOn(m, x) {
	off := m.lag - 0.02
	if (x >= m.dn + m.lag and (m.un < m.dn or x < m.un + off))
		return 1
	for i, q in m.past
		{
		if (q[1] + m.lag <= x and x < q[2] + off)
			return 1
		}
	return 0
}

LbMove(m, ByRef c, ByRef v, t0, t1) {
	half := 0.5 * (m.w ? m.w : 0.4 * m.ln)
	lo := m.lo + half
	hi := m.hi - half
	t := t0
	while (t < t1 - 0.000000001)
		{
		d := Min(0.0125, t1 - t)
		if (LbOn(m, t))
			v += m.up * (v < 0 ? 1.3 : 1) * d
		else
			v -= m.down * d
		c += v * d
		if (c <= lo)
			{
			c := lo
			if (v < 0)
				v := -0.4 * v
			}
		else if (c >= hi)
			{
			c := hi
			if (v > 0)
				v := 0.0
			}
		t += d
		}
}

LbFeed(m, t, has, a, b, f, lit) {
	if (m.t and t <= m.t)
		return
	if (m.t)
		m.dt += 0.2 * (Min(0.25, Max(0.004, t - m.t)) - m.dt)
	if (f != "")
		{
		if (m.fT and t - m.fT >= 0.004 and t - m.fT <= 0.3)
			m.fv += 0.3 * ((f - m.fX) / (t - m.fT) - m.fv)
		else
			m.fv := 0.0
		m.fT := t
		m.fX := f
		m.f := (m.f = "") ? f : m.f + 0.5 * (f - m.f)
		}
	else if (m.f = "")
		m.f := (m.lo + m.hi) / 2
	if (has)
		{
		m.w := b - a + 1
		c := (a + b) / 2.0
		v := m.v
		if (m.c != "" and m.t)
			{
			cc := m.c
			LbMove(m, cc, v, m.t, t)
			}
		if (m.mT and t - m.mT >= 0.004 and t - m.mT <= 0.25 and Abs(c - m.mC) <= 60 * m.s + Abs(v) * (t - m.mT) * 2)
			v += 0.4 * ((c - m.mC) / (t - m.mT) - v)
		if (c >= m.hi - 0.5 * m.w - 4 * m.s and v > 0)
			v := 0.0
		m.c := c
		m.v := v
		m.mT := t
		m.mC := c
		m.lit := lit
		m.rT := t
		}
	else if (m.c != "" and m.t)
		{
		c := m.c
		v := m.v
		LbMove(m, c, v, m.t, t)
		m.c := c
		m.v := v
		}
	m.t := t
}

LbNow(m, now, ByRef c, ByRef v) {
	if (m.c = "" or !m.t)
		return false
	c := m.c
	v := m.v
	if (now > m.t)
		LbMove(m, c, v, m.t, now)
	return true
}

LbOff(m, c, v, on, span, after, goal) {
	half := 0.5 * (m.w ? m.w : 0.4 * m.ln)
	lo := m.lo + half
	hi := m.hi - half
	up := m.up
	down := m.down
	left := on
	if (v < 0 and left > 0)
		{
		k := Min(left, -v / (up * 1.3))
		c += v * k + 0.65 * up * k * k
		v += 1.3 * up * k
		left -= k
		if (c < lo)
			c := lo, v := 0.0
		}
	c += v * left + 0.5 * up * left * left
	v += up * left
	if (c > hi)
		c := hi, v := 0.0
	t := Max(0, span - on)
	if (v > 0 and c + v * v / (2 * down) > hi)
		{
		k := (v - Sqrt(Max(0, v * v - 2 * down * (hi - c)))) / down
		if (k < t)
			c := hi, v := 0.0, t := t - k
		}
	c += v * t - 0.5 * down * t * t
	v -= down * t
	rest := (c <= lo)
	if (rest)
		c := lo
	e := goal - c
	far := Max(0, Abs(e) - 0.075 * (m.w ? m.w : 0.4 * m.ln))
	slow := (e > 0) ? 0.6 * down : 0.3 * up
	want := Min(far / 0.4, Sqrt(2 * far * slow))
	if (e < 0)
		want := -want
	if (rest)
		return (want > 0) ? -want : 0
	return v + 0.5 * after * up * down / (up + down) - want
}

LbPlan(m, now, c, v) {
	first := Max(now, m.dn + m.lag)
	off := m.lag - 0.02
	if (first > now)
		LbMove(m, c, v, now, first)
	a := Max(now, m.dn + 0.02)
	b := m.dn + 1.2
	if (m.n1)
		b := Min(b, m.n1 - Min(0.2, Max(0.05, 1.25 * m.dt)))
	b := Max(a, b)
	after := (m.n1 and m.n2) ? m.n2 - m.n1 : 0.8
	span := Max(0, (m.n1 ? m.n1 : m.dn + 0.8) + m.lag - first)
	half := 0.5 * (m.w ? m.w : 0.4 * m.ln)
	goal := m.f
	if (Abs(m.fv) >= 30 * m.s)
		goal += m.fv * Min(span + 0.5 * after, 0.35)
	goal := Min(m.hi - half, Max(m.lo + half, goal))
	if (LbOff(m, c, v, Min(span, Max(0, a + off - first)), span, after, goal) >= 0)
		return a
	if (LbOff(m, c, v, Min(span, Max(0, b + off - first)), span, after, goal) <= 0)
		return b
	Loop, 12
		{
		x := (a + b) / 2
		if (LbOff(m, c, v, Min(span, Max(0, x + off - first)), span, after, goal) < 0)
			a := x
		else
			b := x
		}
	return b
}

LbDown(now) {
	global LbO, LbHeld, LbUpAt
	LbHeld := true
	LullAhead(now, n1, n2)
	m := LbO.m
	if (!IsObject(m))
		{
		LbO.dn := now
		LbUpAt := now + (n1 ? Max(0.02, Min(0.56 * (n1 - now), n1 - now - 0.05, 0.6)) : 0.02)
		return
		}
	m.past.Push([m.dn, (m.un >= m.dn) ? m.un : now])
	if (m.past.Length() > 3)
		m.past.RemoveAt(1)
	m.dn := now
	m.n1 := n1
	m.n2 := n2
	LbUpAt := LbNow(m, now, c, v) ? Max(now + 0.02, LbPlan(m, now, c, v)) : now + 0.02
}

LbSteer(now) {
	global LbO, LbUpAt
	m := LbO.m
	if (LbNow(m, now, c, v))
		LbUpAt := LbPlan(m, now, c, v)
	else
		LbUpAt := Min(LbUpAt, Max(now, m.n1 ? m.n1 - 0.05 : now))
}

LbUp(now) {
	global LbO, LbHeld
	LbHeld := false
	LbO.un := now
	if (IsObject(LbO.m))
		LbO.m.un := now
}

LbClose(state, why) {
	global LbO
	LbO.state := state
	LbO.m := ""
	LbO.why := why
}

LbStart(t, w, reads, why) {
	global LbO
	o := LbO
	o.state := "on"
	o.width := w
	m := LbModel(reads[1][1] - 1.0)
	if (o.dn)
		{
		m.dn := o.dn
		m.un := o.un
		}
	for i, q in reads
		{
		LbFeed(m, q[1], 1, q[2], q[3], q[4], q[5])
		if (i = 1 and o.home)
			{
			fell := o.home - (q[2] + q[3]) / 2
			if (fell > 0 and fell <= 0.12 * m.ln and !LbOn(m, q[1]))
				m.v := -Sqrt(2 * m.down * fell)
			}
		}
	LullAhead(t, n1, n2)
	m.n1 := n1
	m.n2 := n2
	o.m := m
	LbO.why := why
}

LbSee(t, clicks) {
	global LbO, LbG
	o := LbO
	if (o.state = "wide" or o.state = "off")
		return false
	if (o.state = "look" and clicks and o.lookT and t - o.lookT < 0.04)
		return false
	if (!LbSetup())
		return false
	LbRead(t)
	p := LbProg()
	sig := o.has . "," . o.lit . "," . o.barA . "," . o.barB . "," . o.fish . "," . p
	if (sig = o.sig and t - o.lookT < 0.05)
		return false
	o.sig := sig
	o.lookT := t
	o.broadN := o.broad ? o.broadN + 1 : 0
	if (o.broadN >= 5)
		{
		LbClose("wide", "the fish bar covers the fish by itself, only clicking the notes")
		return true
		}
	if (o.state = "on")
		LbWatch(t, p, clicks)
	else
		LbWait(t, p)
	return true
}

LbWait(t, p) {
	global LbO, LbG
	o := LbO
	g := LbG
	if (!o.has or o.fish = "")
		{
		o.pose := []
		o.out := []
		return
		}
	w := o.rawB - o.rawA + 1
	c := (o.rawA + o.rawB) / 2.0
	if (o.lit)
		{
		o.lits.Push(w)
		if (o.lits.Length() > 25)
			o.lits.RemoveAt(1)
		}
	if (o.state = "look")
		{
		if (LbPosed(t, w, c))
			return
		}
	else if (LbLeft(t, w, c))
		return
	wd := (o.lits.Length() >= 5) ? RbMed(o.lits) : g.ln
	ed := 0.008 * g.ln
	if (o.lit or wd >= 0.5 * g.ln or Abs(w - wd) > 0.1 * wd or (o.fish <= o.barB + ed and o.fish >= o.barA - ed))
		{
		o.out := []
		return
		}
	if (p >= 0)
		o.out.Push([t, p])
	n := o.out.Length()
	if (n >= 3 and t - o.out[1][1] >= 0.2 and o.out[1][2] - o.out[n][2] >= 0.02)
		LbStart(t, wd, [[t, o.barA, o.barB, o.fish, o.lit]], "the fish left the bar, moving the bar (" . Round(100 * wd / g.ln) . "% of the track)")
}

LbPosed(t, w, c) {
	global LbO, LbG
	o := LbO
	ln := LbG.ln
	mid := (LbG.lo + LbG.hi) / 2
	if (!o.lit or Abs(c - mid) > 0.015 * ln or Abs(o.fish - mid) > 0.03 * ln)
		{
		o.pose := []
		return false
		}
	keep := []
	for i, q in o.pose
		{
		if (Abs(q[2] - w) <= 0.03 * w)
			keep.Push(q)
		}
	keep.Push([t, w, c])
	o.pose := keep
	n := keep.Length()
	if (n < 5 or t - keep[1][1] < 0.08)
		return true
	ws := []
	cs := []
	for i, q in keep
		{
		ws.Push(q[2])
		cs.Push(q[3])
		}
	wd := RbMed(ws)
	if (wd < 0.49 * ln)
		{
		o.state := "ready"
		o.short := wd
		o.home := RbMed(cs)
		o.seenT := keep[1][1]
		LbO.why := "the fish bar is " . Round(100 * wd / ln) . "% of the track, moving it once the game lets go of it"
		}
	else if (wd >= 0.5 * ln and n >= 8)
		LbClose("wide", "the fish bar is " . Round(100 * wd / ln) . "% of the track and covers the fish by itself, only clicking the notes")
	else if (n > 40)
		keep.RemoveAt(1)
	return true
}

LbLeft(t, w, c) {
	global LbO, LbG
	o := LbO
	ln := LbG.ln
	d := c - o.home
	if (Abs(d) < 0.006 * ln or Abs(w - o.short) > 0.1 * o.short)
		{
		o.gone := []
		if (o.lit and Abs(w - o.short) <= 0.03 * o.short)
			{
			o.short += 0.2 * (w - o.short)
			if (o.short >= 0.5 * ln)
				{
				LbClose("wide", "the fish bar grew and covers the fish by itself, only clicking the notes")
				return true
				}
			}
		return false
		}
	if (o.gone.Length() and d * o.gone[1][6] < 0)
		o.gone := []
	o.gone.Push([t, c - (w - 1) / 2, c + (w - 1) / 2, o.fish, o.lit, d])
	if (o.gone.Length() > 8)
		o.gone.RemoveAt(1)
	d0 := Abs(o.gone[1][6])
	if ((d0 > 0.12 * ln and !o.lit) or Abs(d) - d0 < 0.004 * ln)
		return false
	o.moves := 1
	LbStart(t, w, o.gone, "the fish bar started moving after " . Round(t - o.seenT, 1) . " s, moving it from here")
	return true
}

LbWatch(t, p, clicks) {
	global LbO, LbG
	o := LbO
	m := o.m
	ln := LbG.ln
	if (o.has)
		o.width := o.barB - o.barA + 1
	else if (m.rT and t - m.rT > 0.6)
		m.c := ""
	LbFeed(m, t, o.has, o.barA, o.barB, o.fish, o.lit)
	if (!o.has or o.lit)
		o.dark := []
	else if (p >= 0)
		{
		o.dark.Push([t, p])
		n := o.dark.Length()
		if (t - o.dark[1][1] >= 0.5)
			{
			gain := o.dark[n][2] - o.dark[1][2]
			half := o.dark[n // 2 + 1][2] - o.dark[1][2]
			bad := (gain >= 0.03 and half >= 0.2 * gain and half <= 0.8 * gain)
			i := 2
			while (bad and i <= n)
				{
				if (o.dark[i][2] < o.dark[i - 1][2] - 0.01)
					bad := false
				i++
				}
			o.dark := []
			o.wrongs := bad ? o.wrongs + 1 : 0
			if (o.wrongs >= 2)
				{
				LbClose("off", "the progress rises while the bar reads as off the fish, only clicking the notes")
				return
				}
			}
		}
	if (o.moves or !clicks or !o.has)
		{
		o.pathT := 0
		return
		}
	c := (o.barA + o.barB) / 2
	if (!o.pathT)
		o.pathT := t, o.pathLo := c, o.pathHi := c
	o.pathLo := Min(o.pathLo, c)
	o.pathHi := Max(o.pathHi, c)
	if (o.pathHi - o.pathLo >= 0.03 * ln or o.barA <= LbG.lo + 0.02 * ln or o.barB >= LbG.hi - 0.02 * ln)
		o.moves := 1
	else if (t - o.pathT >= 3)
		LbClose("off", "the bar reading does not move with the clicks, only clicking the notes")
}

LullAhead(ts, ByRef n1, ByRef n2) {
	global LullIv, LullSpd, LullLead, LullLate
	n1 := 0
	n2 := 0
	u := LullPhase(ts)
	if (u < 0)
		return
	for i, iv in LullIv
		{
		dur := 0.5 * iv[2] / LullSpd
		x := ts + (340 - Mod(u - iv[1] + 680, 340)) / LullSpd + (dur < LullLate ? dur : LullLate) - LullLead
		Loop, 2
			{
			if (x > ts + 0.15)
				{
				if (!n1 or x < n1)
					n2 := n1, n1 := x
				else if (!n2 or x < n2)
					n2 := x
				}
			x += 340 / LullSpd
			}
		}
}

LullPlay(ts) {
	global LbO, LbHeld, LbUpAt, LullClicks, LullSeenT, LullGapW
	fresh := LbSee(ts, LullClicks)
	if (LbHeld)
		{
		if (ts - LullSeenT > 0.2)
			LbUpAt := ts
		else if (fresh and IsObject(LbO.m) and RodNow() - LbO.m.dn > 0.02)
			LbSteer(RodNow())
		}
	hit := LullStep(ts, LbHeld)
	if (hit)
		{
		send {lbutton down}
		if (IsObject(LbO.m) or LbO.state = "ready")
			LbDown(RodNow())
		else
			{
			sleep 20
			send {lbutton up}
			}
		}
	if (LbHeld and LbUpAt - RodNow() <= LullGapW + 0.004)
		{
		PreciseSleep((LbUpAt - RodNow()) * 1000.0)
		send {lbutton up}
		LbUp(RodNow())
		}
	return hit
}

NoteScanAll() {
	global pNoteBits, NoteW, NoteH, NoteColorTolerance
	global NoteColR, NoteColG, NoteColB, NoteColN
	global NoteAllX, NoteAllY, NoteAllN
	NoteAllX := []
	NoteAllY := []
	NoteAllN := 0
	sumX := []
	cntX := []
	if (!pNoteBits)
		return 0
	if (NoteParseColors() < 1)
		return 0
	tol := NoteColorTolerance
	if (tol < 6)
		tol := 6
	if (tol > 25)
		tol := 25
	c1r := NoteColR[1]
	c1g := NoteColG[1]
	c1b := NoteColB[1]
	r1lo := c1r - tol
	r1hi := c1r + tol
	g1lo := c1g - tol
	g1hi := c1g + tol
	b1lo := c1b - tol
	b1hi := c1b + tol
	multi := (NoteColN > 1)
	y := NoteH - 13
	while (y >= 0)
		{
		off := y * NoteW * 4
		runs := []
		runStart := -1
		x := 0
		while (x < NoteW)
			{
			v := NumGet(pNoteBits + 0, off + (x*4), "UInt")
			b := v & 0xFF
			ok := false
			if (b >= b1lo and b <= b1hi)
				{
				g := (v >> 8) & 0xFF
				if (g >= g1lo and g <= g1hi)
					{
					r := (v >> 16) & 0xFF
					ok := (r >= r1lo and r <= r1hi)
					}
				}
			if (!ok and multi)
				{
				g := (v >> 8) & 0xFF
				r := (v >> 16) & 0xFF
				ci := 2
				while (ci <= NoteColN)
					{
					if (Abs(r - NoteColR[ci]) <= tol and Abs(g - NoteColG[ci]) <= tol and Abs(b - NoteColB[ci]) <= tol)
						{
						ok := true
						break
						}
					ci++
					}
				}
			if (ok)
				{
				if (runStart < 0)
					runStart := x
				}
			else if (runStart >= 0)
				{
				if (x - runStart >= 8)
					runs.Push(runStart, x - 1)
				runStart := -1
				}
			x += 4
			}
		if (runStart >= 0 and NoteW - runStart >= 8)
			runs.Push(runStart, NoteW - 1)
		n := runs.Length() // 2
		if (n > 0)
			{
			gi := 1
			while (gi <= n)
				{
				gl := runs[(gi-1)*2 + 1]
				gr := runs[(gi-1)*2 + 2]
				gj := gi + 1
				while (gj <= n)
					{
					nl := runs[(gj-1)*2 + 1]
					if (nl - gr > 45)
						break
					gr := runs[(gj-1)*2 + 2]
					gj++
					}
				w := gr - gl + 1
				if (w >= 8 and w <= 120)
					{
					cx := gl + (w / 2)
					dup := false
					di := 1
					while (di <= NoteAllN)
						{
						if (Abs(cx - NoteAllX[di]) <= 55 and (NoteAllY[di] - y) <= 120)
							{
							sumX[di] := sumX[di] + cx
							cntX[di] := cntX[di] + 1
							NoteAllX[di] := sumX[di] / cntX[di]
							dup := true
							break
							}
						di++
						}
					if (!dup and NoteAllN < 2)
						{
						NoteAllN++
						NoteAllX[NoteAllN] := cx
						NoteAllY[NoteAllN] := y
						sumX[NoteAllN] := cx
						cntX[NoteAllN] := 1
						}
					}
				gi := gj
				}
			}
		if (NoteAllN >= 2)
			break
		y -= 16
		}
	return NoteAllN
}

NoteScan(refX) {
	global FishBarLeft, FishBarRight, NoteOriginX, NoteLockX, NoteLockN, LastNoteX, NoteDbgCalls, NoteMissN
	global NoteFresh, NoteIndep, NoteMissAt, QpcFreq
	global NoteAllX, NoteAllY, NoteAllN, NoteH, NoteHandoff
	global NoteNextX, NoteLockY, NoteNextY
	NoteDbgCalls := NoteDbgCalls + 1
	if (NoteIndep and !NoteFresh and NoteLockX >= 0)
		{
		LastNoteX := NoteLockX
		return NoteLockX
		}
	LastNoteX := -1
	NoteNextX := -1
	NoteNextY := -1
	if (NoteScanAll() < 1)
		{
		DllCall("QueryPerformanceCounter", "Int64*", NoteMissNow)
		if (!NoteMissAt)
			NoteMissAt := NoteMissNow
		if (NoteLockX >= 0 and ((NoteMissNow - NoteMissAt) * 1000.0 / QpcFreq) <= 260)
			{
			LastNoteX := NoteLockX
			return NoteLockX
			}
		NoteLockX := -1
		NoteLockN := 0
		NoteLockY := -1
		NoteMissAt := 0
		return -1
		}
	NoteMissAt := 0
	sel := 1
	matched := false
	if (NoteLockX >= 0)
		{
		i := 1
		while (i <= NoteAllN)
			{
			if (Abs((NoteOriginX + NoteAllX[i]) - NoteLockX) <= 55
				and (NoteLockY < 0 or NoteAllY[i] <= NoteLockY + 100))
				{
				sel := i
				matched := true
				break
				}
			i++
			}
		}
	hoff := NoteHandoff
	if (hoff < 0)
		hoff := 0
	if (hoff > 200)
		hoff := 200
	if (NoteAllN > sel and hoff > 0 and NoteAllY[sel] > (NoteH - 13 - hoff))
		{
		sel := sel + 1
		matched := false
		}
	newX := NoteOriginX + NoteAllX[sel]
	if (newX < FishBarLeft)
		newX := FishBarLeft
	if (newX > FishBarRight)
		newX := FishBarRight
	if (!matched)
		{
		NoteLockX := newX
		NoteLockN := 1
		}
	else
		{
		NoteLockN := NoteLockN + 1
		nAvg := (NoteLockN < 8) ? NoteLockN : 8
		NoteLockX := NoteLockX + ((newX - NoteLockX) / nAvg)
		}
	NoteLockY := NoteAllY[sel]
	LastNoteX := NoteLockX
	if (NoteAllN > sel)
		{
		NoteNextX := NoteOriginX + NoteAllX[sel + 1]
		if (NoteNextX < FishBarLeft)
			NoteNextX := FishBarLeft
		if (NoteNextX > FishBarRight)
			NoteNextX := FishBarRight
		NoteNextY := NoteAllY[sel + 1]
		}
	return NoteLockX
}

CaptureStrip() {
	global hCaptureMemDC, hCaptureScreenDC, CaptureW, CaptureH, FishBarLeft, FishBarTop, RobloxHwnd
	global hNoteMemDC, NoteW, NoteH, NoteFullH, NoteTop
	global pNoteBits, pCaptureBits, pCaptureOwn
	global NoteIndep, NoteOriginX, NoteOriginY, NoteNeeded
	global NoteFresh, NoteBlitAt, NoteRefreshMs, QpcFreq, NoteLockX, CapExtra, SpecialRod
	RobloxClientRect(RobloxHwnd, cwx, cwy)
	if (!NoteNeeded)
		{
		pCaptureBits := pCaptureOwn
		DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
			, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(FishBarTop) - 18, "UInt", 0x00CC0020)
		return
		}
	if (NoteIndep and hNoteMemDC)
		{
		DllCall("QueryPerformanceCounter", "Int64*", NoteNowT)
		if (SpecialRod = "Stellarwave Melody" and NoteFullH > NoteH)
			{
			NoteFresh := true
			NoteBlitAt := NoteNowT
			DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
				, "Ptr", hCaptureScreenDC, "Int", cwx + NoteOriginX, "Int", cwy + NoteOriginY, "UInt", 0x00CC0020)
			pCaptureBits := pCaptureOwn
			DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
				, "Ptr", hNoteMemDC, "Int", Round(FishBarLeft) - NoteOriginX, "Int", Round(FishBarTop) - 18 - NoteOriginY, "UInt", 0x00CC0020)
			return
			}
		NoteRefreshMs := (NoteLockX >= 0) ? 80 : 45
		NoteFresh := (!NoteBlitAt or ((NoteNowT - NoteBlitAt) * 1000.0 / QpcFreq) >= NoteRefreshMs)
		if (NoteFresh)
			{
			NoteBlitAt := NoteNowT
			DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
				, "Ptr", hCaptureScreenDC, "Int", cwx + NoteOriginX, "Int", cwy + NoteOriginY, "UInt", 0x00CC0020)
			}
		pCaptureBits := pCaptureOwn
		DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
			, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(FishBarTop) - 18, "UInt", 0x00CC0020)
		return
		}
	if (hNoteMemDC and NoteFullH > CaptureH)
		{
		DllCall("BitBlt", "Ptr", hNoteMemDC, "Int", 0, "Int", 0, "Int", NoteW, "Int", NoteFullH
			, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(NoteTop), "UInt", 0x00CC0020)
		if (NoteW = CaptureW and pNoteBits)
			pCaptureBits := pNoteBits + (NoteH * NoteW * 4)
		else
			{
			pCaptureBits := pCaptureOwn
			DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38
				, "Ptr", hNoteMemDC, "Int", 0, "Int", NoteH - 18, "UInt", 0x00CC0020)
			}
		return
		}
	pCaptureBits := pCaptureOwn
	DllCall("BitBlt", "Ptr", hCaptureMemDC, "Int", 0, "Int", 0, "Int", CaptureW, "Int", CaptureH + 38 + CapExtra
		, "Ptr", hCaptureScreenDC, "Int", cwx + Round(FishBarLeft), "Int", cwy + Round(FishBarTop) - 18, "UInt", 0x00CC0020)
}

CaptureEdgeStrips() {
	global UiEdgeOn, pCaptureBits, pUiEdgeBits, CaptureW
	if (!UiEdgeOn or !pCaptureBits)
		return
	pUiEdgeBits := pCaptureBits - (18 * CaptureW * 4)
}

UiEdgeFrac(r, step) {
	global pUiEdgeBits, CaptureW, UiEdgeH
	if (!pUiEdgeBits or r < 2 or r > UiEdgeH - 3 or CaptureW < 8)
		return 0
	oA := (r - 2) * CaptureW * 4
	oB := (r + 2) * CaptureW * 4
	n := 0
	hit := 0
	x := 0
	while (x < CaptureW)
		{
		pa := NumGet(pUiEdgeBits + 0, oA + (x * 4), "UInt")
		pb := NumGet(pUiEdgeBits + 0, oB + (x * 4), "UInt")
		la := ((pa & 0xFF) + ((pa >> 8) & 0xFF) + ((pa >> 16) & 0xFF)) // 3
		lb := ((pb & 0xFF) + ((pb >> 8) & 0xFF) + ((pb >> 16) & 0xFF)) // 3
		d := la - lb
		if (d < 0)
			d := 0 - d
		if (d >= 20)
			hit := hit + 1
		n := n + 1
		x := x + step
		}
	return n ? (hit / n) : 0
}

UiEdgeBandMax(r0, r1, rstep, cstep, ByRef bestR) {
	best := 0
	bestR := r0
	r := r0
	while (r <= r1)
		{
		f := UiEdgeFrac(r, cstep)
		if (f > best)
			{
			best := f
			bestR := r
			}
		r := r + rstep
		}
	return best
}

TrackEdgesVisible() {
	global UiTopRows, UiBotOff, UiEdgeH, UiGateN
	UiGateN := (UiGateN >= 0 and UiGateN < 3) ? UiGateN + 1 : 0
	tM := UiEdgeBandMax(2 + Mod(UiGateN, 2), UiTopRows - 3, 2, 8, rt)
	bM := UiEdgeBandMax(UiBotOff + 2 + (UiGateN // 2), UiEdgeH - 3, 2, 8, rb)
	return ((tM >= 0.5 and bM >= 0.35) or (bM >= 0.5 and tM >= 0.35))
}

UiStartGate() {
	global UiPhantomT, QpcFreq, UiEdgesKnownGood
	if (TrackEdgesVisible())
		{
		UiPhantomT := 0
		return true
		}
	DllCall("QueryPerformanceCounter", "Int64*", gnow)
	if (!UiPhantomT)
		{
		UiPhantomT := gnow
		return false
		}
	if (((gnow - UiPhantomT) / QpcFreq) >= (UiEdgesKnownGood ? 4.0 : 0.5))
		{
		UiPhantomT := 0
		UiEdgesKnownGood := false
		return true
		}
	return false
}

UiEdgeReset() {
	global UiState, UiPhantomT, UiGoneT, UiGreenT, UiCallN, UiLearnT, UiLearnN, UiAccT, UiAccB
	global UiEdgeTY, UiEdgeBY, UiPeakT, UiPeakB, UiThr, UiCntT, UiCntB, UiEdgeLatch, UiArmT, UiFightT0, UiLastGone
	UiState := 0
	UiArmT := 0
	UiFightT0 := 0
	UiLastGone := false
	UiPhantomT := 0
	UiGoneT := 0
	UiGreenT := 0
	UiCallN := 0
	UiLearnT := 0
	UiLearnN := 0
	UiAccT := {}
	UiAccB := {}
	UiCntT := {}
	UiCntB := {}
	UiEdgeLatch := false
	UiEdgeTY := -1
	UiEdgeBY := -1
	UiPeakT := 0
	UiPeakB := 0
	UiThr := 9
}

UiEdgeStart() {
	global UiState, UiLearnT, UiLearnN, UiAccT, UiAccB, UiGoneT, UiGreenT, UiEdgeOn, UiFightT0
	UiEdgeReset()
	if (!UiEdgeOn)
		{
		UiState := 3
		return
		}
	DllCall("QueryPerformanceCounter", "Int64*", UiLearnT)
	UiFightT0 := UiLearnT
	UiState := 1
}

UiEdgeTick() {
	global UiState, UiLearnT, UiLearnN, UiAccT, UiAccB, UiEdgeTY, UiEdgeBY, UiPeakT, UiPeakB, UiThr
	global UiGoneT, UiGreenT, UiCallN, UiTopRows, UiBotOff, UiEdgeH, QpcFreq, UiEdgesKnownGood
	global UiCntT, UiCntB, UiEdgeLatch, UiTopStart, UiLatchMs, UiFightT0, UiArmT, UiResumeF, UiLastGone
	global SpecialRod
	if (UiState = 0)
		return "off"
	DllCall("QueryPerformanceCounter", "Int64*", unow)
	UiCallN := UiCallN + 1
	if (UiState = 1)
		{
		if (Mod(UiCallN, 2) = 0)
			{
			UiLearnRot := Mod(UiLearnN, 3)
			r := ((UiTopStart >= 2) ? UiTopStart : 2) + UiLearnRot
			while (r <= UiTopRows - 3)
				{
				UiAccT[r] := (UiAccT.HasKey(r) ? UiAccT[r] : 0) + UiEdgeFrac(r, 8)
				UiCntT[r] := (UiCntT.HasKey(r) ? UiCntT[r] : 0) + 1
				r := r + 3
				}
			r := UiBotOff + 2 + UiLearnRot
			while (r <= UiEdgeH - 3)
				{
				UiAccB[r] := (UiAccB.HasKey(r) ? UiAccB[r] : 0) + UiEdgeFrac(r, 8)
				UiCntB[r] := (UiCntB.HasKey(r) ? UiCntB[r] : 0) + 1
				r := r + 3
				}
			UiLearnN := UiLearnN + 1
			}
		if (UiLearnN >= 9 and ((unow - UiLearnT) / QpcFreq) >= 0.5)
			{
			bT := -1
			bTv := -1
			for k, v in UiAccT
				{
				v := v / UiCntT[k]
				if (v > bTv)
					{
					bTv := v
					bT := k
					}
				}
			bB := -1
			bBv := -1
			for k, v in UiAccB
				{
				v := v / UiCntB[k]
				if (v > bBv)
					{
					bBv := v
					bB := k
					}
				}
			UiPeakT := (bT >= 0) ? bTv : 0
			UiPeakB := (bB >= 0) ? bBv : 0
			if (UiPeakT < 0.4 or UiPeakB < 0.4)
				{
				if (((unow - UiFightT0) / QpcFreq) < 3.0)
					{
					UiEdgeRelearn(unow)
					return "learning"
					}
				UiState := 3
				return "present"
				}
			UiEdgeBandMax(bT - 1, bT + 1, 1, 2, rt)
			UiEdgeBandMax(bB - 1, bB + 1, 1, 2, rb)
			UiEdgeTY := rt
			UiEdgeBY := rb
			UiThr := 0.5 * (UiPeakT + UiPeakB)
			UiState := 2
			UiArmT := unow
			UiEdgesKnownGood := true
			}
		return "learning"
		}
	if (UiState = 2 and Mod(UiCallN, 2) = 0)
		{
		sT := UiEdgeFrac(UiEdgeTY, 3)
		sB := UiEdgeFrac(UiEdgeBY, 3)
		uiRb := (SpecialRod = "Recordbreaker" and RbReelScan())
		if (uiRb or sT >= 0.5 * UiPeakT or (sT >= 0.25 * UiPeakT and sB >= 0.5 * UiPeakB))
			{
			UiLastGone := false
			if (uiRb)
				UiEdgeLatch := false, UiGoneT := 0
			if (!UiEdgeLatch and (!UiGoneT or (sT >= UiResumeF * UiPeakT and sB >= UiResumeF * UiPeakB) or ((unow - UiGoneT) * 1000.0 / QpcFreq) >= 500))
				{
				UiGoneT := 0
				UiGreenT := 0
				}
			}
		else
			{
			UiLastGone := true
			if (!UiGoneT)
				UiGoneT := unow
			else if (((unow - UiGoneT) * 1000.0 / QpcFreq) >= UiLatchMs)
				UiEdgeLatch := true
			if (!UiEdgeLatch and ((unow - UiArmT) / QpcFreq) < 1.5 and (UiEdgeBandMax(UiTopStart, UiTopRows - 3, 1, 8, UiRelearnRow) >= 0.5 * UiPeakT or UiEdgeBandMax(UiBotOff + 2, UiEdgeH - 3, 1, 8, UiRelearnRow) >= 0.5 * UiPeakB))
				{
				UiEdgeRelearn(unow)
				return "learning"
				}
			}
		}
	if ((UiState = 3 and Mod(UiCallN, 10) = 0) or (UiState = 2 and UiGoneT and Mod(UiCallN, 3) = 0))
		{
		if (GreenCornerPresent())
			{
			if (!UiGreenT)
				UiGreenT := unow
			}
		else
			UiGreenT := 0
		}
	goneMs := UiGoneT ? ((unow - UiGoneT) * 1000.0 / QpcFreq) : 0
	greenMs := UiGreenT ? ((unow - UiGreenT) * 1000.0 / QpcFreq) : 0
	if (UiState = 2 and goneMs >= 500 and (UiEdgeLatch or UiLastGone))
		return "gone"
	if (UiState = 2 and goneMs >= 200 and greenMs >= 200)
		return "gone"
	if (UiState = 3 and greenMs >= 800)
		return "gone"
	return "present"
}

UiHandsOff(uhTick) {
	global UiGoneT, UiState, SpecialRod, PrecisionDown, PrecisionUpAt, MaxLeftToggle, MaxRightToggle, BelDown, UiCallN, DarkFlashing
	if (SpecialRod = "Tranquility" or SpecialRod = "Lullaby" or SpecialRod = "Stellarwave Melody")
		return false
	if (uhTick and UiState = 2)
		{
		if (Mod(UiCallN, 2) = 0)
			UiCallN := UiCallN + 1
		UiEdgeTick()
		}
	if (!UiGoneT)
		return false
	if (SpecialRod = "Darkheart" and (DarkFlashing or FrameIsDark()))
		return false
	MaxLeftToggle := false
	MaxRightToggle := false
	if (PrecisionDown or GetKeyState("LButton"))
		{
		send {lbutton up}
		PrecisionDown := false
		DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
		}
	if (SpecialRod = "Bellona's Waraxe" and (BelDown[1] or BelDown[2] or GetKeyState("RButton")))
		BellonaRelease()
	return true
}

UiEdgeRelearn(ut) {
	global UiState, UiLearnT, UiLearnN, UiAccT, UiAccB, UiCntT, UiCntB, UiGoneT, UiGreenT, UiCallN, UiLastGone
	UiState := 1
	UiLastGone := false
	UiLearnT := ut
	UiLearnN := 0
	UiAccT := {}
	UiAccB := {}
	UiCntT := {}
	UiCntB := {}
	UiGoneT := 0
	UiGreenT := 0
	UiCallN := 1
}

GreenCornerPresent() {
	global hUiGrnDC, pUiGrnBits, hCaptureScreenDC, UiGrnW, UiGrnH, RobloxHwnd
	if (!hUiGrnDC or !pUiGrnBits)
		return false
	RobloxClientRect(RobloxHwnd, cwx, cwy, cww, cwh)
	DllCall("BitBlt", "Ptr", hUiGrnDC, "Int", 0, "Int", 0, "Int", UiGrnW, "Int", UiGrnH
		, "Ptr", hCaptureScreenDC, "Int", cwx, "Int", cwy + Round(cwh * 0.90), "UInt", 0x00CC0020)
	cnt := 0
	y := 0
	while (y < UiGrnH)
		{
		off := y * UiGrnW * 4
		x := 0
		while (x < UiGrnW)
			{
			px := NumGet(pUiGrnBits + 0, off + (x * 4), "UInt")
			if (((px >> 8) & 0xFF) >= 240)
				{
				pr := (px >> 16) & 0xFF
				pb := px & 0xFF
				if (pr >= 140 and pr <= 170 and pb >= 140 and pb <= 170)
					{
					cnt := cnt + 1
					if (cnt >= 3)
						return true
					}
				}
			x := x + 3
			}
		y := y + 3
		}
	return false
}

ClampPct(v, lo, hi) {
	if (v = "" or v < lo)
		return lo
	if (v > hi)
		return hi
	return v
}

PreciseSleep(ms) {
	global QpcFreq
	if (ms <= 0)
		return
	DllCall("QueryPerformanceCounter", "Int64*", tNow)
	tEnd := tNow + Round(ms * QpcFreq / 1000)
	Loop
		{
		DllCall("QueryPerformanceCounter", "Int64*", tNow)
		if (tNow >= tEnd)
			return
		Sleep, -1
		}
}

SleepTrack(ms, dir := "", useArrow := false) {
	global MacroRunning, FishX, FishBarTooltipHeight, QpcFreq, RunLeft, RunWidth, HeldFraction
	HeldFraction := 1.0
	if (ms <= 15)
		{
		Sleep, % (ms < 0 ? 0 : ms)
		return
		}

	DllCall("QueryPerformanceCounter", "Int64*", tStart)
	Loop
		{
		if (!MacroRunning)
			return
		DllCall("QueryPerformanceCounter", "Int64*", tNow)
		elapsed := (tNow - tStart) * 1000.0 / QpcFreq
		remain := ms - elapsed
		if (remain <= 0)
			return
		if (remain <= 20)
			{

			Sleep, % Round(remain)
			return
			}
		CaptureStrip()
		if (UiHandsOff(true))
			return
		nx := GetFishPos()
		if (nx >= 0)
			{
			FishX := nx
			MoveHudFish(nx)
			}

		if (dir != "")
			{
			if (useArrow)
				bx := FindArrowX()
			else
				bx := (BarPresent() and RunWidth > 0) ? RunLeft + (RunWidth/2) : -1
			if (bx >= 0)
				{
				if (useArrow)
					MoveHudBarC(bx)
				else
					MoveHudBarSpan(RunLeft, RunWidth)
				if ((dir == "Left" and bx <= FishX) or (dir == "Right" and bx >= FishX))
					{
					HeldFraction := elapsed/ms
					return
					}
				}
			}
		}
}

;====================================================================================================;

ScanRowBar(y, minRun) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, RunLeft, RunWidth
	if (y < 0 or y >= CaptureH)
		return false
	rowOffset := y * CaptureW * 4
	minL := 255
	maxL := 0
	Loop, % CaptureW
		{
		px := NumGet(pCaptureBits + 0, rowOffset + ((A_Index-1)*4), "UInt")
		lum := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		if (lum < minL)
			minL := lum
		if (lum > maxL)
			maxL := lum
		}
	if (maxL - minL < 40)
		return false
	thr := minL + (maxL - minL) * 0.55

	maxGap := Round(CaptureW * 0.06)
	if (maxGap < 6)
		maxGap := 6
	bestStart := -1
	bestLen := 0
	spanStart := -1
	spanEnd := -1
	gap := 0
	Loop, % CaptureW
		{
		x := A_Index - 1
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		lum := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		if (lum > thr)
			{
			if (spanStart < 0)
				spanStart := x
			spanEnd := x
			gap := 0
			}
		else if (spanStart >= 0)
			{
			gap++
			if (gap > maxGap)
				{
				spanLen := spanEnd - spanStart + 1
				if (spanLen > bestLen)
					{
					bestLen := spanLen
					bestStart := spanStart
					}
				spanStart := -1
				spanEnd := -1
				gap := 0
				}
			}
		}
	if (spanStart >= 0)
		{
		spanLen := spanEnd - spanStart + 1
		if (spanLen > bestLen)
			{
			bestLen := spanLen
			bestStart := spanStart
			}
		}
	if (bestLen < minRun)
		return false
	RunLeft := FishBarLeft + bestStart
	RunWidth := bestLen
	return true
}

CalibrateBarRow(minRun) {
	global CaptureH, CaptureW, BarScanRow, RunLeft, RunWidth, BarRowAgreement
	bestLen := 0
	bestRow := -1
	bestLeft := 0
	rowRuns := {}
	Loop, % CaptureH
		{
		y := A_Index - 1
		if (ScanRowBar(y, minRun))
			{
			rowRuns[y] := {l: RunLeft, w: RunWidth}
			if (RunWidth > bestLen)
				{
				bestLen := RunWidth
				bestRow := y
				bestLeft := RunLeft
				}
			}
		}
	if (bestRow < 0)
		{
		BarRowAgreement := 0
		return false
		}

	bestCentre := bestLeft + bestLen/2
	agree := 0
	for y, r in rowRuns
		{
		c := r.l + r.w/2
		if (Abs(c - bestCentre) <= CaptureW*0.15 and r.w >= bestLen*0.5 and r.w <= bestLen*1.5)
			agree++
		}
	BarRowAgreement := agree
	BarScanRow := bestRow
	RunLeft := bestLeft
	RunWidth := bestLen
	return true
}

ToBGR(rgbHex) {
	v := rgbHex + 0
	return ((v & 0xFF) << 16) | (v & 0xFF00) | ((v >> 16) & 0xFF)
}

ColSpread(x0, x1, fishX) {
	global pCaptureBits, CaptureW, CaptureH
	if (x0 < 0)
		x0 := 0
	if (x1 > CaptureW)
		x1 := CaptureW
	loR := 999999, hiR := -1, loG := 999999, hiG := -1, loB := 999999, hiB := -1
	n := 0
	x := x0
	while (x < x1)
		{
		if (Abs(x - fishX) > 14)
			{
			sR := 0, sG := 0, sB := 0
			y := (CaptureH < 22) ? (CaptureH // 3) : 8
			while (y < ((CaptureH < 22) ? CaptureH : 22))
				{
				px := NumGet(pCaptureBits + 0, (y*CaptureW + x)*4, "UInt")
				sB += px & 0xFF
				sG += (px >> 8) & 0xFF
				sR += (px >> 16) & 0xFF
				y += 2
				}
			if (sR < loR)
				loR := sR
			if (sR > hiR)
				hiR := sR
			if (sG < loG)
				loG := sG
			if (sG > hiG)
				hiG := sG
			if (sB < loB)
				loB := sB
			if (sB > hiB)
				hiB := sB
			n++
			}
		x += 2
		}
	if (n < 10)
		return -1
	return ((hiR - loR) + (hiG - loG) + (hiB - loB)) / 7
}

FrameIsDark() {
	global pCaptureBits, CaptureW, CaptureH
	dark := 0
	n := 0
	y := 0
	while (y < CaptureH)
		{
		off := y * CaptureW * 4
		x := 0
		while (x < CaptureW)
			{
			v := NumGet(pCaptureBits + 0, off + (x*4), "UInt")
			if ((((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF)) // 3) < 40)
				dark++
			n++
			x += 4
			}
		y += 2
		}
	if (n < 1)
		return false
	return ((dark * 100 // n) >= 85)
}

TqResetAll() {
	global TqHitY, TqRingTop, TqRef
	TqHitY := -1
	TqRingTop := -1
	TqRef := [[89.0, 217.0, 221.0], [119.0, 92.0, 221.0], [227.0, 222.0, 153.0], [211.0, 105.0, 169.0]]
	TqResetFight(0)
}

TqResetFight(t0) {
	global TqV, TqVs, TqNoteD, TqDs, TqNotes, TqLastRing, TqLastLive, TqStarted, TqT0, TqExpired, TqPrevT, TqDl, WindowHeight
	TqV := 0.645 * WindowHeight
	TqVs := []
	TqNoteD := 0.098 * WindowHeight
	TqDs := []
	TqNotes := [[], [], [], []]
	TqLastRing := -1
	TqLastLive := -1
	TqStarted := false
	TqT0 := t0
	TqExpired := false
	TqPrevT := -1
	TqDl := 0
}

TqMedian(arr) {
	w := []
	for i, x in arr
		w.Push(x)
	n := w.Length()
	i := 2
	while (i <= n)
		{
		x := w[i]
		j := i - 1
		while (j >= 1 and w[j] > x)
			{
			w[j + 1] := w[j]
			j--
			}
		w[j + 1] := x
		i++
		}
	if (Mod(n, 2) = 1)
		return w[(n // 2) + 1]
	return (w[n // 2] + w[(n // 2) + 1]) / 2.0
}

TqRing(cx, ByRef cc, ByRef rtop, ByRef pr, ByRef pg, ByRef pb) {
	global pNoteBits, NoteW, NoteH, WindowHeight
	hh := WindowHeight
	expect := NoteH - (hh * 0.0767)
	win := (hh * 0.0625) + (hh * 0.08)
	ya := Round(expect - win)
	yb := Round(expect + win)
	if (ya < 0)
		ya := 0
	if (yb > NoteH - 1)
		yb := NoteH - 1
	smin := hh * 0.004
	smax := (hh * 0.02 > 24) ? hh * 0.02 : 24
	gmin := hh * 0.045
	gmax := (hh * 0.12 > 150) ? hh * 0.12 : 150
	base := pNoteBits + (cx * 4)
	rowb := NoteW * 4
	rs := []
	re := []
	st := -1
	y := ya
	while (y <= yb)
		{
		v := NumGet(base + 0, y * rowb, "UInt")
		cb := v & 0xFF
		cg := (v >> 8) & 0xFF
		cr := (v >> 16) & 0xFF
		mx := (cr > cg) ? ((cr > cb) ? cr : cb) : ((cg > cb) ? cg : cb)
		mn := (cr < cg) ? ((cr < cb) ? cr : cb) : ((cg < cb) ? cg : cb)
		if (mx > 90 and (mx - mn) > 35)
			{
			if (st < 0)
				st := y
			}
		else if (st >= 0)
			{
			rs.Push(st)
			re.Push(y - 1)
			st := -1
			}
		y++
		}
	if (st >= 0)
		{
		rs.Push(st)
		re.Push(yb)
		}
	i := 1
	while (i < rs.Length())
		{
		s1 := rs[i]
		e1 := re[i]
		s2 := rs[i + 1]
		e2 := re[i + 1]
		h1 := e1 - s1 + 1
		h2 := e2 - s2 + 1
		gp := s2 - e1 - 1
		if (h1 >= smin and h1 <= smax and h2 >= smin and h2 <= smax and gp >= gmin and gp <= gmax)
			{
			nd := 0
			y := e1 + 1
			while (y < s2)
				{
				v := NumGet(base + 0, y * rowb, "UInt")
				cb := v & 0xFF
				cg := (v >> 8) & 0xFF
				cr := (v >> 16) & 0xFF
				mx := (cr > cg) ? ((cr > cb) ? cr : cb) : ((cg > cb) ? cg : cb)
				if (mx < 70)
					nd++
				y++
				}
			if (nd * 4 >= gp * 3)
				{
				c0 := (s1 + e2) / 2.0
				if (Abs(c0 - expect) <= hh * 0.0625)
					{
					v := NumGet(base + 0, ((s1 + e1) // 2) * rowb, "UInt")
					pb := v & 0xFF
					pg := (v >> 8) & 0xFF
					pr := (v >> 16) & 0xFF
					cc := c0
					rtop := s1
					return true
					}
				}
			}
		i++
		}
	return false
}

TqRings(ByRef agree) {
	global NoteW, TqHitY, TqRingTop, TqRef
	static fr := [0.1230, 0.3740, 0.6220, 0.8750]
	cs := []
	tops := []
	lns := []
	prs := []
	pgs := []
	pbs := []
	li := 1
	while (li <= 4)
		{
		if (TqRing(Round(NoteW * fr[li]), cc, rtop, pr, pg, pb))
			{
			cs.Push(cc)
			tops.Push(rtop)
			lns.Push(li)
			prs.Push(pr)
			pgs.Push(pg)
			pbs.Push(pb)
			}
		li++
		}
	agree := 0
	n := cs.Length()
	if (n >= 1)
		{
		md := TqMedian(cs)
		ac := []
		at := []
		for i, c0 in cs
			{
			if (Abs(c0 - md) <= 8)
				{
				ac.Push(c0)
				at.Push(tops[i])
				}
			}
		agree := ac.Length()
		if (agree >= 2)
			{
			c0 := TqMedian(ac)
			tp := TqMedian(at)
			TqHitY := (TqHitY < 0) ? c0 : ((TqHitY * 0.8) + (c0 * 0.2))
			TqRingTop := (TqRingTop < 0) ? tp : ((TqRingTop * 0.8) + (tp * 0.2))
			for i, c0 in cs
				{
				if (Abs(c0 - md) <= 8)
					{
					rf := TqRef[lns[i]]
					rf[1] := (rf[1] * 0.8) + (prs[i] * 0.2)
					rf[2] := (rf[2] * 0.8) + (pgs[i] * 0.2)
					rf[3] := (rf[3] * 0.8) + (pbs[i] * 0.2)
					}
				}
			}
		}
	return n
}

ManiaVisible() {
	global pNoteBits, NoteH
	if (!pNoteBits or NoteH < 120)
		return false
	TqRings(agree)
	return (agree >= 3)
}

ManiaStep(t) {
	global pNoteBits, NoteW, NoteH, WindowHeight, ManiaLead, BarCalculationFailsafe
	global TqHitY, TqRingTop, TqV, TqVs, TqNoteD, TqDs, TqNotes, TqRef, TqLastRing, TqLastLive, TqStarted, TqT0
	global TqExpired, TqPrevT, TqDl
	static fr := [0.1230, 0.3740, 0.6220, 0.8750]
	static keys := ["d", "f", "j", "k"]
	gapT := (TqPrevT >= 0) ? (t - TqPrevT) : 0.0
	TqPrevT := t
	if (gapT > 0 and gapT < 0.1)
		TqDl := (TqDl <= 0) ? gapT : ((TqDl * 0.9) + (gapT * 0.1))
	ts := t
	if (gapT > 0 and gapT < 0.1)
		ts := t - (((gapT < 1.0 / 60) ? gapT : (1.0 / 60)) / 2.0)
	if (!pNoteBits or NoteH < 120)
		{
		if (!TqStarted and (t - TqT0) > BarCalculationFailsafe)
			{
			TqExpired := true
			return false
			}
		return true
		}
	hh := WindowHeight
	nring := TqRings(agree)
	if (!TqStarted)
		{
		if (agree < 3)
			{
			if ((t - TqT0) > BarCalculationFailsafe)
				{
				TqExpired := true
				return false
				}
			return true
			}
		TqStarted := true
		TqLastRing := t
		TqLastLive := t
		if (TqDs.Length() = 0 and TqRingTop >= 0 and TqHitY >= 0)
			TqNoteD := 2.0 * (TqHitY - TqRingTop)
		}
	if (nring >= 1)
		{
		TqLastRing := t
		TqLastLive := t
		}
	hitY := (TqHitY >= 0) ? TqHitY : (NoteH - (hh * 0.0767))
	ringR := (TqRingTop >= 0) ? (hitY - TqRingTop) : (hh * 0.049)
	top := hitY - (1.6 * ringR) - 3
	rd := 2.0 * ringR
	minH := TqNoteD * 0.5
	maxOne := TqNoteD * 1.35
	lead := ManiaLead / 1000.0
	rowb := NoteW * 4
	moving := false
	li := 1
	while (li <= 4)
		{
		base := pNoteBits + (Round(NoteW * fr[li]) * 4)
		rf := TqRef[li]
		sr := rf[1] + rf[2] + rf[3]
		mb := []
		mh := []
		st := -1
		y := 0
		while (y <= NoteH)
			{
			colp := false
			if (y < NoteH)
				{
				v := NumGet(base + 0, y * rowb, "UInt")
				cb := v & 0xFF
				cg := (v >> 8) & 0xFF
				cr := (v >> 16) & 0xFF
				mx := (cr > cg) ? ((cr > cb) ? cr : cb) : ((cg > cb) ? cg : cb)
				mn := (cr < cg) ? ((cr < cb) ? cr : cb) : ((cg < cb) ? cg : cb)
				colp := (mx > 90 and (mx - mn) > 35)
				}
			if (colp)
				{
				if (st < 0)
					st := y
				}
			else if (st >= 0)
				{
				ye := y - 1
				rh := ye - st + 1
				if (ye < top and rh >= minH)
					{
					yc := Floor(ye - (TqNoteD / 2.0))
					if (yc < st)
						yc := st
					v := NumGet(base + 0, yc * rowb, "UInt")
					pb := v & 0xFF
					pg := (v >> 8) & 0xFF
					pr := (v >> 16) & 0xFF
					sp := pr + pg + pb
					if (sp > 0 and sr > 0)
						{
						kr := sp / sr
						dmax := Abs((pr / sp) - (rf[1] / sr))
						dg := Abs((pg / sp) - (rf[2] / sr))
						db := Abs((pb / sp) - (rf[3] / sr))
						if (dg > dmax)
							dmax := dg
						if (db > dmax)
							dmax := db
						if (kr >= 0.35 and kr <= 0.90 and dmax <= 0.06)
							{
							if (rh <= maxOne)
								{
								mb.Push(ye + 0.0)
								mh.Push(rh)
								}
							else
								{
								kk := Round(rh / TqNoteD)
								if (kk < 2)
									kk := 2
								j := 0
								while (j < kk)
									{
									mb.Push(ye - ((rh - TqNoteD) * j / (kk - 1)))
									mh.Push(0)
									j++
									}
								}
							}
						}
					}
				st := -1
				}
			y++
			}
		i := 2
		while (i <= mb.Length())
			{
			xb := mb[i]
			xh := mh[i]
			j := i - 1
			while (j >= 1 and mb[j] < xb)
				{
				mb[j + 1] := mb[j]
				mh[j + 1] := mh[j]
				j--
				}
			mb[j + 1] := xb
			mh[j + 1] := xh
			i++
			}
		lane := TqNotes[li]
		used := []
		Loop, % lane.Length()
			used.Push(false)
		for mi, bot in mb
			{
			rh := mh[mi]
			best := 0
			bd := 1000000000.0
			i := 1
			while (i <= lane.Length())
				{
				if (!used[i])
					{
					nt := lane[i]
					dtt := t - nt.tb
					d := Abs(bot - (nt.bot + (TqV * dtt)))
					win := hh * 0.012
					if (0.3 * TqV * dtt > win)
						win := 0.3 * TqV * dtt
					win += TqV / 30.0
					if (d <= win and d < bd)
						{
						best := i
						bd := d
						}
					}
				i++
				}
			if (!best)
				{
				anc := (rh > 0 and rh >= rd * 0.85 and rh <= rd * 1.15)
				lane.Push({bot: bot, tb: ts, ta: ts + ((hitY + (TqNoteD / 2.0) - bot) / TqV), n: 1, nm: 0, fired: false, b0: (anc ? bot : -1.0), t0: (anc ? ts : -1.0)})
				used.Push(true)
				continue
				}
			used[best] := true
			nt := lane[best]
			dt := ts - nt.tb
			disp := bot - nt.bot
			nt.n := nt.n + 1
			if (Abs(disp) < 1)
				continue
			single := (rh > 0 and rh >= rd * 0.85 and rh <= rd * 1.15)
			if (single and nt.t0 < 0)
				{
				nt.b0 := bot
				nt.t0 := ts
				}
			else if (single and ts - nt.t0 >= 0.25)
				{
				vs := (bot - nt.b0) / (ts - nt.t0)
				if (vs >= hh * 0.25 and vs <= hh * 1.6)
					{
					TqVs.Push(vs)
					if (TqVs.Length() > 25)
						TqVs.RemoveAt(1)
					if (TqVs.Length() >= 3)
						TqV := TqMedian(TqVs)
					}
				}
			if (rh > 0 and rh >= rd * 0.6 and rh <= rd * 1.4)
				{
				TqDs.Push(rh)
				if (TqDs.Length() > 25)
					TqDs.RemoveAt(1)
				if (TqDs.Length() >= 5)
					TqNoteD := TqMedian(TqDs)
				}
			if (dt > 0.004 and disp >= (0.7 * TqV * dt) - 3 and disp <= (1.3 * TqV * dt) + 3)
				{
				nt.nm := nt.nm + 1
				if (nt.nm >= 2)
					moving := true
				}
			nt.bot := bot
			nt.tb := ts
			if (!nt.fired)
				nt.ta := ts + ((hitY + (TqNoteD / 2.0) - bot) / TqV)
			}
		i := 2
		while (i <= lane.Length())
			{
			x := lane[i]
			j := i - 1
			while (j >= 1 and lane[j].ta > x.ta)
				{
				lane[j + 1] := lane[j]
				j--
				}
			lane[j + 1] := x
			i++
			}
		half := (TqDl < 0.05) ? (TqDl / 2.0) : 0.0
		for i, nt in lane
			{
			if (!nt.fired and nt.nm >= 2 and t + half >= nt.ta - lead)
				{
				send % "{" . keys[li] . "}"
				nt.fired := true
				break
				}
			}
		kept := []
		for i, nt in lane
			{
			if (nt.ta < t - 0.30)
				continue
			if (!nt.fired and (t - nt.tb) > 0.15)
				{
				pp := nt.bot + (TqV * (t - nt.tb))
				if (pp < top)
					{
					dup := false
					for j, o in lane
						{
						if (o.tb = ts and Abs(pp - o.bot) <= TqNoteD)
							{
							dup := true
							break
							}
						}
					if (dup)
						continue
					}
				}
			kept.Push(nt)
			}
		TqNotes[li] := kept
		li++
		}
	if (moving)
		TqLastLive := t
	return ((t - TqLastLive) <= 0.5 and (t - TqLastRing) <= 2.0)
}

NoiseHasMark(arr, n, x, tol) {
	i := 1
	while (i <= n)
		{
		if (Abs(arr[i] - x) <= tol)
			return true
		i++
		}
	return false
}

NoiseScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, QpcFreq, FishColor, FishBarColorTolerance
	global NoiseBarL, NoiseBarW, NoiseFishX, NoiseFound, NoiseScanned, NoiseFishFresh
	global NoisePrevC, NoisePrevT, NoiseFishPrev, NoiseFishT, NoiseStillX, NoiseStillC, NoiseWCal, NoiseJumpN
	global NoiseWCnt, NoiseWVote, NoiseZOK, NoiseZoneTgt
	global NoiseLastD, NoiseOscN, NoiseVelC
	global NoiseRowOff
	global NoiseCoastN
	global NoiseEHist
	global NoiseJumpHold
	global NoiseRate, NoiseRateT, NoiseN6, NoiseN8, NoiseN15, NoiseN45
	global NoiseAltW, NoiseAltN, NoiseZSeenT
	global NoiseBandT, NoiseBandB, NoiseRlW, NoiseRlN
	if (NoiseScanned)
		return NoiseFound
	NoiseScanned := true
	DllCall("QueryPerformanceCounter", "Int64*", rtnow)
	rdt := (NoiseRateT > 0) ? ((rtnow - NoiseRateT) / QpcFreq) : 0
	NoiseRateT := rtnow
	if (rdt > 0 and rdt < 0.25)
		{
		rnow := rdt / 0.040
		if (rnow < 1)
			rnow := 1
		NoiseRate := (NoiseRate * 0.8) + (rnow * 0.2)
		}
	if (NoiseRate < 1)
		NoiseRate := 1
	NoiseN6 := (NoiseRate <= 1) ? 6 : Max(2, Round(6 / NoiseRate))
	NoiseN8 := (NoiseRate <= 1) ? 8 : Max(2, Round(8 / NoiseRate))
	NoiseN15 := (NoiseRate <= 1) ? 15 : Max(3, Round(15 / NoiseRate))
	NoiseN45 := (NoiseRate <= 1) ? 45 : Max(8, Round(45 / NoiseRate))
	NoiseFound := false
	NoiseFishX := -1
	NoiseFishFresh := false
	y0 := Round(CaptureH * 0.10)
	y1 := Round(CaptureH * 0.35)
	if (y1 - y0 < 2)
		{
		y0 := 0
		y1 := CaptureH
		}
	step := 1
	ncol := CaptureW // step
	if (ncol < 40)
		return false
	bmWmax := Round(CaptureW * 0.008) + 2
	bvStep := CaptureH // 13
	if (bvStep < 1)
		bvStep := 1
	bvTot := 0
	byq := 0
	while (byq < CaptureH)
		{
		bvTot++
		byq += bvStep
		}
	bvNeed := Round(bvTot * 0.60)
	if (bvNeed < 3)
		bvNeed := 3
	bmN := 0
	bmX := []
	if (NoiseBandT > -99)
		{
		bT0 := pCaptureBits + (NoiseBandT * CaptureW * 4)
		bT2 := bT0 + (2 * CaptureW * 4)
		bB0 := pCaptureBits + ((NoiseBandB - 4) * CaptureW * 4)
		bRow := CaptureW * 4
		brun := -1
		bx := 0
		while (bx <= CaptureW)
			{
			bIsEdge := false
			if (bx < CaptureW)
				{
				v := NumGet(bT2 + 0, bx*4, "UInt")
				if (!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
					{
					tMiss := 0
					bMiss := 0
					bk := 0
					while (bk < 5)
						{
						if (bk != 2)
							{
							v := NumGet(bT0 + 0, (bk*bRow) + bx*4, "UInt")
							if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
								tMiss++
							}
						v := NumGet(bB0 + 0, (bk*bRow) + bx*4, "UInt")
						if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
							bMiss++
						if (tMiss > 1 or bMiss > 1)
							break
						bk++
						}
					if (bk >= 5)
						bIsEdge := true
					}
				}
			if (bIsEdge)
				{
				if (brun < 0)
					brun := bx
				}
			else if (brun >= 0)
				{
				if (bx - brun <= bmWmax)
					{
					bmN++
					bmX[bmN] := (brun + bx - 1) // 2
					}
				brun := -1
				}
			bx++
			}
		}
	if (bmN = 0)
		{
		brun := -1
		bx := 0
		while (bx <= CaptureW)
			{
			bIsEdge := false
			if (bx < CaptureW)
				{
				bHit := 0
				bSeen := 0
				by2 := 0
				while (by2 < CaptureH)
					{
					v := NumGet(pCaptureBits + 0, (by2*CaptureW + bx)*4, "UInt")
					bSeen++
					if (!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
						bHit++
					if ((bHit + (bvTot - bSeen)) < bvNeed)
						break
					by2 += bvStep
					}
				if (bHit >= bvNeed)
					bIsEdge := true
				}
			if (bIsEdge)
				{
				if (brun < 0)
					brun := bx
				}
			else if (brun >= 0)
				{
				if (bx - brun <= bmWmax)
					{
					bmN++
					bmX[bmN] := (brun + bx - 1) // 2
					}
				brun := -1
				}
			bx++
			}
		if (bmN >= 2)
			{
			lmid := CaptureH // 2
			lPT := -99
			lPB := -99
			lHit := false
			li := 1
			while (li <= bmN and !lHit)
				{
				lx := bmX[li]
				v := NumGet(pCaptureBits + 0, (lmid*CaptureW + lx)*4, "UInt")
				if (!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
					{
					lt := lmid
					while (lt > -18)
						{
						v := NumGet(pCaptureBits + ((lt - 1)*CaptureW + lx)*4, 0, "UInt")
						if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
							break
						lt--
						}
					lb := lmid
					while (lb < CaptureH + 19)
						{
						v := NumGet(pCaptureBits + ((lb + 1)*CaptureW + lx)*4, 0, "UInt")
						if !(!(v & 0xF0F0F0) and (v & 0xFF) <= 6 and ((v >> 8) & 0xFF) <= 10 and ((v >> 16) & 0xFF) <= 6)
							break
						lb++
						}
					if (lt > -18 and lt < 0 and lb >= CaptureH and lb < CaptureH + 19 and (lb - lt + 1) >= CaptureH * 1.2 and (lb - lt + 1) <= CaptureH * 1.7)
						{
						if (lPT > -99 and Abs(lt - lPT) <= 1 and Abs(lb - lPB) <= 1)
							{
							NoiseBandT := Max(lt, lPT)
							NoiseBandB := Min(lb, lPB)
							lHit := true
							}
						lPT := lt
						lPB := lb
						}
					}
				li++
				}
			}
		}
	NoiseEHist.Push(bmX.Clone())
	if (NoiseEHist.Length() > 20)
		NoiseEHist.RemoveAt(1)
	if (bmN >= 2 and NoiseEHist.Length() >= 20)
		{
		sN := 0
		sKeep := []
		si := 1
		while (si <= bmN)
			{
			sx := bmX[si]
			scnt := 0
			sh := 1
			while (sh <= NoiseEHist.Length())
				{
				harr := NoiseEHist[sh]
				sj := 1
				while (sj <= harr.Length())
					{
					if (Abs(harr[sj] - sx) <= 2)
						{
						scnt++
						break
						}
					sj++
					}
				sh++
				}
			if (scnt < 18 or (NoisePrevC >= 0 and NoiseWCal >= 40 and (Abs(sx - (NoisePrevC - (NoiseWCal / 2))) <= 4 or Abs(sx - (NoisePrevC + (NoiseWCal / 2))) <= 4)))
				{
				sN++
				sKeep[sN] := sx
				}
			si++
			}
		if (sN >= 2)
			{
			bmN := sN
			bmX := sKeep
			}
		}
	if (bmN >= 2 and !NoiseZOK and bmX[1] > 3 and bmX[bmN] < CaptureW - 4)
		{
		wobs := bmX[bmN] - bmX[1]
		if (wobs >= CaptureW * 0.15 and wobs <= CaptureW * 0.45)
			{
			wq := (wobs // 4) * 4
			if (!NoiseWCnt.HasKey(wq))
				NoiseWCnt[wq] := 0
			if (NoiseWCnt[wq] < 40)
				NoiseWCnt[wq] := NoiseWCnt[wq] + 1
			if (NoiseWCal >= 40 and wq != NoiseWCal)
				{
				if (!NoiseWCnt.HasKey(NoiseWCal))
					NoiseWCnt[NoiseWCal] := 0
				if (NoiseWCnt[NoiseWCal] > 0)
					NoiseWCnt[NoiseWCal] := NoiseWCnt[NoiseWCal] - 1
				}
			wLead := 0
			if (NoiseWCal >= 40 and NoiseWCnt.HasKey(NoiseWCal))
				wLead := NoiseWCnt[NoiseWCal]
			if (NoiseWCal < 40 or NoiseWCnt[wq] > wLead)
				{
				NoiseWVote := NoiseWCnt[wq]
				NoiseWCal := wq
				}
			}
		}
	wexp := (NoiseWCal >= 40) ? NoiseWCal : (CaptureW * 0.303)
	wtol := Round(CaptureW * 0.016)
	if (wtol < 10)
		wtol := 10
	pairOK := false
	pi := 1
	while (pi <= bmN)
		{
		pj := pi + 1
		while (pj <= bmN)
			{
			if (Abs((bmX[pj] - bmX[pi]) - wexp) <= wtol)
				pairOK := true
			pj++
			}
		pi++
		}
	arwOK := false
	if (!pairOK)
		{
		ay0 := Round(CaptureH * 0.46)
		ay1 := Round(CaptureH * 0.87)
		if (ay1 <= ay0 + 1)
			{
			ay0 := CaptureH // 2
			ay1 := ay0 + 2
			}
		acnt := []
		astep := 2
		ax := 0
		while (ax < CaptureW)
			{
			cc := 0
			ay := ay0
			while (ay < ay1)
				{
				v := NumGet(pCaptureBits + 0, (ay*CaptureW + ax)*4, "UInt")
				if (((((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF)) // 3)) <= 12)
					cc++
				ay += 4
				}
			acnt[ax] := cc
			ax += astep
			}
		awmin := Round(CaptureW * 0.019)
		awmax := Round(CaptureW * 0.09)
		bestAw := 0
		bestAa := -1
		bestAb := -1
		ra := -1
		ax := 0
		while (ax <= CaptureW)
			{
			isa := (ax < CaptureW and acnt[ax] >= 1)
			if (isa)
				{
				if (ra < 0)
					ra := ax
				}
			else if (ra >= 0)
				{
			rb := ax - astep
				aw := rb - ra + 1
				if (aw >= awmin and aw <= awmax and aw > bestAw)
					{
					bestAw := aw
					bestAa := ra
					bestAb := rb
					}
				ra := -1
				}
		ax += astep
			}
		if (bestAw > 0)
			{
			th := bestAw // 3
			if (th < 1)
				th := 1
			lsum := 0
			rsum := 0
			kk := 0
			while (kk < th)
				{
				lsum += acnt[bestAa + kk]
				rsum += acnt[bestAb - kk]
				kk++
				}
		useW := (NoiseWCal >= 40) ? NoiseWCal : (CaptureW * 0.30)
			ains := Round(useW * 0.125)
			acx := (bestAa + bestAb) // 2
			if (rsum > lsum)
				{
				barRp := acx + ains
			barLp := barRp - Round(useW)
				}
			else
				{
				barLp := acx - ains
			barRp := barLp + Round(useW)
				}
			if (barLp < 0)
			barLp := barLp
			if (barRp > CaptureW - 1)
			barRp := barRp
			if (barRp - barLp >= 40)
				{
				arwL := barLp
				arwR := barRp
				arwOK := true
				}
			}
		}
	wexp := (NoiseWCal >= 40) ? NoiseWCal : (CaptureW * 0.303)
	wtol := Round(CaptureW * 0.016)
	if (wtol < 10)
		wtol := 10
	nrun := 0
	if (!pairOK and !arwOK)
		{
		lum := []
		gex := []
		hist := []
		bi := 0
		while (bi < 64)
			{
			hist[bi] := 0
			bi++
			}
		i := 0
		while (i < ncol)
			{
			x := i * step
			s := 0
			sg := 0
			smx := 0
			c := 0
			y := y0
			while (y < y1)
				{
				v := NumGet(pCaptureBits + 0, (y*CaptureW + x)*4, "UInt")
				pb := (v & 0xFF)
				pg := ((v >> 8) & 0xFF)
				pr := ((v >> 16) & 0xFF)
				s += (pr + pg + pb) // 3
				sg += pg
				smx += (pr > pb) ? pr : pb
				c++
				y += 2
				}
			if (c < 1)
				c := 1
			lv := s // c
			lum[i] := lv
			gex[i] := (sg - smx) // c
			bi := lv // 4
			if (bi > 63)
				bi := 63
			if (bi < 0)
				bi := 0
			hist[bi] := hist[bi] + 1
			i++
			}
		need := Round(ncol * 0.20)
		acc := 0
		bg := 0
		bi := 0
		while (bi < 64)
			{
			acc += hist[bi]
			if (acc >= need)
				{
				bg := bi * 4
				break
				}
			bi++
			}
		need := Round(ncol * 0.98)
		acc := 0
		pk := 255
		bi := 0
		while (bi < 64)
			{
			acc += hist[bi]
			if (acc >= need)
				{
				pk := bi * 4
				break
				}
			bi++
			}
		if (pk - bg < 40)
			return false
		thr := bg + ((pk - bg) * 0.45)
		gapmax := Round(ncol * 0.025)
		if (gapmax < 5)
			gapmax := 5
		minw := Round(ncol * 0.22)
		if (minw < 20)
			minw := 20
		rs := -1
		re := -1
		gap := 0
		nrun := 0
		rA := []
		rB := []
		i := 0
		while (i <= ncol)
			{
			isb := (i < ncol and lum[i] >= thr)
			if (isb)
				{
				if (rs < 0)
					rs := i
				re := i
				gap := 0
				}
			else if (rs >= 0)
				{
				gap++
				if (gap > gapmax or i = ncol)
					{
					gsum := 0
					gn := 0
					gi := rs
					while (gi <= re)
						{
						gsum += gex[gi]
						gn++
						gi++
						}
					if (gn < 1)
						gn := 1
					if (re - rs + 1 >= minw and (gsum // gn) >= 25)
						{
						nrun++
						rA[nrun] := rs
						rB[nrun] := re
						}
					rs := -1
					gap := 0
					}
				}
			i++
			}
		}
	gotBar := (nrun >= 1)
	bs := -99999
	be := -1
	DllCall("QueryPerformanceCounter", "Int64*", tnow)
	fresh := (NoisePrevT > 0 and ((tnow - NoisePrevT) / QpcFreq) < 0.6)
	if (gotBar)
		{
		bestI := 0
		bestSc := -999999
		k := 1
		while (k <= nrun)
			{
			w := rB[k] - rA[k] + 1
			cx := ((rA[k] + rB[k]) * step) // 2
			sc := w
			if (fresh)
				sc := w - (Abs(cx - NoisePrevC) // step)
			if (sc > bestSc)
				{
				bestSc := sc
				bestI := k
				}
			k++
			}
		bs := rA[bestI]
		be := rB[bestI]
		if (NoiseWCal < 40 and rA[bestI] > 0 and rB[bestI] < ncol - 1)
			NoiseWCal := (be - bs + 1) * step
		}
	bdL := 0
	bdOK := false
	bdR := -1
	bdBest := 999999
	bdPair := false
	bdFresh := (NoisePrevT > 0 and NoisePrevC >= 0 and ((tnow - NoisePrevT) / QpcFreq) < 0.8)
	arwC := arwOK ? ((arwL + arwR) // 2) : -99999
	mirL := NoisePrevC - (wexp / 2)
	mirR := NoisePrevC + (wexp / 2)
	mirTol := Round(CaptureW * 0.03)
	if (mirTol < 12)
		mirTol := 12
	bi2 := 1
	while (bi2 <= bmN)
		{
		bj := bi2 + 1
		while (bj <= bmN)
			{
			sep := bmX[bj] - bmX[bi2]
			isMirror := (bdFresh and ((Abs(bmX[bj] - mirL) <= mirTol and bmX[bi2] < mirL - (wexp / 2))
				or (Abs(bmX[bi2] - mirR) <= mirTol and bmX[bj] > mirR + (wexp / 2))))
			if (Abs(sep - wexp) <= wtol and !isMirror)
				{
				cc := (bmX[bi2] + bmX[bj]) // 2
				scr := Abs(sep - wexp) * 2
				if (bdFresh)
					scr += Abs(cc - NoisePrevC)
				else if (arwOK)
					scr += Abs(cc - arwC)
				if (scr < bdBest)
					{
					bdBest := scr
					bdL := bmX[bi2]
					bdOK := true
					bdR := bmX[bj]
					bdPair := true
					}
				}
			bj++
			}
		bi2++
		}
	if (bdPair and arwOK and !bdFresh and Abs(((bdL + bdR) // 2) - arwC) > Round(CaptureW * 0.07))
		{
		bdOK := false
		bdPair := false
		}
	DllCall("QueryPerformanceCounter", "Int64*", altNow)
	if (NoiseZOK)
		NoiseZSeenT := altNow
	altWin := (!NoiseZOK and NoiseZSeenT > 0 and ((altNow - NoiseZSeenT) / QpcFreq) < 4.0)
	if (bdPair or !altWin)
		NoiseAltN := 0
	else if (NoiseWCal >= 40)
		{
		altBest := -1
		altL := 0
		altR := 0
		ai := 1
		while (ai <= bmN)
			{
			aj := ai + 1
			while (aj <= bmN)
				{
				asep := bmX[aj] - bmX[ai]
				arat := (asep * 100) // NoiseWCal
				if ((arat >= 50 and arat <= 92) or (arat >= 108 and arat <= 150))
					{
					if (NoiseAltW > 0)
						asc := Abs(asep - NoiseAltW)
					else if (NoiseFishPrev >= 0)
						asc := Abs(((bmX[ai] + bmX[aj]) // 2) - NoiseFishPrev)
					else
						asc := 0
					if (altBest < 0 or asc < altBest)
						{
						altBest := asc
						altL := bmX[ai]
						altR := bmX[aj]
						}
					}
				aj++
				}
			ai++
			}
		if (altBest < 0)
			{
			NoiseAltN := 0
			NoiseAltW := 0
			}
		else if (NoiseAltW > 0 and Abs((altR - altL) - NoiseAltW) <= 4)
			NoiseAltN := NoiseAltN + 1
		else
			{
			NoiseAltW := altR - altL
			NoiseAltN := 1
			}
		if (NoiseAltN >= 3)
			{
			NoiseWCal := altR - altL
			NoiseWCnt := {}
			NoiseWVote := 0
			NoiseJumpN := 0
			NoiseOscN := 0
			NoiseCoastN := 0
			NoiseAltN := 0
			NoiseAltW := 0
			bdL := altL
			bdR := altR
			bdOK := true
			bdPair := true
			bdFresh := false
			wexp := NoiseWCal
			}
		}
	if (!bdPair and NoiseWCal >= 40 and bmN >= 2)
		{
		rlN := 0
		ri := 1
		while (ri < bmN)
			{
			rj := ri + 1
			while (rj <= bmN)
				{
				rsep := bmX[rj] - bmX[ri]
				if (rsep >= CaptureW * 0.15 and rsep <= CaptureW * 0.45)
					{
					rlN++
					rlL := bmX[ri]
					rlR := bmX[rj]
					}
				rj++
				}
			ri++
			}
		if (rlN = 1 and Abs((rlR - rlL) - NoiseWCal) > wtol and (NoisePrevC < 0 or Abs(((rlL + rlR) // 2) - NoisePrevC) <= CaptureW * 0.3))
			{
			if (NoiseRlW > 0 and Abs((rlR - rlL) - NoiseRlW) <= 3)
				NoiseRlN := NoiseRlN + 1
			else
				{
				NoiseRlW := rlR - rlL
				NoiseRlN := 1
				}
			if (NoiseRlN >= 2)
				{
				NoiseWCal := rlR - rlL
				NoiseWCnt := {}
				NoiseWVote := 0
				NoiseJumpN := 0
				NoiseOscN := 0
				NoiseCoastN := 0
				NoiseRlN := 0
				NoiseRlW := 0
				bdL := rlL
				bdR := rlR
				bdOK := true
				bdPair := true
				bdFresh := false
				wexp := NoiseWCal
				}
			}
		else
			NoiseRlN := 0
		}
	if (!bdOK)
		{
		bi2 := 1
		while (bi2 <= bmN)
			{
			cLx := bmX[bi2]
			cRx := Round(bmX[bi2] + wexp)
			cc := (cLx + cRx) // 2
			scr := bdFresh ? Abs(cc - NoisePrevC) : (arwOK ? Abs(cc - arwC) : 40)
			if (cRx < CaptureW - 3 and !(NoiseFishPrev >= 0 and Abs(cRx - NoiseFishPrev) <= 12) and !NoiseHasMark(bmX, bmN, cRx, wtol))
				scr += CaptureW // 2
			if (NoiseWCal >= 40 and cRx > CaptureW + (CaptureW // 60))
				scr += CaptureW
			if (scr < bdBest)
				{
				bdBest := scr
				bdL := cLx
				bdOK := true
				bdR := cRx
				}
			cRx := bmX[bi2]
			cLx := Round(bmX[bi2] - wexp)
			cc := (cLx + cRx) // 2
			scr := bdFresh ? Abs(cc - NoisePrevC) : (arwOK ? Abs(cc - arwC) : 60)
			if (cLx > 2 and !(NoiseFishPrev >= 0 and Abs(cLx - NoiseFishPrev) <= 12) and !NoiseHasMark(bmX, bmN, cLx, wtol))
				scr += CaptureW // 2
			if (NoiseWCal >= 40 and cLx < -(CaptureW // 60))
				scr += CaptureW
			if (scr < bdBest)
				{
				bdBest := scr
				bdL := cLx
				bdOK := true
				bdR := cRx
				}
			bi2++
			}
		}
	if (!bdOK and arwOK and NoiseWCal >= 40)
		{
		bdL := arwL
		bdOK := true
		bdR := arwR
		}
	if (bdOK and bdFresh and NoiseCoastN = 0)
		{
		ccF := (bdL + bdR) // 2
		if (Abs(ccF - NoisePrevC) > Round(CaptureW * 0.12 * NoiseRate))
			{
			NoiseJumpN := NoiseJumpN + 1
			if (NoiseJumpN < NoiseN8)
				bdOK := false
			else
				NoiseJumpN := 0
			}
		}
	if (bdOK and bdR - bdL >= 40)
		{
		bs := bdL // step
		be := bdR // step
		gotBar := true
		if (bdPair and NoiseWVote < 2)
			{
			if (NoiseWCal < 40)
				NoiseWCal := bdR - bdL
			else if (Abs((bdR - bdL) - NoiseWCal) <= NoiseWCal * 0.10)
				NoiseWCal := (NoiseWCal * 0.90) + ((bdR - bdL) * 0.10)
			}
		}
	if (gotBar and bs >= 0 and bdFresh and NoiseCoastN = 0)
		{
		ccF2 := ((bs + be) * step) // 2
		if (Abs(ccF2 - NoisePrevC) > Round(CaptureW * 0.12 * NoiseRate))
			{
			NoiseJumpN := NoiseJumpN + 1
			if (NoiseJumpN < NoiseN15)
				gotBar := false
			else
				NoiseJumpN := 0
			}
		else
			NoiseJumpN := 0
		}
	if (gotBar and bdFresh and NoisePrevC >= 0)
		{
		ccF3 := ((bs + be) * step) // 2
		dNow := ccF3 - NoisePrevC
		if (NoiseLastD != 0 and (dNow * NoiseLastD) < 0 and Abs(dNow) > Round(CaptureW * 0.02 * NoiseRate) and NoiseOscN < NoiseN6)
			{
			NoiseOscN := NoiseOscN + 1
			oHalf := (be - bs) // 2
			bs := (NoisePrevC // step) - oHalf
			be := (NoisePrevC // step) + oHalf
			}
		else
			{
			NoiseOscN := 0
			NoiseLastD := dNow
			NoiseVelC := ((NoiseVelC * 6) + (dNow * 4)) // 10
			}
		}
	if (gotBar and NoiseWCal >= 40)
		{
		cwid := (be - bs + 1) * step
		if (Abs(cwid - NoiseWCal) > (NoiseWCal // 4))
			gotBar := false
		}
	if (!gotBar)
		{
		if (NoisePrevC >= 0 and NoiseWCal >= 40 and NoiseCoastN < NoiseN6)
			{
			NoiseCoastN := NoiseCoastN + 1
			cstep := NoiseVelC
			cmax := Round(CaptureW * 0.035 * NoiseRate)
			if (cmax < 25)
				cmax := 25
			if (cstep > cmax)
				cstep := cmax
			if (cstep < -cmax)
				cstep := -cmax
			predC := NoisePrevC + cstep
			if (predC < 0)
				predC := 0
			if (predC > CaptureW)
				predC := CaptureW
			bs := Round((predC - (NoiseWCal / 2)) / step)
			be := Round((predC + (NoiseWCal / 2)) / step)
			gotBar := true
			}
		else
			return false
		}
	else
		NoiseCoastN := 0
	NoiseBarL := FishBarLeft + (bs * step)
	NoiseBarW := (be - bs + 1) * step
	NoiseFound := true
	NoisePrevC := ((bs + be) * step) // 2
	NoisePrevT := tnow
	if (Abs(NoisePrevC - NoiseStillX) <= 2)
		NoiseStillC := NoiseStillC + 1
	else
		{
		NoiseStillC := 0
		NoiseStillX := NoisePrevC
		}
	if (NoiseStillC >= NoiseN45)
		{
		NoisePrevT := 0
		NoiseStillC := 0
		}
	fbgr := ToBGR(ColMain(FishColor))
	ftB := (fbgr >> 16) & 0xFF
	ftG := (fbgr >> 8) & 0xFF
	ftR := fbgr & 0xFF
	ftol := FishBarColorTolerance
	if (ftol < 6)
		ftol := 6
	frow := CaptureH // 2
	fneed := (NoiseZOK or NoiseZoneTgt >= 0) ? 3 : 4
	fwmax := Round(CaptureW * 0.028)
	if (fwmax < 8)
		fwmax := 8
	edgeM := Round(CaptureW * 0.016)
	if (edgeM < 10)
		edgeM := 10
	barA := bs * step
	barB := be * step
	nf := 0
	fX := []
	fx2 := 0
	while (fx2 < CaptureW)
		{
		pv := NumGet(pCaptureBits + 0, (frow*CaptureW + fx2)*4, "UInt")
		if ((Abs((pv & 0xFF) - ftB) <= ftol and Abs(((pv >> 8) & 0xFF) - ftG) <= ftol and Abs(((pv >> 16) & 0xFF) - ftR) <= ftol) or (((pv >> 8) & 0xFF) >= 34 and ((pv >> 8) & 0xFF) <= 104 and ((pv >> 16) & 0xFF) <= 52 and (pv & 0xFF) <= 76 and ((pv >> 8) & 0xFF) >= ((pv >> 16) & 0xFF) + 10 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 4 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) >= 14 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) <= 74))
			{
			fst := fx2
			while (fx2 < CaptureW)
				{
				pv := NumGet(pCaptureBits + 0, (frow*CaptureW + fx2)*4, "UInt")
				if !((Abs((pv & 0xFF) - ftB) <= ftol and Abs(((pv >> 8) & 0xFF) - ftG) <= ftol and Abs(((pv >> 16) & 0xFF) - ftR) <= ftol) or (((pv >> 8) & 0xFF) >= 34 and ((pv >> 8) & 0xFF) <= 104 and ((pv >> 16) & 0xFF) <= 52 and (pv & 0xFF) <= 76 and ((pv >> 8) & 0xFF) >= ((pv >> 16) & 0xFF) + 10 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 4 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) >= 14 and ((((pv >> 16) & 0xFF) + ((pv >> 8) & 0xFF) + (pv & 0xFF)) // 3) <= 74))
					break
				fx2++
				}
			fw := fx2 - fst
			if (fw >= 3 and fw <= fwmax)
				{
				fcx := fst + (fw // 2)
				fhits := 0
				fk := 1
				while (fk <= 5)
					{
					fy := Floor(CaptureH * (fk*2 - 1) / 10)
					if (fy >= CaptureH)
						fy := CaptureH - 1
					pv := NumGet(pCaptureBits + 0, (fy*CaptureW + fcx)*4, "UInt")
					if (NoiseIsCore(pv, ftB, ftG, ftR, ftol))
						fhits++
					fk++
					}
				if (fhits >= fneed and Abs(fcx - barA) > edgeM and Abs(fcx - barB) > edgeM)
					{
					gSum := 0
					gN := 0
					fy := 2
					while (fy < CaptureH - 2)
						{
						v := NumGet(pCaptureBits + 0, (fy*CaptureW + fcx)*4, "UInt")
						gSum += ((v >> 8) & 0xFF)
						gN++
						fy++
						}
					if (gN < 1)
						gN := 1
					ownG := gSum // gN
					maxL := 0
					maxR := 0
					kk := 1
					while (kk <= 4)
						{
						xx := fst - kk
						if (xx < 0)
							xx := 0
						v := NumGet(pCaptureBits + 0, (frow*CaptureW + xx)*4, "UInt")
						gv := (v >> 8) & 0xFF
						if (gv > maxL)
							maxL := gv
						xx := fx2 - 1 + kk
						if (xx > CaptureW - 1)
							xx := CaptureW - 1
						v := NumGet(pCaptureBits + 0, (frow*CaptureW + xx)*4, "UInt")
						gv := (v >> 8) & 0xFF
						if (gv > maxR)
							maxR := gv
						kk++
						}
					if (maxL >= ownG + 80 and maxR >= ownG + 80)
						{
						nf++
						fX[nf] := fcx
						}
					}
				}
			}
		else
			fx2++
		}
	if (NoiseBandT > -99)
		{
		pTop := Max(-17, NoiseBandT - Round(CaptureH * 0.41) + 1)
		pBot := NoiseBandT - 2
		if (pBot - pTop >= 4)
			{
			pr0 := pCaptureBits + (((pTop + pBot) // 2) * CaptureW * 4)
			pr1 := pCaptureBits + ((pTop + 1) * CaptureW * 4)
			pr2 := pCaptureBits + ((pBot - 1) * CaptureW * 4)
			nc := 0
			cX := []
			fk := 1
			while (fk <= nf)
				{
				pv := NumGet(pr0 + 0, fX[fk]*4, "UInt")
				if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
					{
					pv := NumGet(pr1 + 0, fX[fk]*4, "UInt")
					if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
						{
						pv := NumGet(pr2 + 0, fX[fk]*4, "UInt")
						if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
							{
							nc++
							cX[nc] := fX[fk]
							}
						}
					}
				fk++
				}
			if (nc >= 1)
				{
				fX := cX
				nf := nc
				}
			else
				{
				mN := 0
				mX := []
				mx2 := 0
				while (mx2 < CaptureW)
					{
					pv := NumGet(pr0 + 0, mx2*4, "UInt")
					if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
						{
						mst := mx2
						while (mx2 < CaptureW)
							{
							pv := NumGet(pr0 + 0, mx2*4, "UInt")
							if !((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
								break
							mx2++
							}
						mw := mx2 - mst
						if (mw >= 3 and mw <= Max(8, Round(CaptureW * 0.014)))
							{
							mcx := mst + (mw // 2)
							pv := NumGet(pr1 + 0, mcx*4, "UInt")
							if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
								{
								pv := NumGet(pr2 + 0, mcx*4, "UInt")
								if ((pv & 0xFF) <= 52 and ((pv >> 16) & 0xFF) <= 12 and ((pv >> 8) & 0xFF) >= 40 and ((pv >> 8) & 0xFF) <= 80 and ((pv >> 8) & 0xFF) >= (pv & 0xFF) + 8)
									{
									ownG := (NumGet(pr0 + 0, mcx*4, "UInt") >> 8) & 0xFF
									maxL := 0
									maxR := 0
									kk := 1
									while (kk <= 4)
										{
										xx := Max(0, mst - kk)
										gv := (NumGet(pr0 + 0, xx*4, "UInt") >> 8) & 0xFF
										if (gv > maxL)
											maxL := gv
										xx := Min(CaptureW - 1, mx2 - 1 + kk)
										gv := (NumGet(pr0 + 0, xx*4, "UInt") >> 8) & 0xFF
										if (gv > maxR)
											maxR := gv
										kk++
										}
									if (maxL >= ownG + 80 and maxR >= ownG + 80)
										{
										mN++
										mX[mN] := mcx
										}
									}
								}
							}
						}
					else
						mx2++
					}
				if (mN >= 1)
					{
					fX := mX
					nf := mN
					}
				}
			}
		}
	if (nf < 1)
		{
		if (NoiseFishT > 0 and NoiseFishPrev >= 0 and ((tnow - NoiseFishT) / QpcFreq) < 1.2)
			NoiseFishX := FishBarLeft + NoiseFishPrev
		return true
		}
	fpick := fX[1]
	if (NoiseFishT > 0 and NoiseFishPrev >= 0 and ((tnow - NoiseFishT) / QpcFreq) < 0.35)
		{
		fjmax := Round(CaptureW * 0.10)
		if (fjmax < 100)
			fjmax := 100
		fnear := false
		fk2 := 1
		while (fk2 <= nf)
			{
			if (Abs(fX[fk2] - NoiseFishPrev) <= fjmax)
				fnear := true
			fk2++
			}
		if (!fnear)
			{
			NoiseFishX := FishBarLeft + NoiseFishPrev
			return true
			}
		}
	if (NoiseFishT > 0 and ((tnow - NoiseFishT) / QpcFreq) < 0.6)
		{
		fbestd := 999999
		k := 1
		while (k <= nf)
			{
			fd := Abs(fX[k] - NoiseFishPrev)
			if (fd < fbestd)
				{
				fbestd := fd
				fpick := fX[k]
				}
			k++
			}
		}
	NoiseFishX := FishBarLeft + fpick
	NoiseFishFresh := true
	NoiseFishPrev := fpick
	NoiseFishT := tnow
	return true
}

;====================================================================================================;

BellonaScan() {
	global pCaptureBits, CaptureW, CaptureH
	global BelA, BelB, BelF, BelOK, BelSeen
	BelSeen := false
	BelA := [0, 0]
	BelB := [0, 0]
	BelF := [-1, -1]
	BelOK := [false, false]
	step := 4
	ncol := CaptureW // step
	col := []
	i := 0
	while (i < ncol)
		{
		x := i * step
		s := 0
		c := 0
		y := 5
		while (y < CaptureH - 5)
			{
			v := NumGet(pCaptureBits + 0, (y*CaptureW + x)*4, "UInt")
			s += ((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF)) // 3
			c++
			y += 4
			}
		col[i] := (c > 0) ? (s // c) : 0
		i++
		}
	pref := []
	pref[0] := 0
	i := 0
	while (i < ncol)
		{
		pref[i+1] := pref[i] + col[i]
		i++
		}
	halfc := ncol // 2
	gapmax := Round(ncol * 0.035)
	if (gapmax < 4)
		gapmax := 4
		minw := Round(halfc * 0.15)
		maxw := Round(halfc * 0.85)
	sd := 1
	while (sd <= 2)
		{
		lo := (sd = 1) ? 0 : halfc
		hi := (sd = 1) ? halfc : ncol
		hist := []
		bi := 0
		while (bi < 64)
			{
			hist[bi] := 0
			bi++
			}
		k := 0
		i := lo
		while (i < hi)
			{
			bi := col[i] // 4
			if (bi > 63)
				bi := 63
			if (bi < 0)
				bi := 0
			hist[bi] := hist[bi] + 1
			k++
			i++
			}
		need := Round(k * 0.20)
		acc := 0
		bg := 0
		bi := 0
		while (bi < 64)
			{
			acc += hist[bi]
			if (acc >= need)
				{
				bg := bi * 4
				break
				}
			bi++
			}
		need := Round(k * 0.98)
		acc := 0
		pk := 255
		bi := 0
		while (bi < 64)
			{
			acc += hist[bi]
			if (acc >= need)
				{
				pk := bi * 4
				break
				}
			bi++
			}
		thr := bg + ((pk - bg) * 0.40)
		if (thr < bg + 25)
			thr := bg + 25

		bestLen := 0
		bestS := -1
		bestE := -1
		rs := -1
		re := -1
		gap := 0
		i := lo
		while (i < hi)
			{
			if (col[i] >= thr)
				{
				if (rs < 0)
					rs := i
				re := i
				gap := 0
				}
			else if (rs >= 0)
				{
				gap++
				if (gap > gapmax)
					{
					if (re - rs > bestLen)
						bestLen := re - rs, bestS := rs, bestE := re
					rs := -1
					gap := 0
					}
				}
			i++
			}
		if (rs >= 0 and re - rs > bestLen)
			bestLen := re - rs, bestS := rs, bestE := re

		barw := bestLen + 1
		bestIn := (bestS >= 0) ? ((pref[bestE+1] - pref[bestS]) / barw) : 0
		bestSc := bestIn - bg
		if (bestS >= 0 and barw >= minw and barw <= maxw and bestSc >= 28)
			BelSeen := true
		if (bestS >= 0 and barw >= minw and barw <= maxw and bestSc >= 120)
			{
			BelA[sd] := bestS * step
			BelB[sd] := bestE * step
			BelOK[sd] := true
			fhi := bestIn * 0.62
			flo := (pk - bg) * 0.15
			if (flo < 20)
				flo := 20
			flo := bg + flo
			wcap := Round(halfc * 0.10)
			if (wcap < 2)
				wcap := 2
			s0 := bestS - 3
			if (s0 < lo)
				s0 := lo
			s1 := bestE + 3
			if (s1 > hi - 1)
				s1 := hi - 1
			fbest := 99999
			fs := -1
			fe := -1
			cs := -1
			i := s0
			while (i <= s1 + 1)
				{
				isf := (i <= s1 and col[i] >= flo and col[i] < fhi)
				if (isf)
					{
					if (cs < 0)
						cs := i
					}
				else if (cs >= 0)
					{
					ce := i - 1
					if (ce - cs <= wcap and cs > lo and ce < hi - 1 and col[cs-1] >= fhi and col[ce+1] >= fhi)
						{
						cm := (pref[ce+1] - pref[cs]) / (ce - cs + 1)
						if (cm < fbest)
							fbest := cm, fs := cs, fe := ce
						}
					cs := -1
					}
				i++
				}
			if (fs >= 0)
				BelF[sd] := ((fs + fe) * step) // 2
			}
		sd++
		}
	return (BelOK[1] or BelOK[2]) ? 2 : (BelSeen ? 1 : 0)
}

BellonaDrive(sd) {
	global BelA, BelB, BelF, BelOK, BelPrevF, BelPrevB, BelPrevT, BelVel, BelBVel, BelDown, QpcFreq
	global BelSide, BelAcc, BelBias, WindowWidth
	if (!BelOK[sd])
		return
	bar := (BelA[sd] + BelB[sd]) / 2
	fish := BelF[sd]
	if (fish < 0)
		{
		if (BelSide[sd] = 0)
			return
		BelAcc[sd] := 0
		BellonaSet(sd, BelSide[sd] > 0)
		return
		}
	rs := WindowWidth / 2560
	if (rs <= 0)
		rs := 1
	BelSide[sd] := (fish > bar) ? 1 : -1
	DllCall("QueryPerformanceCounter", "Int64*", tn)
	dt := 0
	if (BelPrevT[sd] > 0)
		{
		dt := (tn - BelPrevT[sd]) / QpcFreq
		if (dt > 0.0005 and dt < 0.5)
			{
			BelVel[sd]  := BelVel[sd]  * 0.4 + ((fish - BelPrevF[sd]) / dt) * 0.6
			BelBVel[sd] := BelBVel[sd] * 0.4 + ((bar  - BelPrevB[sd]) / dt) * 0.6
			}
		}
	BelPrevT[sd] := tn
	BelPrevF[sd] := fish
	BelPrevB[sd] := bar
	e := bar - fish
	rel := BelBVel[sd] - BelVel[sd]
	if (Abs(e) <= 36 * rs and Abs(rel) <= 120 * rs)
		{
		kp := 0.0122 / rs
		kd := 0.00488 / rs
		if (dt > 0 and dt < 0.1)
			{
			BelBias[sd] := BelBias[sd] - (0.25 * kp * e * dt)
			if (BelBias[sd] > 0.2)
				BelBias[sd] := 0.2
			if (BelBias[sd] < -0.2)
				BelBias[sd] := -0.2
			}
		duty := 0.463 + BelBias[sd] - (kp * e) - (kd * rel)
		if (duty < 0)
			duty := 0
		if (duty > 1)
			duty := 1
		BelAcc[sd] := BelAcc[sd] + duty
		if (BelAcc[sd] >= 1)
			{
			BelAcc[sd] := BelAcc[sd] - 1
			want := true
			}
		else
			want := false
		}
	else
		want := ((e + (rel * 0.5)) < 0)
	BellonaSet(sd, want)
}

BellonaSet(sd, want) {
	global BelDown
	btn := (sd = 1) ? "LButton" : "RButton"
	if (want and (!BelDown[sd] or !GetKeyState(btn)))
		{
		if (sd = 1)
			send {lbutton down}
		else
			send {rbutton down}
		BelDown[sd] := true
		}
	else if (!want and (BelDown[sd] or GetKeyState(btn)))
		{
		if (sd = 1)
			send {lbutton up}
		else
			send {rbutton up}
		BelDown[sd] := false
		}
}

BellonaRelease() {
	global BelDown
	send {lbutton up}
	send {rbutton up}
	BelDown := [false, false]
}

LineScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global LineList, LineFishX, LineNoteX, LineFound, LineScanned
	global LineBarL, LineBarW, LineBarAge, LineFishSeen, SpecialRod, DarkHoldN, DarkFlashing, DarkAcc
	if (LineScanned)
		return LineFound
	LineScanned := true
	if (SpecialRod = "Darkheart")
		{
		if (FrameIsDark())
			{
			DarkHoldN := DarkHoldN + 1
			if (DarkHoldN <= 45 and LineBarW >= 1)
				{
				if (!DarkFlashing)
					DarkAcc := 0
				DarkFlashing := true
				return LineFound
				}
			}
		else
			{
			DarkHoldN := 0
			DarkFlashing := false
			}
		}
	LineFound := false
	LineFishSeen := false
	LineFishX := -1
	LineNoteX := -1
	LineList := []

	VarSetCapacity(HitBuf, CaptureW * 4, 0)
	pHits := &HitBuf

	pFn := LineHitsFn()
	if (pFn)
		rows := DllCall(pFn, "Ptr", pCaptureBits, "Int", CaptureW, "Int", CaptureH, "Ptr", pHits, "Int")
	else
		rows := LineHitsAhk(pCaptureBits, CaptureW, CaptureH, pHits)

	need := Round(rows * 0.5)
	if (need < 2)
		need := 2

	s := -1
	p := -1
	x := 1
	q := pHits + 4
	while (x < CaptureW)
		{
		if (NumGet(q + 0, 0, "UInt") >= need)
			{
			if (s < 0)
				s := x, p := x
			else if (x - p <= 3)
				p := x
			else
				{
				LineList.Push((s + p) // 2)
				s := x
				p := x
				}
			}
		x++, q += 4
		}
	if (s >= 0)
		{
		LineList.Push((s + p) // 2)
		}
	if (SpecialRod = "Black Fairy")
		{
		LineFound := FairyLines()
		return LineFound
		}

	bestGap := 999
	fi := -1
	i := 1
	while (i < LineList.Length())
		{
		gap := LineList[i+1] - LineList[i]
		if (gap >= 4 and gap <= 20 and gap < bestGap)
			bestGap := gap, fi := i
		i++
		}
	pinCol := false
	if (SpecialRod = "Pinions Aria" and PinMarkerX(fcx))
		{
		pinCol := true
		ci := 1
		while (ci < LineList.Length())
			{
			cg := LineList[ci+1] - LineList[ci]
			if (cg >= 3 and cg <= 20 and Abs(((LineList[ci] + LineList[ci+1]) / 2) - fcx) <= 8)
				{
				fcx := (LineList[ci] + LineList[ci+1]) / 2
				break
				}
			ci++
			}
		}
	else if (fi < 0)
		{
		LineBarAge := LineBarAge + 1
		return false
		}
	else
		fcx := (LineList[fi] + LineList[fi+1]) / 2
	LineFishX := FishBarLeft + fcx
	LineFishSeen := true

	others := []
	i := 1
	while (i <= LineList.Length())
		{
		if (pinCol ? (Abs(LineList[i] - fcx) > 8 and LineList[i] >= 3 and LineList[i] <= CaptureW - 4) : (i != fi and i != fi + 1))
			others.Push(LineList[i])
		i++
		}

	if (others.Length() >= 2)
		{
		expW := (LineBarW >= 40) ? LineBarW : 0
		lo := -1
		hi := -1
		if (pinCol)
			{
			oLft := others[1]
			oRgt := others[others.Length()]
			if (oRgt - oLft >= 40 and oRgt - oLft <= CaptureW * 0.75)
				{
				lo := oLft
				hi := oRgt
				if (expW > 0 and Abs((oRgt - oLft + 1) - expW) > expW * 0.25)
					{
					pi := 1
					while (pi < others.Length())
						{
						pj := pi + 1
						while (pj <= others.Length())
							{
							if (Abs((others[pj] - others[pi] + 1) - expW) <= 6)
								{
								lo := others[pi]
								hi := others[pj]
								pi := others.Length()
								break
								}
							pj++
							}
						pi++
						}
					}
				}
			}
		vgSkip := false
		if (SpecialRod = "Verdant Oath")
			{
			vgSkip := true
			vgo1 := Round(CaptureW * 0.005)
			vgo2 := Round(CaptureW * 0.018)
			vgR := []
			vgL := []
			vgi := 1
			while (vgi <= LineList.Length())
				{
				vgR[vgi] := LineGreenAt(LineList[vgi] + vgo1, LineList[vgi] + vgo2)
				vgL[vgi] := LineGreenAt(LineList[vgi] - vgo1, LineList[vgi] - vgo2)
				vgi++
				}
			vgi := 1
			while (vgi < LineList.Length())
				{
				if (vgR[vgi] and vgi != fi and vgi != fi + 1)
					{
					vgj := vgi + 1
					while (vgj <= LineList.Length())
						{
						if (vgL[vgj] and vgj != fi and vgj != fi + 1 and LineList[vgj] - LineList[vgi] >= 40 and (lo < 0 or LineList[vgj] - LineList[vgi] > hi - lo))
							{
							lo := LineList[vgi]
							hi := LineList[vgj]
							}
						vgj++
						}
					}
				vgi++
				}
			if (lo < 0 and expW > 0)
				{
				vgi := 1
				while (vgi <= LineList.Length())
					{
					vge := LineList[vgi]
					if (vgi != fi and vgi != fi + 1 and vgR[vgi] and LineBrownAt(vge - vgo1))
						{
						lo := vge
						hi := vge + expW - 1
						if (hi > CaptureW - 1)
							hi := CaptureW - 1
						break
						}
					if (vgi != fi and vgi != fi + 1 and vgL[vgi] and LineBrownAt(vge + vgo1))
						{
						hi := vge
						lo := vge - expW + 1
						if (lo < 0)
							lo := 0
						break
						}
					vgi++
					}
				}
			}
		bestScore := 999999
		oi := vgSkip ? others.Length() : 1
		while (lo < 0 and oi < others.Length())
			{
			oj := oi + 1
			while (oj <= others.Length())
				{
				sep := others[oj] - others[oi]
				if (sep >= 40)
					{
					score := (expW > 0) ? Abs(sep - expW) : Abs(sep - 200)
					if (score < bestScore)
						{
						bestScore := score
						lo := others[oi]
						hi := others[oj]
						}
					}
				oj++
				}
			oi++
			}
		if (lo >= 0)
			{
			LineBarL := FishBarLeft + lo
			LineBarW := hi - lo + 1
			LineBarAge := 0
			}
		else
			LineBarAge := LineBarAge + 1
		}
	else if (others.Length() = 1)
		{
		e := others[1]
		lsSide := ""
		ext := (LineBarW >= 40) ? LineBarW : 200
		if (LineBarW >= 40)
			{
			lsHL := e - LineBarW + 1
			lsHR := e + LineBarW - 1
			lsOkL := (lsHL >= -12)
			lsOkR := (lsHR <= CaptureW + 11)
			if (lsOkL and lsOkR)
				{
				if (LineBarAge <= 3)
					{
					lsPrevL := LineBarL - FishBarLeft
					lsSide := (Abs(lsHL - lsPrevL) <= Abs(e - lsPrevL)) ? "L" : "R"
					}
				else if (Abs(lsHL - fcx) <= 14 or lsHL <= 2)
					lsSide := "L"
				else if (Abs(lsHR - fcx) <= 14 or lsHR >= CaptureW - 3)
					lsSide := "R"
				}
			else if (lsOkL)
				lsSide := "L"
			else if (lsOkR)
				lsSide := "R"
			}
		if (lsSide = "")
			{
			spL := ColSpread(e - 120, e - 6, fcx)
			spR := ColSpread(e + 6, e + 120, fcx)
			if (spL > spR and spL > 0)
				lsSide := "L"
			else if (spR > 0)
				lsSide := "R"
			}
		if (lsSide = "L")
			{
			bl := e - ext + 1
			if (bl < 0)
				bl := 0
			LineBarL := FishBarLeft + bl
			LineBarW := e - bl + 1
			LineBarAge := 0
			}
		else if (lsSide = "R")
			{
			br := e + ext - 1
			if (br > CaptureW - 1)
				br := CaptureW - 1
			LineBarL := FishBarLeft + e
			LineBarW := br - e + 1
			LineBarAge := 0
			}
		else
			LineBarAge := LineBarAge + 1
		}
	else
		LineBarAge := LineBarAge + 1

	if (LineBarW < 1 or LineBarAge > 12)
		return false

	LineFound := true
	return true
}

LineColAvg(x, ByRef cr, ByRef cg, ByRef cb) {
	global pCaptureBits, CaptureW, CaptureH
	cr := 0
	cg := 0
	cb := 0
	if (x < 0 or x >= CaptureW)
		return false
	n := 0
	y := 0
	while (y < CaptureH)
		{
		px := NumGet(pCaptureBits + (y * CaptureW + x) * 4, 0, "UInt")
		cb += px & 0xFF
		cg += (px >> 8) & 0xFF
		cr += (px >> 16) & 0xFF
		n++
		y += 12
		}
	if (!n)
		return false
	cr /= n
	cg /= n
	cb /= n
	return true
}

LineGreenAt(x1, x2) {
	if (LineColAvg(x1, cr, cg, cb) and cg - ((cr > cb) ? cr : cb) > 30)
		return true
	if (LineColAvg(x2, cr, cg, cb) and cg - ((cr > cb) ? cr : cb) > 30)
		return true
	return false
}

LineBrownAt(x) {
	return (LineColAvg(x, cr, cg, cb) and cr > cg + 10 and cr > cb + 20)
}

VerdantBarScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, VgBarL, VgBarW, VgPrm, VgPrmReady
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 6)
		return false
	if (!VgPrmReady)
		{
		PcSetPrm(VgPrm, "0x3B8113", 0, 1, 0)
		VgPrmReady := true
		}
	vgLs := []
	vgRs := []
	for vgI, vgY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		vgP := pCaptureBits + vgY * CaptureW * 4
		vgA := PcFind(vgP, CaptureW, 4, VgPrm)
		if (vgA < 0)
			continue
		vgB := PcFind(vgP + (CaptureW - 1) * 4, CaptureW, -4, VgPrm)
		if (vgB < 0)
			continue
		vgB := CaptureW - 1 - vgB
		if (vgB - vgA + 1 >= CaptureW * 0.04 and vgB - vgA + 1 <= CaptureW * 0.85)
			{
			vgLs.Push(vgA)
			vgRs.Push(vgB)
			}
		}
	if (vgLs.Length() < 2)
		return false
	vgA := (vgLs.Length() = 3) ? MedianOf(vgLs) : ((vgLs[1] > vgLs[2]) ? vgLs[1] : vgLs[2])
	vgB := (vgRs.Length() = 3) ? MedianOf(vgRs) : ((vgRs[1] < vgRs[2]) ? vgRs[1] : vgRs[2])
	if (vgB - vgA + 1 < CaptureW * 0.04)
		return false
	vgO := Round(CaptureW * 0.005) + 1
	if (!LineBrownAt(vgA - vgO) and !LineBrownAt(vgB + vgO))
		return false
	VgBarL := FishBarLeft + vgA
	VgBarW := vgB - vgA + 1
	return true
}

VerdantFishX() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, FishColor, FishBarColorTolerance, LastFishX
	global VgPrmF, VgPrmFI
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 6)
		return -1
	vfL := ColorListParse(FishColor)
	if (vfL.n < 1)
		return -1
	vfMaxW := Round(CaptureW * 0.04)
	for vfI, vfY in [Floor(CaptureH * 0.50), Floor(CaptureH * 0.30), Floor(CaptureH * 0.70)]
		{
		vfP := pCaptureBits + vfY * CaptureW * 4
		vfBest := -1
		vfBestD := 999999
		Loop, % vfL.n
			{
			vfK := A_Index
			vfHex := Format("0x{:02X}{:02X}{:02X}", vfL.r[vfK], vfL.g[vfK], vfL.b[vfK])
			PcSetPrm(VgPrmF, vfHex, FishBarColorTolerance, 0, 0)
			PcSetPrm(VgPrmFI, vfHex, FishBarColorTolerance, 0, 1)
			vfN := 0
			vfX := 0
			while (vfX < CaptureW and vfN < 24)
				{
				vfS := PcFind(vfP + vfX * 4, CaptureW - vfX, 4, VgPrmF)
				if (vfS < 0)
					break
				vfS += vfX
				vfE := PcFind(vfP + (vfS + 1) * 4, CaptureW - vfS - 1, 4, VgPrmFI)
				vfE := (vfE < 0) ? CaptureW - 1 : vfS + vfE
				vfN++
				if (vfE - vfS + 1 >= 3 and vfE - vfS + 1 <= vfMaxW)
					{
					vfC := (vfS + vfE) / 2
					vfD := (LastFishX >= 0) ? Abs(FishBarLeft + vfC - LastFishX) : 0
					if (vfD < vfBestD)
						{
						vfBestD := vfD
						vfBest := vfC
						}
					}
				vfX := vfE + 1
				}
			}
		if (vfBest >= 0)
			{
			LastFishX := FishBarLeft + vfBest
			return LastFishX
			}
		}
	return -1
}

PinMarkerX(ByRef cx) {
	global pCaptureBits, CaptureW, CaptureH, CapExtra, WindowHeight
	global PnPrmM, PnPrmMI, PnPrmC, PnPrmCI, PnPrmReady
	cx := -1
	if (!pCaptureBits or CaptureW < 40)
		return false
	if (!PnPrmReady)
		{
		PcSetPrm(PnPrmM, "0xC580FC", 36, 0, 0)
		PcSetPrm(PnPrmMI, "0xC580FC", 36, 0, 1)
		PcSetPrm(PnPrmC, "0x5AF7F9", 45, 0, 0)
		PcSetPrm(PnPrmCI, "0x5AF7F9", 45, 0, 1)
		PnPrmReady := true
		}
	PinRowsM := [Round(WindowHeight * 0.030), Round(WindowHeight * 0.034), Round(WindowHeight * 0.026), Round(WindowHeight * 0.038), Round(WindowHeight * 0.042)]
	PinRowsC := [0 - Round(WindowHeight * 0.009), 0 - Round(WindowHeight * 0.006), 0 - Round(WindowHeight * 0.012)]
	for i, rr in [PinRowsM[1], PinRowsM[2], PinRowsM[3], PinRowsM[4], PinRowsM[5], PinRowsC[1], PinRowsC[2], PinRowsC[3]]
		{
		if (rr >= CaptureH + 20 + CapExtra or rr < -17)
			continue
		p := pCaptureBits + (rr * CaptureW * 4)
		if (i <= 5)
			{
			i0 := PcFind(p, CaptureW, 4, PnPrmM)
			if (i0 < 0)
				continue
			i1 := PcFind(p + (i0 + 1) * 4, CaptureW - i0 - 1, 4, PnPrmMI)
			}
		else
			{
			i0 := PcFind(p, CaptureW, 4, PnPrmC)
			if (i0 < 0)
				continue
			i1 := PcFind(p + (i0 + 1) * 4, CaptureW - i0 - 1, 4, PnPrmCI)
			}
		w := (i1 < 0) ? (CaptureW - i0) : (i1 + 1)
		if (w < 2 or w > 30)
			continue
		cx := i0 + (w / 2)
		return true
		}
	return false
}

LineHitsAhk(pBits, w, h, pHits) {
	rowBytes := w * 4
	rows := 0
	y := 0
	while (y < h)
		{
		p := pBits + (y * rowBytes)
		pe := p + rowBytes
		px := NumGet(p + 0, 0, "UInt")
		prev := (px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)
		p += 4, q := pHits + 4
		while (p < pe)
			px := NumGet(p + 0, 0, "UInt"), cur := (px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF), (cur - prev > 54 or prev - cur > 54) ? NumPut(NumGet(q + 0, 0, "UInt") + 1, q + 0, 0, "UInt") : 0, prev := cur, p += 4, q += 4
		rows++
		y += 3
		}
	return rows
}

LineHitsFn() {
	static pFn := "", Hex := "53565755415431C04531D24189D349C1E3024539C20F8D5B000000498BF2490FAFF34801CE0FB61E0FB67E0101FB0FB67E0201FBBF0100000039D77D310FB62CBE440FB664BE014401E5440FB664BE024401E54189EC4129DC790341F7DC4183FC367E0441FF04B989EBFFC7EBCBFFC04183C203EB9C415C5D5F5E5BC3"
	if (pFn != "")
		return pFn
	pFn := 0
	if (A_PtrSize != 8)
		return 0
	n := StrLen(Hex) // 2
	p := DllCall("VirtualAlloc", "Ptr", 0, "Ptr", n, "UInt", 0x3000, "UInt", 0x04, "Ptr")
	if (!p)
		return 0
	Loop, %n%
		NumPut("0x" . SubStr(Hex, 2 * A_Index - 1, 2), p + 0, A_Index - 1, "UChar")
	if (!DllCall("VirtualProtect", "Ptr", p, "Ptr", n, "UInt", 0x20, "UIntP", oldProt))
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	tw := 157, th := 23
	VarSetCapacity(tBits, tw * th * 4, 0)
	seed := 12345
	Loop, % tw * th
		{
		seed := Mod(seed * 1103515245 + 12345, 2147483648)
		v := (seed >> 8) & 0xFFFFFFFF
		if (Mod(A_Index, 7) < 3)
			v := v & 0x3F3F3F3F
		NumPut(v, tBits, (A_Index - 1) * 4, "UInt")
		}
	VarSetCapacity(hA, tw * 4, 0)
	VarSetCapacity(hB, tw * 4, 0)
	rA := LineHitsAhk(&tBits, tw, th, &hA)
	rB := DllCall(p, "Ptr", &tBits, "Int", tw, "Int", th, "Ptr", &hB, "Int")
	same := (rA = rB)
	anyHit := false
	Loop, %tw%
		{
		a := NumGet(hA, (A_Index - 1) * 4, "UInt")
		if (a != NumGet(hB, (A_Index - 1) * 4, "UInt"))
			same := false
		if (a)
			anyHit := true
		}
	if (!same or !anyHit)
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	pFn := p
	return pFn
}

PinionScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, BarScanRow
	global FishColor, FishBarColorTolerance, NoteColor, NoteColorTolerance
	global PinFishX, PinNoteX, PinFound
	PinFishX := -1
	PinNoteX := -1
	PinFound := false
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	rowOff := row * CaptureW * 4

	fb := ToBGR(ColMain(FishColor))
	fB := (fb >> 16) & 0xFF
	fG := (fb >> 8) & 0xFF
	fR := fb & 0xFF
	ftol := FishBarColorTolerance
	if (ftol < 4)
		ftol := 4

	nb := ToBGR(NoteColor)
	nB := (nb >> 16) & 0xFF
	nG := (nb >> 8) & 0xFF
	nR := nb & 0xFF
	ntol := NoteColorTolerance
	if (ntol < 4)
		ntol := 4

	bestW := 0
	fRunS := -1
	fRunE := -1
	nRunS := -1
	nRunE := -1
	x := 0
	while (x <= CaptureW)
		{
		isF := false
		isN := false
		if (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			isF := (Abs(b - fB) <= ftol and Abs(g - fG) <= ftol and Abs(r - fR) <= ftol)
			isN := (Abs(b - nB) <= ntol and Abs(g - nG) <= ntol and Abs(r - nR) <= ntol)
			}
		if (isF)
			{
			if (fRunS < 0)
				fRunS := x
			fRunE := x
			}
		else if (fRunS >= 0)
			{
			w := fRunE - fRunS + 1
			if (w >= 3 and w <= 25 and w > bestW)
				{
				bestW := w
				PinFishX := FishBarLeft + ((fRunS + fRunE) / 2)
				}
			fRunS := -1
			}
		if (isN)
			{
			if (nRunS < 0)
				nRunS := x
			nRunE := x
			}
		else if (nRunS >= 0)
			{
			w := nRunE - nRunS + 1
			if (w >= 2 and w <= 10 and PinNoteX < 0)
				PinNoteX := FishBarLeft + ((nRunS + nRunE) / 2)
			nRunS := -1
			}
		x++
		}
	PinFound := (PinFishX >= 0)
	return PinFound
}


; --- Noiseform zone gimmick -------------------------------------------------------------------

TotemMaybeRun:
if (!TotemAuto or !MacroRunning)
	return
if (TotemLastCheck and (A_TickCount - TotemLastCheck) < (TotemPollSec * 1000))
	return
TotemLastCheck := A_TickCount
if (WhLastCatchTick)
	{
	TotemSinceCatch := A_TickCount - WhLastCatchTick
	if (TotemSinceCatch >= 0 and TotemSinceCatch < 2000)
		sleep % 2000 - TotemSinceCatch
	}
gosub, TotemRunCycle
return

;====================================================================================================;

TotemRunCycle:
TotemDidPop := false
TotemPass := 0
TotemCyclePopped := ","
TotemCheckNo++
TotemLoop:
TotemPass++
if (TotemPass > 6 or !MacroRunning)
	goto TotemDone
if (!TotemStripInit())
	goto TotemDone
TotemPrevSig := ""
TotemSettleN := 0
TotemSettled := false
Loop, 8
	{
	if (!MacroRunning)
		goto TotemDone
	TotemSig := ""
	if (TotemCaptureStrip() and TotemReadState())
		TotemSig := TotemTime . "|" . TotemWeather . "|" . TotemEvents
	if (TotemSig != "" and TotemSig = TotemPrevSig)
		{
		TotemSettled := true
		break
		}
	TotemPrevSig := TotemSig
	TotemSettleN := TotemSettleN + 1
	sleep 250
	}
if (!TotemSettled)
	goto TotemDone
TotemSlotN := TotemSlotCount()
TotemTaken := {}
for TotemAsI, TotemAsNm in [TotemSel1, TotemSel2, TotemSel3]
	{
	if (!TotemIsEventName(TotemAsNm))
		continue
	TotemAsK := TotemSlotOfName(TotemAsNm)
	if (TotemAsK)
		{
		TotemAssumeSet(TotemAsNm, TotemAsK)
		TotemAssumeSrc[TotemAsNm] := "name"
		TotemTaken[TotemAsK] := TotemAsNm
		}
	}
TotemBindNear()
if (TotemLastPop != "")
	{
	if (TotemLastPop = "Sundial")
		TotemSeen := (TotemTime = TotemWantTime)
	else
		TotemSeen := TotemHas(TotemLastPop)
	if (!TotemSeen and TotemIsEventName(TotemLastPop))
		{
		TotemAsK := TotemNewUnknownSlot(TotemLastPopSigs)
		if (TotemAsK)
			{
			TotemAssumeSet(TotemLastPop, TotemAsK)
			TotemAssumeSrc[TotemLastPop] := "pop"
			TotemAssumeAt[TotemLastPop] := A_TickCount
			TotemTaken[TotemAsK] := TotemLastPop
			TotemBound[TotemLastPop] := 1
			TotemCool.Delete(TotemLastPop)
			TotemSeen := true
			}
		}
	if (!TotemSeen and !TotemOnCooldown(TotemLastPop))
		TotemCool[TotemLastPop] := A_TickCount + ((TotemLastPop = "Sundial") ? 90000 : 180000)
	if (TotemSeen or !TotemIsEventName(TotemLastPop) or A_TickCount > TotemLastPopUntil)
		TotemLastPop := ""
	}
TotemBindRest()
for TotemAsNm, TotemAsV in TotemCool.Clone()
	{
	if (TotemAsNm != "Sundial" and TotemHas(TotemAsNm))
		TotemCool.Delete(TotemAsNm)
	}
if (TotemLastPop != "")
	goto TotemDone
TotemNext := ""
TotemNextKey := ""
TotemFor := ""
for i, sel in [TotemSel1, TotemSel2, TotemSel3]
	{
	if (sel = "" or sel = "None")
		continue
	if (sel = "Day" or sel = "Night")
		tkey := TotemKeySundial
	else
		{
		tkv := "TotemKey" . sel
		tkey := %tkv%
		}
	if (tkey = "")
		continue
	if (TotemHas(sel))
		continue
	if (TotemGroupBusy(sel))
		continue
	if (TotemOnCooldown(sel))
		continue
	if (TotemWeatherConflict(sel))
		continue
	if (TotemIsWeatherState(sel) and TotemWeather = "Unknown")
		continue
	tneed := TotemNeedsTime(sel)
	if (tneed != "" and TotemTime = "")
		continue
	if (tneed != "" and TotemTime != "" and TotemTime != tneed)
		{
		if (TotemConflict(sel))
			continue
		if (TotemKeySundial = "" or TotemOnCooldown("Sundial"))
			continue
		TotemNext := "Sundial"
		TotemFor := sel
		TotemNextKey := TotemKeySundial
		TotemWantTime := tneed
		break
		}
	if (sel = "Day" or sel = "Night")
		continue
	TotemNext := sel
	TotemFor := sel
	TotemNextKey := tkey
	break
	}
if (TotemNext = "")
	goto TotemDone
if (InStr(TotemCyclePopped, "," . TotemNext . ","))
	goto TotemDone
tooltip, Current Task: Totem - %TotemNext%, %TooltipX%, %Tooltip7%, 7
send {%TotemNextKey%}
sleep 300
click
TotemDidPop := true
TotemCyclePopped .= TotemNext . ","
TotemLastPop := TotemNext
TotemLastPopSigs := TotemEvtSigs
TotemLastPopUntil := A_TickCount + 60000
if (TotemNext = "Sundial")
	WhEvent("totem", "Sundial Totem - changing the time to " . TotemWantTime
		. ((TotemFor = "Day" or TotemFor = "Night") ? "" : " for the " . TotemFor . " Totem"))
else
	WhEvent("totem", TotemNext . " Totem")
if (TotemNext = "Sundial")
	{
	TotemWaited := 0
	while (MacroRunning and TotemWaited < 40000)
		{
		sleep 1000
		TotemWaited := TotemWaited + 1000
		TotemWaitS := TotemWaited // 1000
		tooltip, Current Task: Totem - waiting for %TotemWantTime% (%TotemWaitS%s), %TooltipX%, %Tooltip7%, 7
		if (!TotemCaptureStrip())
			continue
		TotemReadState()
		if (TotemTime = TotemWantTime)
			break
		}
	}
else
	sleep %TotemActDelay%
if (!MacroRunning)
	goto TotemDone
goto TotemLoop

TotemDone:
if (TotemDidPop and RodSlotKey != "")
	{
	send {%RodSlotKey%}
	sleep 400
	}
return

;====================================================================================================;

TotemHasByName(nm) {
	global TotemWeather, TotemEvents, TotemTime
	if (nm = "Day" or nm = "Night")
		return (TotemTime = nm)
	if (nm = "Clearcast")
		return (TotemWeather = "Clear")
	if (nm = "Tempest")
		return (TotemWeather = "Rain")
	if (nm = "Windset")
		return (TotemWeather = "Windy")
	if (nm = "Smokescreen")
		return (TotemWeather = "Foggy")
	if (nm = "Shiny" or nm = "Sparkling")
		return (InStr(TotemEvents, "Shiny,") or InStr(TotemEvents, "Sparkling,")) ? true : false
	return InStr(TotemEvents, nm . ",") ? true : false
}

TotemHas(nm) {
	global TotemAssume
	if (TotemHasByName(nm))
		return true
	for aNm, aSig in TotemAssume
		{
		if (aNm = nm or ((nm = "Shiny" or nm = "Sparkling") and (aNm = "Shiny" or aNm = "Sparkling")))
			return true
		}
	return false
}

TotemIsEventName(nm) {
	return (nm = "Aurora" or nm = "Starfall" or nm = "Eclipse" or nm = "Shiny" or nm = "Sparkling" or nm = "Mutation")
}

TotemGroupOf(nm) {
	if (nm = "Shiny" or nm = "Sparkling" or nm = "Mutation")
		return "Shiny,Sparkling,Mutation"
	return ""
}

TotemGroupBusy(nm) {
	grp := TotemGroupOf(nm)
	if (grp = "")
		return false
	for i, other in StrSplit(grp, ",")
		{
		if (other = nm or ((nm = "Shiny" or nm = "Sparkling") and (other = "Shiny" or other = "Sparkling")))
			continue
		if (TotemHas(other))
			return true
		}
	return false
}

TotemOnCooldown(nm) {
	global TotemCool
	return (TotemCool.HasKey(nm) and A_TickCount < TotemCool[nm]) ? true : false
}

TotemSigDist(a, b) {
	pa := StrSplit(a, "/")
	pb := StrSplit(b, "/")
	if (pa.MaxIndex() < 4 or pb.MaxIndex() < 4)
		return 999999
	ga := pa[4]
	gb := pb[4]
	d := 0
	i := 0
	while (i < 144)
		{
		dv := SubStr(ga, i * 3 + 1, 3) - SubStr(gb, i * 3 + 1, 3)
		d := d + ((dv < 0) ? 0 - dv : dv)
		i++
		}
	d := d + Abs(pa[3] - pb[3]) * 8
	sa := pa[2] + 0
	sb := pb[2] + 0
	if (pa[1] >= 0 and pb[1] >= 0 and sa >= 20 and sb >= 20)
		{
		hd := Abs(pa[1] - pb[1])
		if (hd > 180)
			hd := 360 - hd
		d := d + hd * 20 + Abs(sa - sb) * 15
		}
	else if (sa < 20 and sb < 20)
		d := d + Abs(sa - sb) * 15
	else
		d := d + 2000
	return d
}

TotemSlotCount() {
	global TotemEvents
	if (TotemEvents = "")
		return 0
	return StrSplit(RTrim(TotemEvents, ","), ",").MaxIndex()
}

TotemSlotName(k) {
	global TotemEvents
	if (TotemEvents = "" or k < 1)
		return ""
	ns := StrSplit(RTrim(TotemEvents, ","), ",")
	return (k <= ns.MaxIndex()) ? ns[k] : ""
}

TotemSlotSig(k) {
	global TotemEvtSigs
	if (TotemEvtSigs = "" or k < 1)
		return ""
	ss := StrSplit(RTrim(TotemEvtSigs, ","), ",")
	return (k <= ss.MaxIndex()) ? ss[k] : ""
}

TotemSlotOfName(nm) {
	global TotemEvents
	if (TotemEvents = "")
		return 0
	for i, n in StrSplit(RTrim(TotemEvents, ","), ",")
		{
		if (n = nm or ((nm = "Shiny" or nm = "Sparkling") and (n = "Shiny" or n = "Sparkling")))
			return i
		}
	return 0
}

TotemSortByD(arr) {
	i := 2
	while (i <= arr.MaxIndex())
		{
		v := arr[i]
		j := i - 1
		while (j >= 1 and arr[j].d > v.d)
			{
			arr[j + 1] := arr[j]
			j--
			}
		arr[j + 1] := v
		i++
		}
	return arr
}

TotemBindNear() {
	global TotemAssume, TotemAssumeMiss, TotemTaken, TotemSlotN, TotemBound
	TotemBound := {}
	cand := []
	for nm, sig in TotemAssume
		{
		if (TotemHasByName(nm))
			continue
		k := 1
		while (k <= TotemSlotN)
			{
			if (!TotemTaken.HasKey(k) and TotemSlotName(k) = "?")
				{
				d := TotemSigDist(TotemSlotSig(k), sig)
				if (d <= 1900)
					cand.Push({d: d, nm: nm, k: k})
				}
			k++
			}
		}
	TotemSortByD(cand)
	for i, c in cand
		{
		if (TotemBound.HasKey(c.nm) or TotemTaken.HasKey(c.k))
			continue
		TotemAssumeSet(c.nm, c.k)
		TotemTaken[c.k] := c.nm
		TotemBound[c.nm] := 1
		}
	for nm, sig in TotemAssume
		{
		if (TotemHasByName(nm))
			{
			TotemAssumeMiss[nm] := 0
			TotemBound[nm] := 1
			}
		}
}

TotemBindRest() {
	global TotemAssume, TotemAssumeMiss, TotemAssumeSlot, TotemAssumeCnt, TotemAssumeSrc, TotemAssumeAt
	global TotemTaken, TotemSlotN, TotemCheckNo, TotemCool, TotemBound
	for nm, sig in TotemAssume.Clone()
		{
		if (TotemBound.HasKey(nm))
			continue
		k := TotemAssumeSlot[nm]
		if (k and !TotemTaken.HasKey(k) and TotemSlotN = TotemAssumeCnt[nm] and TotemSlotName(k) = "?" and TotemSigDist(TotemSlotSig(k), sig) <= 2800)
			{
			TotemAssumeSet(nm, k)
			TotemTaken[k] := nm
			continue
			}
		if (!TotemAssumeMiss[nm])
			TotemAssumeMiss[nm] := TotemCheckNo
		else if (TotemCheckNo > TotemAssumeMiss[nm])
			{
			if (TotemAssumeSrc[nm] = "pop" and A_TickCount - TotemAssumeAt[nm] < 120000)
				TotemCool[nm] := A_TickCount + 180000
			TotemAssume.Delete(nm)
			TotemAssumeMiss.Delete(nm)
			TotemAssumeSlot.Delete(nm)
			TotemAssumeCnt.Delete(nm)
			TotemAssumeSrc.Delete(nm)
			TotemAssumeAt.Delete(nm)
			}
		}
}

TotemNewUnknownSlot(oldSigs) {
	global TotemTaken, TotemSlotN
	os := (oldSigs = "") ? [] : StrSplit(RTrim(oldSigs, ","), ",")
	pairs := []
	for j, o in os
		{
		k := 1
		while (k <= TotemSlotN)
			{
			d := TotemSigDist(TotemSlotSig(k), o)
			if (d <= 1900)
				pairs.Push({d: d, j: j, k: k})
			k++
			}
		}
	TotemSortByD(pairs)
	usedJ := {}
	usedK := {}
	for i, p in pairs
		{
		if (usedJ.HasKey(p.j) or usedK.HasKey(p.k))
			continue
		usedJ[p.j] := 1
		usedK[p.k] := 1
		}
	k := 1
	while (k <= TotemSlotN)
		{
		if (TotemSlotName(k) = "?" and !usedK.HasKey(k) and !TotemTaken.HasKey(k))
			{
			if (k <= os.MaxIndex() and !usedJ.HasKey(k) and TotemSigDist(TotemSlotSig(k), os[k]) <= 2800)
				{
				k++
				continue
				}
			return k
			}
		k++
		}
	return 0
}

TotemAssumeSet(nm, k) {
	global TotemAssume, TotemAssumeMiss, TotemAssumeSlot, TotemAssumeCnt
	TotemAssume[nm] := TotemSlotSig(k)
	TotemAssumeMiss[nm] := 0
	TotemAssumeSlot[nm] := k
	TotemAssumeCnt[nm] := TotemSlotCount()
}

TotemCoolText() {
	global TotemCool
	txt := ""
	for nm, until in TotemCool
		{
		left := until - A_TickCount
		if (left <= 0)
			continue
		secs := left // 1000
		txt .= (txt = "" ? "" : "     ") . nm . ((nm = "Sundial") ? ": time unchanged (" : ": no effect (") . (secs // 60) . ":" . SubStr("0" . Mod(secs, 60), -1) . ")"
		}
	return txt
}

TotemAssumeText() {
	global TotemAssume
	txt := ""
	for nm, sig in TotemAssume
		{
		if (!TotemHasByName(nm))
			txt .= (txt = "" ? "" : ", ") . nm
		}
	return txt
}

TotemNeedsTime(nm) {
	if (nm = "Day" or nm = "Night")
		return nm
	if (nm = "Aurora" or nm = "Starfall")
		return "Night"
	if (nm = "Eclipse")
		return "Day"
	return ""
}

TotemIsWeather(nm) {
	return (nm = "Tempest" or nm = "Windset" or nm = "Smokescreen")
}

TotemConflict(nm) {
	global TotemSel1, TotemSel2, TotemSel3
	b := TotemNeedsTime(nm)
	if (b = "")
		return false
	for i, sel in [TotemSel1, TotemSel2, TotemSel3]
		{
		a := TotemNeedsTime(sel)
		if (a != "")
			return (a != b)
		}
	return false
}

TotemIsWeatherState(nm) {
	return (nm = "Clearcast" or nm = "Tempest" or nm = "Windset" or nm = "Smokescreen")
}

TotemWeatherConflict(nm) {
	global TotemSel1, TotemSel2, TotemSel3
	if (!TotemIsWeatherState(nm))
		return false
	for i, sel in [TotemSel1, TotemSel2, TotemSel3]
		{
		if (TotemIsWeatherState(sel))
			return (sel != nm)
		}
	return false
}

TotemPickClash(a, b, hard := false) {
	if (a = "" or b = "" or a = "None" or b = "None")
		return false
	if (a = b)
		return true
	ta := TotemNeedsTime(a)
	tb := TotemNeedsTime(b)
	if (ta != "" and tb != "")
		return (ta != tb or (!hard and (a = ta or b = tb)))
	if (TotemIsWeatherState(a) and TotemIsWeatherState(b))
		return true
	ga := TotemGroupOf(a)
	return (ga != "" and ga = TotemGroupOf(b))
}

TotemTimeCovered(v, w1, w2) {
	if (v != "Day" and v != "Night")
		return false
	return ((w1 != v and TotemNeedsTime(w1) = v) or (w2 != v and TotemNeedsTime(w2) = v))
}

TotemSelSanitize() {
	global TotemSel1, TotemSel2, TotemSel3
	if (TotemSel1 = "")
		TotemSel1 := "None"
	if (TotemSel2 = "")
		TotemSel2 := "None"
	if (TotemSel3 = "")
		TotemSel3 := "None"
	if (TotemPickClash(TotemSel1, TotemSel2, true))
		TotemSel2 := "None"
	if (TotemPickClash(TotemSel1, TotemSel3, true) or TotemPickClash(TotemSel2, TotemSel3, true))
		TotemSel3 := "None"
	if (TotemTimeCovered(TotemSel1, TotemSel2, TotemSel3))
		TotemSel1 := "None"
	if (TotemTimeCovered(TotemSel2, TotemSel1, TotemSel3))
		TotemSel2 := "None"
	if (TotemTimeCovered(TotemSel3, TotemSel1, TotemSel2))
		TotemSel3 := "None"
	if (TotemPickClash(TotemSel1, TotemSel2))
		TotemSel2 := "None"
	if (TotemPickClash(TotemSel1, TotemSel3) or TotemPickClash(TotemSel2, TotemSel3))
		TotemSel3 := "None"
}

TotemListsRefresh() {
	global TotemSel1, TotemSel2, TotemSel3, TotemLblH
	if (!IsObject(TotemLblH))
		return
	tlSel := [TotemSel1, TotemSel2, TotemSel3]
	for tlK, tlCur in tlSel
		{
		tlList := ""
		tlPos := 1
		tlN := 0
		for tlI, tlOpt in StrSplit("None|Day|Night|Clearcast|Aurora|Starfall|Eclipse|Tempest|Windset|Smokescreen|Shiny|Sparkling|Mutation", "|")
			{
			tlBad := false
			for tlJ, tlOther in tlSel
				{
				if (tlJ != tlK and TotemPickClash(tlOpt, tlOther))
					tlBad := true
				}
			if (tlBad)
				continue
			tlN++
			tlList .= "|" . tlOpt
			if (tlOpt = tlCur)
				tlPos := tlN
			}
		GuiControl, 1:, TotemSel%tlK%, %tlList%
		GuiControl, 1:Choose, TotemSel%tlK%, %tlPos%
		}
}

WhEsc(t) {
	t := StrReplace(t, "\", "\\")
	t := StrReplace(t, """", "\""")
	t := StrReplace(t, "`r", "")
	t := StrReplace(t, "`n", "\n")
	t := StrReplace(t, "`t", " ")
	return t
}

WhField(nm, val, inline := true) {
	return "{""name"":""" . WhEsc(nm) . """,""value"":""" . WhEsc(val) . """,""inline"":" . (inline ? "true" : "false") . "}"
}

WhStamp() {
	ts := A_NowUTC
	FormatTime, d, %ts%, yyyy-MM-dd
	FormatTime, t, %ts%, HH:mm:ss
	return d . "T" . t . ".000Z"
}

WhBuildJson(title, desc, color, fieldsJson, footer, img := "") {
	j := "{""username"":""DeepFish"",""embeds"":[{"
	j .= """title"":""" . WhEsc(title) . ""","
	if (desc != "")
		j .= """description"":""" . WhEsc(desc) . ""","
	j .= """color"":" . color . ","
	if (fieldsJson != "")
		j .= """fields"":[" . fieldsJson . "],"
	if (img != "")
		j .= """image"":{""url"":""attachment://" . img . """},"
	j .= """footer"":{""text"":""" . WhEsc(footer) . """},"
	j .= """timestamp"":""" . WhStamp() . """"
	j .= "}]}"
	return j
}

WhPost(json) {
	global WebhookURL
	if (WebhookURL = "" or InStr(WebhookURL, "discord") = 0)
		return false
	try
		{
		req := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		req.SetTimeouts(4000, 4000, 4000, 6000)
		req.Open("POST", WebhookURL, false)
		req.SetRequestHeader("Content-Type", "application/json; charset=utf-8")
		req.Send(json)
		}
	catch e
		return false
	return true
}

WhTick:
if (!WebhookOn or WebhookURL = "" or !MacroRunning)
	return
if (WebhookSummaryMin >= 1 and (A_TickCount - WhLastSummary) >= (WebhookSummaryMin * 60000))
	{
	WhLastSummary := A_TickCount
	WhEvent("summary")
	}
if (WebhookOnAlert and !WhStalled and WebhookStallMin >= 1)
	{
	WhRef := WhLastCatchTick ? WhLastCatchTick : WhStartTick
	if (WhRef and (A_TickCount - WhRef) >= (WebhookStallMin * 60000))
		{
		WhStalled := true
		WhEvent("stall")
		}
	}
return

;====================================================================================================;

WhSendShot(json, fallback := "") {
	global WebhookURL
	if (WebhookURL = "")
		return false
	cu := A_WinDir . "\System32\curl.exe"
	if (!FileExist(cu))
		return WhSendAsync(fallback != "" ? fallback : json)
	stamp := A_TickCount
	jf := A_Temp . "\deepfish_wh_" . stamp . ".json"
	pf := A_Temp . "\deepfish_shot_" . stamp . ".jpg"
	sf := A_Temp . "\deepfish_shot_" . stamp . ".ps1"
	FileDelete, %jf%
	FileAppend, % json, %jf%, UTF-8-RAW
	if (!FileExist(jf))
		return false
	sw := A_ScreenWidth
	sh := A_ScreenHeight
	tw := sw // 2
	if (tw > 1280)
		tw := 1280
	if (tw < 640)
		tw := 640
	th := Round(sh * tw / sw)
	ps := "Add-Type -AssemblyName System.Drawing`n"
	ps .= "$ErrorActionPreference='SilentlyContinue'`n"
	ps .= "$W=" . sw . "; $H=" . sh . "; $TW=" . tw . "; $TH=" . th . "`n"
	ps .= "$J='" . jf . "'; $P='" . pf . "'; $S='" . sf . "'`n"
	ps .= "$C='" . cu . "'; $U='" . WebhookURL . "'`n"
	ps .= "$b=New-Object System.Drawing.Bitmap $W,$H`n"
	ps .= "$g=[System.Drawing.Graphics]::FromImage($b)`n"
	ps .= "$g.CopyFromScreen(0,0,0,0,$b.Size)`n"
	ps .= "$t=New-Object System.Drawing.Bitmap $TW,$TH`n"
	ps .= "$g2=[System.Drawing.Graphics]::FromImage($t)`n"
	ps .= "$g2.InterpolationMode='HighQualityBicubic'`n"
	ps .= "$g2.DrawImage($b,0,0,$TW,$TH)`n"
	ps .= "$enc=[System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }`n"
	ps .= "$ep=New-Object System.Drawing.Imaging.EncoderParameters 1`n"
	ps .= "$ep.Param[0]=New-Object System.Drawing.Imaging.EncoderParameter -ArgumentList ([System.Drawing.Imaging.Encoder]::Quality), ([long]70)`n"
	ps .= "$t.Save($P,$enc,$ep)`n"
	ps .= "$g.Dispose(); $g2.Dispose(); $b.Dispose(); $t.Dispose()`n"
	ps .= "$ca=@('-s','-m','30','-F',""payload_json=<$J"",'-F',""files[0]=@$P;filename=shot.jpg"",$U)`n"
	ps .= "& $C @ca`n"
	ps .= "Remove-Item $J,$P,$S -Force -ErrorAction SilentlyContinue`n"
	FileDelete, %sf%
	FileAppend, % ps, %sf%, UTF-8-RAW
	if (!FileExist(sf))
		{
		FileDelete, %jf%
		return false
		}
	Run, powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%sf%", , Hide
	return true
}

WhSendAsync(json) {
	global WebhookURL
	if (WebhookURL = "")
		return false
	tf := A_Temp . "\deepfish_wh_" . A_TickCount . ".json"
	FileDelete, %tf%
	FileAppend, % json, %tf%, UTF-8-RAW
	if (!FileExist(tf))
		return false
	cu := A_WinDir . "\System32\curl.exe"
	if (FileExist(cu))
		{
		cmd := A_ComSpec . " /c """"" . cu . """ -s -m 15 -H ""Content-Type: application/json"" --data-binary @""" . tf . """ """ . WebhookURL . """ & del """ . tf . """"""
		Run, %cmd%, , Hide
		return true
		}
	WhPost(json)
	FileDelete, %tf%
	return true
}

WhRuntimeText() {
	global WhStartTick
	if (!WhStartTick)
		return "0h 0m"
	ms := A_TickCount - WhStartTick
	tsec := ms // 1000
	th := tsec // 3600
	tm := Mod(tsec, 3600) // 60
	return th . "h " . tm . "m"
}

WhCommonFields() {
	global WhCatches, WhStartTick, ActiveProfile
	global TotemAuto, TotemTime, TotemWeather
	ms := WhStartTick ? (A_TickCount - WhStartTick) : 0
	hrs := (ms > 0) ? (ms / 3600000.0) : 0
	rate := (hrs > 0.01) ? Round(WhCatches / hrs) : 0
	f := WhField("Runtime", WhRuntimeText(), true)
	f .= "," . WhField("Fish", WhCatches . "", true)
	f .= "," . WhField("Per hour", rate . "", true)
	f .= "," . WhField("Profile", ActiveProfile, true)
	if (TotemAuto)
		{
		st := (TotemTime = "" ? "?" : TotemTime)
		st .= " / " . (TotemWeather = "" ? "?" : TotemWeather)
		f .= "," . WhField("Server", st, true)
		}
	return f
}

WhEvent(kind, detail := "") {
	global WebhookOn, WebhookURL, WebhookOnAlert, WebhookShot, ActiveProfile
	if (!WebhookOn or WebhookURL = "")
		return
	if (kind = "start")
		j := WhBuildJson("Macro started", "", 3066993, WhCommonFields(), "DeepFish")
	else if (kind = "stop")
		{
		if (!WebhookOnAlert)
			return
		j := WhBuildJson("Macro stopped", "The macro is no longer running.", 15158332, WhCommonFields(), "DeepFish")
		}
	else if (kind = "stall")
		{
		if (!WebhookOnAlert)
			return
		j := WhBuildJson("No fish caught recently", "The macro is running but has not landed a fish for a while.", 15844367, WhCommonFields(), "DeepFish")
		if (WebhookShot)
			{
			cf := WhCommonFields()
			WhSendShot(WhBuildJson("No fish caught recently", "The macro is running but has not landed a fish for a while.", 15844367, cf, "DeepFish", "shot.jpg"), j)
			return
			}
		}
	else if (kind = "summary")
		{
		j := WhBuildJson("Status report", "", 3447003, WhCommonFields(), "DeepFish")
		if (WebhookShot)
			{
			cf := WhCommonFields()
			WhSendShot(WhBuildJson("Status report", "", 3447003, cf, "DeepFish", "shot.jpg"), j)
			return
			}
		}
	else if (kind = "catch")
		j := WhBuildJson("Fish caught", "", 10181046, WhCommonFields(), "DeepFish")
	else if (kind = "totem")
		j := WhBuildJson("Totem used", detail, 15105570, WhCommonFields(), "DeepFish")
	else if (kind = "aquarium")
		j := WhBuildJson("Aquarium", detail, 1752220, WhCommonFields(), "DeepFish")
	else if (kind = "keeper")
		j := WhBuildJson("Keeperbound recharge", detail, 11342935, WhCommonFields(), "DeepFish")
	else
		return
	WhSendAsync(j)
}

TotemReadState() {
	global TotemTime, TotemWeather, TotemEvents, TotemDbg, TotemEvtSigs
	kOk := TotemReadStateAt(0)
	if (kOk and TotemTime != "")
		return true
	if (!kOk)
		return false
	kWeather := TotemWeather
	kEvents := TotemEvents
	kSigs := TotemEvtSigs
	kDbg := TotemDbg
	kTime := ""
	for kI, kThr in [215, 190]
		{
		if (TotemReadStateAt(kThr))
			{
			kOk := true
			if (TotemTime != "")
				{
				kTime := TotemTime
				break
				}
			}
		}
	TotemTime := kTime
	TotemWeather := kWeather
	TotemEvents := kEvents
	TotemEvtSigs := kSigs
	TotemDbg := kDbg
	return kOk
}

TotemReadStateAt(thrOverride := 0) {
	global pTotemBits, TotemW, TotemH
	global TotemTime, TotemWeather, TotemEvents, TotemDbg, TotemEvtSigs
	TotemTime := ""
	TotemWeather := ""
	TotemEvents := ""
	TotemEvtSigs := ""
	TotemDbg := ""
	if (!pTotemBits or TotemW < 24 or TotemH < 12)
		return false
	TotemSoftInit()
	TotemEvtInit()
	hmx := []
	hi := 0
	while (hi < 256)
		{
		hmx[hi] := 0
		hi++
		}
	tbBw := Round(TotemH * 0.5)
	if (tbBw < 4)
		tbBw := 4
	tbN := (TotemW + tbBw - 1) // tbBw
	hb := []
	hi := 0
	while (hi < tbN * 256)
		{
		hb[hi] := 0
		hi++
		}
	tot := TotemW * TotemH
	ty := 0
	while (ty < TotemH)
		{
		roff := ty * TotemW * 4
		boff := 0
		nxt := tbBw
		tx := 0
		while (tx < TotemW)
			{
			if (tx >= nxt)
				{
				boff := boff + 256
				nxt := nxt + tbBw
				}
			pv := NumGet(pTotemBits + 0, roff + (tx*4), "UInt")
			qb := pv & 0xFF
			qg := (pv >> 8) & 0xFF
			qr := (pv >> 16) & 0xFF
			pl := (qr + qg + qb) // 3
			hb[boff + pl] := hb[boff + pl] + 1
			qmx := (qr > qg) ? qr : qg
			if (qb > qmx)
				qmx := qb
			hmx[qmx] := hmx[qmx] + 1
			tx++
			}
		ty++
		}
	need50 := tot // 2
	need97 := (tot * 97) // 100
	acc := 0
	p97 := -1
	hi := 0
	while (hi < 256)
		{
		bi := 0
		while (bi < tbN)
			{
			acc := acc + hb[bi * 256 + hi]
			bi++
			}
		if (acc >= need97)
			{
			p97 := hi
			break
			}
		hi++
		}
	if (p97 < 0)
		p97 := 255
	thrBase := p97
	if (thrBase > 215)
		thrBase := 215
	thrBlk := []
	bi := 0
	while (bi < tbN)
		{
		if (thrOverride > 0)
			{
			thrBlk[bi] := thrOverride
			bi++
			continue
			}
		ba := (bi < 2) ? 0 : bi - 2
		bb := (bi + 2 > tbN - 1) ? tbN - 1 : bi + 2
		ltot := 0
		bj := ba
		while (bj <= bb)
			{
			ltot := ltot + ((bj < tbN - 1) ? tbBw : (TotemW - bj * tbBw)) * TotemH
			bj++
			}
		lneed := ltot // 2
		lacc := 0
		p50l := 255
		hi := 0
		while (hi < 256)
			{
			bj := ba
			while (bj <= bb)
				{
				lacc := lacc + hb[bj * 256 + hi]
				bj++
				}
			if (lacc >= lneed)
				{
				p50l := hi
				break
				}
			hi++
			}
		thr := thrBase
		if (thr < p50l + 40)
			thr := p50l + 40
		if (thr < 150)
			thr := 150
		if (thr > 250)
			thr := 250
		thrBlk[bi] := thr
		bi++
		}
	acc := 0
	p50mx := 255
	hi := 0
	while (hi < 256)
		{
		acc := acc + hmx[hi]
		if (acc >= need50)
			{
			p50mx := hi
			break
			}
		hi++
		}
	colUp := p50mx + 40
	VarSetCapacity(tsMask, tot, 0)
	tsGap := Round(TotemH * 0.075)
	if (tsGap < 2)
		tsGap := 2
	tsMinW := Round(TotemH * 0.2)
	if (tsMinW < 6)
		tsMinW := 6
	tsTrim := Round(TotemH * 0.08)
	if (tsTrim < 2)
		tsTrim := 2
	cnt := []
	ctop := []
	cbot := []
	tx := 0
	while (tx < TotemW)
		{
		cnt[tx] := 0
		ctop[tx] := 9999
		cbot[tx] := -1
		tx++
		}
	ty := 0
	while (ty < TotemH)
		{
		roff := ty * TotemW * 4
		bi := 0
		thr := thrBlk[0]
		nxt := tbBw
		tx := 0
		while (tx < TotemW)
			{
			if (tx >= nxt)
				{
				bi := bi + 1
				thr := thrBlk[bi]
				nxt := nxt + tbBw
				}
			pv := NumGet(pTotemBits + 0, roff + (tx*4), "UInt")
			qb := pv & 0xFF
			qg := (pv >> 8) & 0xFF
			qr := (pv >> 16) & 0xFF
			pl := (qr + qg + qb) // 3
			qmx := (qr > qg) ? qr : qg
			if (qb > qmx)
				qmx := qb
			qmn := (qr < qg) ? qr : qg
			if (qb < qmn)
				qmn := qb
			qs := (qmx > 0) ? ((qmx - qmn) * 100) // qmx : 0
			if (pl >= thr or (qs >= 40 and qmx >= 160 and qmx >= colUp))
				{
				NumPut(1, tsMask, ty * TotemW + tx, "UChar")
				cnt[tx] := cnt[tx] + 1
				if (ty < ctop[tx])
					ctop[tx] := ty
				if (ty > cbot[tx])
					cbot[tx] := ty
				}
			tx++
			}
		ty++
		}
	rs := []
	re := []
	nr := 0
	st := -1
	tx := 0
	while (tx < TotemW)
		{
		if (cnt[tx] >= 2)
			{
			if (st < 0)
				st := tx
			}
		else if (st >= 0)
			{
			nr++
			rs[nr] := st
			re[nr] := tx - 1
			st := -1
			}
		tx++
		}
	if (st >= 0)
		{
		nr++
		rs[nr] := st
		re[nr] := TotemW - 1
		}
	ms := []
	me := []
	nm := 0
	ri := 1
	while (ri <= nr)
		{
		if (nm > 0 and (rs[ri] - me[nm] - 1) <= tsGap)
			me[nm] := re[ri]
		else
			{
			nm++
			ms[nm] := rs[ri]
			me[nm] := re[ri]
			}
		ri++
		}
	keepS := []
	keepE := []
	nk := 0
	mi := 1
	while (mi <= nm)
		{
		if ((me[mi] - ms[mi] + 1) >= tsMinW)
			{
			nk++
			keepS[nk] := ms[mi]
			keepE[nk] := me[mi]
			}
		mi++
		}
	tsA := []
	tsB := []
	tsY0 := []
	tsY1 := []
	tsN := 0
	ki := 1
	while (ki <= nk)
		{
		a := keepS[ki]
		b := keepE[ki]
		gS := -1
		gE := -1
		gN := 0
		bS := -1
		bE := -1
		bN := -1
		ty := 0
		while (ty < TotemH)
			{
			rn := 0
			roff := ty * TotemW
			tx := a
			while (tx <= b)
				{
				rn := rn + NumGet(tsMask, roff + tx, "UChar")
				tx++
				}
			if (rn > 0)
				{
				if (gS >= 0 and ty - gE - 1 > tsTrim)
					{
					if (gN > bN)
						{
						bS := gS
						bE := gE
						bN := gN
						}
					gS := -1
					}
				if (gS < 0)
					{
					gS := ty
					gN := 0
					}
				gE := ty
				gN := gN + rn
				}
			ty++
			}
		if (gS >= 0 and gN > bN)
			{
			bS := gS
			bE := gE
			bN := gN
			}
		if (bS >= 0 and (bE - bS + 1) >= TotemH * 0.35)
			{
			tsN++
			tsA[tsN] := a
			tsB[tsN] := b
			tsY0[tsN] := bS
			tsY1[tsN] := bE
			}
		ki++
		}
	if (tsN < 3)
		return false
	tsHS := tsY1[tsN] - tsY0[tsN] + 1
	tsHT := tsY1[tsN - 1] - tsY0[tsN - 1] + 1
	tsHW := tsY1[tsN - 2] - tsY0[tsN - 2] + 1
	tsArS := (tsB[tsN] - tsA[tsN] + 1) / tsHS
	tsArT := (tsB[tsN - 1] - tsA[tsN - 1] + 1) / tsHT
	tsArW := (tsB[tsN - 2] - tsA[tsN - 2] + 1) / tsHW
	tsHx := (tsHS > tsHT) ? tsHS : tsHT
	if (tsHW > tsHx)
		tsHx := tsHW
	tsHn := (tsHS < tsHT) ? tsHS : tsHT
	if (tsHW < tsHn)
		tsHn := tsHW
	if (tsArS < 0.75 or tsArS > 1.45 or tsArT < 0.5 or tsArT > 1.15 or tsArW < 0.8 or tsArW > 1.9 or tsHx > 2 * tsHn)
		return false
	if (TotemSoftDesc(tsA[tsN - 1], tsB[tsN - 1], tsY0[tsN - 1], tsY1[tsN - 1], tsG, tsAr))
		{
		tsNm := TotemSoftBest(tsG, tsAr, ",Day,Night,", tsD, tsNx)
		TotemSoftBest(tsG, tsAr, ",Clear,Foggy,Windy,Rain,Stormy,", tsWD, tsWN)
		TotemDbg .= tsNm . "(" . tsD . "/" . tsNx . ") "
		if (tsWD <= tsD)
			return false
		if (tsD <= 4000 and tsNx - tsD >= 300)
			TotemTime := tsNm
		}
	TotemWeather := "Unknown"
	if (TotemSoftDesc(tsA[tsN - 2], tsB[tsN - 2], tsY0[tsN - 2], tsY1[tsN - 2], tsG, tsAr))
		{
		tsNm := TotemSoftBest(tsG, tsAr, ",Clear,Foggy,Windy,Rain,Stormy,", tsD, tsNx)
		TotemSoftBest(tsG, tsAr, ",Day,Night,", tsWD, tsWN)
		TotemDbg .= tsNm . "(" . tsD . "/" . tsNx . ") "
		if (tsD < tsWD and tsD <= 2800 and tsNx - tsD >= 300)
			TotemWeather := tsNm
		}
	p4 := (tsA[tsN] + tsB[tsN]) - (tsA[tsN - 2] + tsB[tsN - 2])
	ih := tsY1[tsN - 1] - tsY0[tsN - 1] + 1
	ym := Round(TotemH * 0.1)
	if (ym < 1)
		ym := 1
	if (240 * TotemH <= 100 * p4 and 100 * p4 <= 380 * TotemH)
		{
		half := p4 // 8
		ya := (tsY0[tsN - 1] < tsY0[tsN - 2]) ? tsY0[tsN - 1] : tsY0[tsN - 2]
		ya := ya - ym
		if (ya < 0)
			ya := 0
		yb := (tsY1[tsN - 1] > tsY1[tsN - 2]) ? tsY1[tsN - 1] : tsY1[tsN - 2]
		yb := yb + ym
		if (yb > TotemH - 1)
			yb := TotemH - 1
		k := 1
		Loop
			{
			q := (tsA[tsN - 2] + tsB[tsN - 2]) * 2 - k * p4
			cx := (q + 2) // 4
			x0 := cx - half
			x1 := cx + half
			if (x0 < 0)
				break
			sl := TotemSlotRead(x0, x1, ya, yb, ih, tsGap, 60)
			if (sl.st != "icon")
				{
				TotemDbg .= "slot" . k . ":" . sl.st . " "
				break
				}
			eNm := TotemEvtBest(sl.g, sl.ar, sl.hue, sl.sat, eD, eNx)
			TotemDbg .= eNm . "(" . Round(eD) . "/" . Round(eNx) . ") "
			sg := ""
			gi := 0
			while (gi < 144)
				{
				gv := sl.g[gi]
				if (gv > 999)
					gv := 999
				sg .= SubStr("00" . gv, -2)
				gi++
				}
			TotemEvtSigs .= sl.hue . "/" . sl.sat . "/" . sl.ar . "/" . sg . ","
			if (eD <= 2800 and eNx - eD >= 500)
				TotemEvents .= eNm . ","
			else
				TotemEvents .= "?,"
			k++
			}
		}
	return true
}

TotemSoftInit() {
	global TotemSoft
	if (TotemSoft.MaxIndex() >= 14)
		return
	TotemSoft := []
	TotemSoft.Push({n: "Day", g: "342009070625510605050706131135080514310504271704041373140313140403613102010105126588867622030000000000547927104578050000233700813215120679152237233700792308091481142236000000477012145377030000000000055686877620020000000467060005070000572600000025000009260000181000000000000013430000000000", a: 100})
	TotemSoft.Push({n: "Night", g: "000000000014313842383210000000174255484648656430000133563610000039542000033653110000001756120000236026000000014841000000356615000000036331000000346615000000056230000000266222000000025336000000054649030000002652050000000546482103000046501500000003305352332838656225000000000116273236363013", a: 73})
	TotemSoft.Push({n: "Windy", g: "242216161816113313080706232116121212444753110401181819181312280434290500161820181814091042220100446565656465656553010000162020191919181805000000416363636363636363571400000000000000000000005000345151515050200000004600081310090812500000184100000000002212470000110500000000001033120000000000", a: 121})
	TotemSoft.Push({n: "Rain", g: "120703160015040216000000332509480137200747000000274202531031360452090000105407373011520339280000004527155000461916500000003040045409303406530800001454024321164900462100000248192144024912244300000028390254082734055407000013520242211549004521000003531027370352073234000000331708430034171041", a: 160})
	TotemSoft.Push({n: "Foggy", g: "161413110846602100040602161412115865506836030300140934715102060866110000063070220400010140592000006813050401000008297011007303030302000000003036004824000203000000003435001170322627272525307109000009374441424343400900000007464847474808300000000000151414161600000000000000320060626363150000", a: 105})
	TotemSoft.Push({n: "Clear", g: "191501010100010000000000305408043551462501000000033752102722245537010000010251520500001057130000012566694000000043230000225738245723000034451000512400001757210013425711561100000018581900003431512200000000315704003034315621090707105942013219012850535353525359390100000000000000000002422100", a: 114})
	TotemSoft.Push({n: "Stormy", g: "030202010214160101030201030202105751496323020201030534621101000357060000034657170301010134330000255603000002030219565003562800000357693700002637503300001785861600000347185705005084420000002433001856578386796850504601000000256285670400000000000000013265130000000000000000015210000000000000", a: 110})
	TotemSoft.Push({n: "Stormy", g: "050504030458754801000202040403127344305165000000040555791202000036350000025349010202020006791100027301000100030200446724185700020047614300000070027400010467651700000067005935023170480701002556010142647366635356574600060200050767520000000000050401001657000000000000020404023806000000000000", a: 110})
	TotemSoft.Push({n: "Rain", g: "210501150013040115000000562307490037190847000000474000521030340452090000175306342910520239270000004424144900451916500000002940015408293305520900001354014220154900462100000149182144024912234300000029380254072733055507000013520143201448004620000002541027380250063235000000321807430033171041", a: 153})
	TotemSoft.Push({n: "Night", g: "000000000005173138383523000000083750494240475850000014463314030020504911023254250000000752481000205340030000002254210000325926000000003150060000336026000000003150060000255637010000002552130000054156180000001155390400000530481905000028554407000000174851412927415846000000000210182833343322", a: 68})
	TotemSoft.Push({n: "Day", g: "000000000044520000000000262300000027330000012723445303001017170900086340000206507570707250100301000557681703012073540100051786300000000023760315031482350000000131730309000240743915134282410000020701296575766329031003566103000002020000096950100800000040480000000909000000000030370000000000", a: 75})
	TotemSoft.Push({n: "Foggy", g: "000100010645533502000000000001116051425552030000000135622900000147350000004548150100000019663702136202000000000004194841146201000000000000000961006017000000000000001857002562393635353636376028000011323435343434341700000028666667676739361100000000170723232322140000000000351445454545290000", a: 100})
	TotemSoft.Push({n: "Clear", g: "102900000000000000000000135920002652523708000000001858191922173854060000000033641900000143330000002059635906000022450000135936164745020011622502373600000347440202285336402900000003464302001256314700000000065829001355115943272424245063171330000933383838383840581700000000000000000000173700", a: 114})
	TotemSoft.Push({n: "Windy", g: "010101000000001342120000010100000000135743560500000000000000323701471600051515151515141417551200176464646564646463480000062322212121212121080300155454545454545354535724000000000000000000001553166363636363602800001252000000000000235500005433000000003439395000002302000000000329300800000000", a: 116})
}

TotemSoftDesc(a, b, y0, y1, ByRef tsG, ByRef tsAr) {
	global pTotemBits, TotemW, TotemH
	if (a > 0)
		a := a - 1
	if (b < TotemW - 1)
		b := b + 1
	if (y0 > 0)
		y0 := y0 - 1
	if (y1 < TotemH - 1)
		y1 := y1 + 1
	bw := b - a + 1
	bh := y1 - y0 + 1
	sh := []
	hi := 0
	while (hi < 256)
		{
		sh[hi] := 0
		hi++
		}
	yy := y0
	while (yy <= y1)
		{
		xx := a
		while (xx <= b)
			{
			pv := NumGet(pTotemBits + 0, (yy * TotemW + xx) * 4, "UInt")
			v := pv & 0xFF
			if (((pv >> 8) & 0xFF) > v)
				v := (pv >> 8) & 0xFF
			if (((pv >> 16) & 0xFF) > v)
				v := (pv >> 16) & 0xFF
			sh[v] := sh[v] + 1
			xx++
			}
		yy++
		}
	sn := bw * bh
	acc := 0
	bg := -1
	pk := 255
	hi := 0
	while (hi < 256)
		{
		acc := acc + sh[hi]
		if (bg < 0 and acc * 100 >= 40 * sn)
			bg := hi
		if (acc * 100 >= 98 * sn)
			{
			pk := hi
			break
			}
		hi++
		}
	if (bg < 0 or pk - bg < 20)
		return false
	rng := pk - bg
	tsG := []
	gsum := 0
	gi := 0
	while (gi < 12)
		{
		gj := 0
		while (gj < 12)
			{
			sy0 := (bh * gi) // 12
			sy1 := (bh * (gi + 1)) // 12
			if (sy1 <= sy0)
				sy1 := sy0 + 1
			sx0 := (bw * gj) // 12
			sx1 := (bw * (gj + 1)) // 12
			if (sx1 <= sx0)
				sx1 := sx0 + 1
			ct := 0.0
			cn := 0
			yy := sy0
			while (yy < sy1)
				{
				xx := sx0
				while (xx < sx1)
					{
					pv := NumGet(pTotemBits + 0, ((y0 + yy) * TotemW + a + xx) * 4, "UInt")
					v := pv & 0xFF
					if (((pv >> 8) & 0xFF) > v)
						v := (pv >> 8) & 0xFF
					if (((pv >> 16) & 0xFF) > v)
						v := (pv >> 16) & 0xFF
					fv := (v - bg) / rng
					if (fv > 1)
						fv := 1
					if (fv > 0)
						ct := ct + fv
					cn++
					xx++
					}
				yy++
				}
			gv := Floor(ct / cn * 100)
			tsG[gi * 12 + gj] := gv
			gsum := gsum + gv
			gj++
			}
		gi++
		}
	if (gsum < 1)
		return false
	gmean := gsum / 144
	gi := 0
	while (gi < 144)
		{
		tsG[gi] := Round(tsG[gi] / gmean * 20)
		gi++
		}
	tsAr := bw / bh
	return true
}

TotemSoftBest(tsG, tsAr, names, ByRef bD, ByRef nD) {
	global TotemSoft
	per := {}
	for sI, st in TotemSoft
		{
		if (!InStr(names, "," . st.n . ","))
			continue
		d := 0
		gi := 0
		while (gi < 144)
			{
			dv := tsG[gi] - (SubStr(st.g, gi * 2 + 1, 2) + 0)
			d := d + ((dv < 0) ? 0 - dv : dv)
			gi++
			}
		d := d + Abs(Round(tsAr * 100) - st.a) * 8
		if (!per.HasKey(st.n) or d < per[st.n])
			per[st.n] := d
		}
	bN := ""
	bD := 999999
	nD := 999999
	for pn, pd in per
		{
		if (pd < bD)
			{
			nD := bD
			bD := pd
			bN := pn
			}
		else if (pd < nD)
			nD := pd
		}
	return bN
}

TotemHue(r, g, b) {
	mx := (r > g) ? r : g
	if (b > mx)
		mx := b
	mn := (r < g) ? r : g
	if (b < mn)
		mn := b
	dl := mx - mn
	if (dl < 1)
		return -1
	if (mx = r)
		h := 60 * (((g - b) / dl) + 0)
	else if (mx = g)
		h := 60 * (((b - r) / dl) + 2)
	else
		h := 60 * (((r - g) / dl) + 4)
	h := Round(h)
	if (h < 0)
		h := h + 360
	if (h >= 360)
		h := h - 360
	return h
}

TotemEvtInit() {
	global TotemEvt
	if (TotemEvt.MaxIndex() >= 99)
		return
	TotemEvt := []
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000003000000000004000000000000000003056049000006062099057004000000027076062004000063093044104054000033104075000000014070013000025086067082039003000000000000000000000014061006000000000000000000000000000000000000000000000000000051093019000000000000000000000000019067033089035000000001037053053023000000000040105032000042101047000000000000000000040088057085024000000000000000000000000018056006000000000000", a: 105, h: 146, s: 38})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000000000000000000000000000000000000003005000000000000000000000000000000019028016000004007000000000050063054016058063024000000000000041063063063050014059059008000000012063063064064063038041063053000002018063064065065064051040064058000005001059064065065063019050064030000000000014054063059026038063039000000000000000000000000037057028000000000000000000000000000000000000000000005000000000000000000001003000000000000000", a: 100, h: 29, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000001024000000000000000000000000000000025069000000000000000000000000000000065088020000000000000000000000000018066038052000000000000015036051059073036006067061061049025000054089012000000000000003059083015000000049054000000000000000075010000000000004079001000000000074045000000000000000070000014031001058040000000000000002087085081067085087043000000000000022085056014000041081067000000000000013011000000000000000028001000", a: 105, h: 128, s: 28})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000019000000000000000000000000000000026067000000000000000000000000000000057082014000000000000000000000000012072054041000000000000017041042052076047009073061041042026000033080028005000000001009074066010000000041058000000000000031079001000000000002069020000000009080027000000000000000065031020034019080023000000000000003080076077070074083036000000000000007081062019002046080052000000000000014018000000000000004028000000", a: 105, h: 46, s: 41})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000000027062053000000000000000000004043068055056102035000000000000009066029000034068010000000000000000068011000000067000000000000000000012064000000036022000000000000021095054046096017062000000000000000020066071045058019049000000000000000017051000000075022028000000000000034092006000000027097028000000000000002072100009031097082036000000000000000000020092076008000000000000000000000000000031028000000000000000000000", a: 100, h: 293, s: 23})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000011000000008014000000000000000002035073000017072084025000000000004049082033050079052042075024000015067066018000070021000000035084061080048003000000001000000000000037076028000000000000000019010000000000000000000000000000051086074008000000000000000000000000066033053072014000000000015042044043000000002054072005000018080054018016000000000002052071047074036001000000000000000000001036058014000000000000", a: 94, h: 147, s: 40})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000009000000000000000000000000000000000007000000000000000000000000000000016021006000012017000000015038049034020044055035003000000020056057057057053012052056030000000050057057057057057038037057046000000053057057058057057046036057050000009035057057057057057024046057038000000004032054057052024025056051010000000000000001010001030048031002006002000000000000000000000000000000001006000000000000000000000012000000000000000", a: 94, h: 28, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000027027000000000000000000000000000002062062002000000000000000000000000022074074021000000000000000000000002052032042052002000000000033042065071059002002059070066057033056074053004000000000000011057074045001017058026000000000000019056017001000000029069000000000000069029000000000000028050003023023003049028000000000000036070063054053063069036000000000000053066026000000026066055000000000000021005000000000000005026002000", a: 94, h: 131, s: 30})
	TotemEvt.Push({n: "Shiny", g: "000000000000000011036000000000000000000000000000000053069012000000000000000000000000008070070031000000000000000000000002036056036054007000000000040041041058066020000056065045041039037065062018014000000008016051070049000007053045003000000000020060023000000000011069013000000000053033000000000000011068017020030008051033000000000000028070062060051062065049000000000000033066038005000023058058002000000000023010000000000000002023006000", a: 94, h: 46, s: 41})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000003030062062026000000000000000009045062045042090048000000000000010084029000004068007000000000000005064011000003069018000000000000000048037000000034035000000000000044072035037083030057001000000000000041059057027083014050000000000000000049035000002088022022000000000000076064004000000016079025000000000000043073084006046082065036000000000000000000025075060002000000000000000000000000000044015000000000000000000000", a: 94, h: 285, s: 26})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000022000000002010000000000000000008060070000017067088038000000000022072061013030088055024084035001035086046000000058038000000027088074079027000000000000000000000000028060013000000000000000010017000000000000000000000000000025081087016000000000000000000000000060047038085023000000001033053053038000000000030086014000044084027005003000000000000043084067082013000000000000000000000000039056010000000000000", a: 103, h: 148, s: 41})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000006007000000000000000000000000000000003004000000000000000000000000006000019027015000018003000000014052060053023051059034000000000007056060060060054021059059013000000033060061061061060026053060034000006035060061061061061030052061036000009016059061061061059018059061020000000000023051060054028044059039000000000000000000004000024035019000015001000000000000000000000000000000001000000000000000000000006007000000000000000", a: 100, h: 28, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000028029000000000000000000000000000000060060000000000000000000000000000019078078019000000000000000000000002053026037053002001000000036046069069058006006058071073057031025072068004000000000000011070072019000001056048000000000000036055001000000000017075005000000005075017000000000000016063004028027003062015000000000000027079076047047075079027000000000000041073026000000026073044000000000000019010000000000000009027000000", a: 103, h: 130, s: 30})
	TotemEvt.Push({n: "Shiny", g: "000000000000000015033000000000000000000000000000000055068008000000000000000000000000007073073025000000000000000000000003042054036055007000000000042051051061070017003062066051051042014047074017007000000005012068063020000000044061004000000000041058004000000000003071018000000001070018000000000000003072025027033014067019000000000000017075070055044069073033000000000000022073039000000023068045000000000000020015000000000000007026000000", a: 103, h: 47, s: 41})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000016056070064021000000000000000012058069038048087026000000000000028064021000037050002000000000000015069000000023058000000000000001000063021001000057006000000000000053083045056092023055000000000000000043050056016074042026000000000000000052032000011082033010000000000000079064010000003036083013000000000000025052074011065060048015000000000000000000026085053000000000000000000000000000000054011000000000000000000000", a: 103, h: 285, s: 26})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000004029000000012019000000000000000016069057001033083087034000000001031081053005047081039031083033007048080037000000051015000000024085082064013000000000000000000000000025048001000000000000000022014000000000000000000000000000050086083018000000000000000000000000062025043080018000000003045064064043000000000042080016003059070019006004000000000000041082080064006000000000000000000000000036039004000000000000", a: 102, h: 148, s: 42})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000001011000000000000000000000000000000001008000000000000000000000000000000016023008000016007000000009039051042023048057031000000000004051059059059055022057058020000000029059059059059059033048059042000002033059059059059059039046059047000017013058059059059059025054059030000000000025056059058033033058050003000000000000004014006022045029003010001000000000000000000000000000000001002000000000000000000002014000000000000000", a: 100, h: 28, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000028028000000000000000000000000000000059059000000000000000000000000000015079079015000000000000000000007010057031040057010008003000042059072059048005005048065076066037017072067004000000000000007068072014000003057050000000000000040056003000000000015074002000000002073015000000000000015059002033033002059015000000000000032080075046045074079031000000000000048065019000000018065054000000000000019004000000000000004025000000", a: 102, h: 130, s: 31})
	TotemEvt.Push({n: "Shiny", g: "000000000000000025025000000000000000000000000000000063062000000000000000000000000000013073072013000000000000000000000010052046045050009000000000055062061064064010010062064061061046012055067005000000000000012070059012000004055051002000000002050053004000000000007071008000000007070006000000000000012070018037036016068010000000000000031073068047046067073028000000000000040063023000000022061046000000000000024006000000000000005023000000", a: 102, h: 47, s: 42})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000023059068067025000000000000000023068055025048075018000000000000029065011000043051000000000000000022072003000024055000000000000013007057015017002065006000000000000063091044065093036052000000000000000052041047012070050018000000000000006067019000004075038003000000000000082053013000004029085011000000000000022046076017066058042011000000000000000000022092048000000000000000000000000000000039005000000000000000000000", a: 102, h: 283, s: 27})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000001000000000015002000000000000001049044000002042097071003000000011084076000000063075044073060001032080059008000029061000000000076090098029000000000000000000000000015063010000000000000000000000000000000000000000000000000010065097050000000000000000000000000036082012095037000000000021046046021000001000020098047000042088045029014000000000000000096088109023000000000000000000000000022062013000000000000", a: 106, h: 145, s: 33})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000000000000000000009000000000006015001000027035021000000000000023036036036028009037037032000000022036036036037037014032037038012000036037037037037037021015037039018006037037037037037037029007038039019005036036036036037037029006037038019000036036036037037037022014037038018000022037037037038038014034038039011000000022037038037029009038039033000000000000005012000000028037022000000000000000000000000000000000000000008", a: 125, h: 28, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000001020000000000000000000000000000000022063000000000000000000000000000000051087016000000000000000000000002015058042066008000000000014043065076085037001073089079069028003061091032000000000000008067093022000000031068000000000000019089017000000000000058015000000000057032000000000000000053000000008000047019000000000000000072067063056068084055000000000000000091059000000007085097000000000000000023000000000000008038008000", a: 106, h: 126, s: 25})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000016000000000000000000000000000000025063000000000000000000000000000000044084003000000000000000000000000015060045055007000000000025060062065082049007081080060060036000042085046010004000005018083076013000000025069000000000000032083008000000000000048044000000000069007000000000000000045042000012000068000000000000000000064080071059075087031000000000000000070069009000021086063000000000000000027000000000000010038000000", a: 106, h: 45, s: 39})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000000000058067030000000000000000000024053055048083069000000000000000062084004000052033000000000000000050041000000030046000000000000000000064000000000095000000000000000085060052074095046028000000000000000075023052016080051000000000000000013062000000031083030000000000000041106023000000000025063000000000000032053057065018072050049000000000000000000000085089000000000000000000000000000000007043000000000000000000000", a: 94, h: 296, s: 20})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000018000000000009000000000000000008067056000000039093038000000000006071073008008063071037077037000031081043000000033050004000014098091085012000000000000000000000000024082014000000000000000000000000000000000000000000000000016066092034000000000000000000000000041064027097033000000000038062063037000000000021092013000038101033016008000000000000047093056098017000000000000000000000000044075018000000000000", a: 107, h: 147, s: 36})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000000010000000000000000000000000000000000000000000000001000000000000004000012036023003000009000000029048050045013026052046008000000028051051051051051009045052041000000048051051052052052028025053052004000048051051051051052035024053052011000041051051052052053021034053051000000010049052053053038008052053024000000000005023027020008045052025000000000000000000000000004011000000000010000000000000000000000007000000000000", a: 92, h: 28, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000016022000000000000000000000000000000040059000000000000000000000000000000068083017000000000000000000000000013058057053000000000000003011031041069031012078050036027006020075082021013001000009027085092039000005053036000000000000020072017000000000009080011000000000066012000000000000001081007000000000063000000000000000003083028062074035070004000000000000021091087033018079096036000000000000029046008000000000040060000000", a: 108, h: 128, s: 27})
	TotemEvt.Push({n: "Shiny", g: "000000000000000010031000000000000000000000000000000045071007000000000000000000000000002072078023000000000000000000000001029059031051004000000000031061063064073017000061073063066039003039079019000000000000005073075010000000040057003000000000026063004000000000001060024000000000079013000000000000000060027023039008077011000000000000003076074070053076084024000000000000006080055004000035084038000000000000012026001000000000010025000000", a: 107, h: 47, s: 39})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000009051067065021000000000000000006053079039042092029000000000000000065032002021066007000000000000006068022000005054000000000000000010047040006000056018000000000000023091040034091021075000000000000000019073073049055038038000000000000000031046000000059037011000000000000059086001000000013088012000000000000027064081012032082061024000000000000000000016079080004000000000000000000000000000047027000000000000000000000", a: 104, h: 289, s: 22})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000012037000000009046005000000000000041085028000026076081061003000004058081023000026084042007068063013067065008000000021020000000007076097051002000000000000000000000000008034001000000000000000015037002000000000000000000000000032091091050000000000000000000000000036038010082032000000004065080082045000000000018092030002071069004000000000000000000028096090071001000000000000000000000000024051003000000000000", a: 108, h: 148, s: 37})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000016000000000000000000000000000000000004000000000000000000000000000000014025016000001013000000012042053042014035056047005000000011054056056057054011041058040000000044057056057057057041023059057003000047056056056056057047020058057006007023057057057057058023034059049000000000029056058057028017057058016000000000000006016006018046036011000005000000000000000000000000000000000004000000000000000000000016000000000000000", a: 97, h: 28, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000020023000000000000000000000000000000045056000000000000000000000000000002067076013000000000000000000000000025042038051001000000000026047063061060016007056071072063035012067079012000000000000008068081022000004047048000000000000023065013000000000001072021000000000081022000000000000000071007012015000065021000000000000004079058065066063081031000000000000022083053005001038088057000000000000024023000000000000013049001000", a: 106, h: 130, s: 29})
	TotemEvt.Push({n: "Shiny", g: "000000000000000012028000000000000000000000000000000052068004000000000000000000000000005072077018000000000000000000000002036055034046002000000000030055057061074021005069068056059036005047080025003000000000018082072009000000035054002000000001052057004000000000000062018000000013082004000000000000000058014013023012082000000000000000000075068073067074088016000000000000001081053006001047088032000000000000012023000000000000016028000000", a: 105, h: 46, s: 40})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000021060071068027000000000000000015068064032041083023000000000000007066012000034058002000000000000003074014000017065001000000000003008035047005000064013000000000000039096048038090027057000000000000000031071050037054044022000000000000000038054000000065037005000000000000052077002000000020076003000000000000040073077023024076070018000000000000000000007082075004000000000000000000000000000041031000000000000000000000", a: 103, h: 288, s: 22})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000013029000000006034004000000000000033080030000014071085059001000001043083023000013079051014071052010060073017000000024028000000007083099061004000000000000000000000000014041000000000000000000008025000000000000000000000000000021083092048000000000000000000000000034049019087033000000003060083083040000000000020089027003069075018013006000000000000028095090076004000000000000000000000000033052004000000000000", a: 109, h: 149, s: 40})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000002011000000000000000000000000000000000001000000000000000000000001004000018029016000009004000000019049055046013040058039001000000019056057057057055014054059023000000043057057057058058030041060041000002044057057057057058033039060042000012026058058058059058016052060029000000001032057059057023032060052003000000000000006015004021043030004007001000000000000000000000000000000001002000000000000000000002012000000000000000", a: 100, h: 28, s: 74})
	TotemEvt.Push({n: "Mutation", g: "000000000000000014023000000000000000000000000000000040055000000000000000000000000000004070077010000000000000000000000000031049045041000000000000020038053054064018008065062058049026011074077007000000000000013074084023000012062025000000000000012069021000000000010074005000000005077027000000000000000069002000003003074017000000000000004077043065069049080023000000000000027085062013007062092050000000000000034035002000000002035060000000", a: 108, h: 130, s: 29})
	TotemEvt.Push({n: "Shiny", g: "000000000000000010019000000000000000000000000000000048061000000000000000000000000000003068076010000000000000000000000003031053041044005000000000031059059061073024010073069062064038004043077027009000000007024081059009000000038059003000000001050052001000000000002063025000000012076003000000000000000060020016023010074000000000000000004074067068065070084013000000000000008080052005001045086028000000000000020031000000000000021033000000", a: 109, h: 47, s: 40})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000015056068060018000000000000000018060065036053079024000000000000012077014000040056000000000000000008075009000018058000000000000002003049037002000062010000000000000038090046046092022060000000000000000029062048024067042029000000000000000046042000000080034010000000000000058079009000000026087013000000000000024060081016048076058020000000000000000000016087066000000000000000000000000000000042018000000000000000000000", a: 102, h: 285, s: 24})
	TotemEvt.Push({n: "Aurora", g: "000000000003000000000000000002081029000005051088046003000000020067051000000054080034098045000027097062000000014063010000020076060073032001000000000000000000000023091011000000000000000000000000000000009000000000000000000020072002000000000000000000000000013080078055000000000000000000000000012033000083062000000003066098097038000000000018085052010065068020000000000000000000000087088068000000000000000000000000000018053006000000000000", a: 117, h: 121, s: 24})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000000000000000007000000000000000000004035033002000000000000010035046046032011048045017000000000041048049049049020034050050003000000048049049049050028009050051018000009050051051051051040004051052023000000051052052052052033012052053019000000044053053053053023037053053003000000011039053053037015054050019000000000000000000000005046040003000000000000000000000000000000000000000005000000000000000000000000000000000000000", a: 119, h: 28, s: 75})
	TotemEvt.Push({n: "Mutation", g: "000000000000000017039000000000000000000000000000000048055016000000000000000000000000014049021045000000000000015034047053067028001062057057046025000071084014000000000000003066088028000015066030000000000000000061041000000000009077000000000000064051000000000000000076002000000000075039000000000000000071000027049004056043000000000000010093091055028083094057000000000000026087024000000013079077000000000000014011000000000000000029001000", a: 117, h: 102, s: 27})
	TotemEvt.Push({n: "Shiny", g: "000000000000000023045000000000000000000000000000000042052010000000000000000000000000008056024034000000000000016038039047069039005067056040040025000056078028012000000002013075078017000003056039000000000000014070021000000000004072018000000006077033000000000000000060024000000009079017000000000000000069036038056026079028000000000000003083082055031076086041000000000000010083040000000020078061000000000000015018000000000000004028000000", a: 117, h: 40, s: 46})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000016081041000000042000000000000000038053012000011022000000000000000029057000000000032000000000000000006084014000000058012000000000018100032015042095028065000000000000021107072074057082054010000000000000000101000000035070050000000000000000061044000000013074043000000000000067088020005000006038091000000000000003035045064017074043037000000000000000000000064107029000000000000000000000000000016060000000000000000000000", a: 100, h: 330, s: 32})
	TotemEvt.Push({n: "Aurora", g: "000000007010000000000000000004055058000013072073007000000000005058073009035075053055073015000018071061010000081024000000053075057087035000000000004000000000001047067014000000000000000000000000000000004000000000000000003039017000000000000000000000000000070079081026000000000000000000000000045004033082018000000000054082082063000000000038080023011059062016003000000000000000039080079068005000000000000000000000000036039004000000000000", a: 107, h: 133, s: 30})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000000000000001004000000000000000000018030014000006002000000015042046034009038048029000000000015047048048048040009047049020000000043049050050050049020036051036000000047051051051051050026034052043000014045052052052052051021038052037000000016052054054054045011051053021000000000016048054040012046054033000000000000000000000000024038018000007000000000000000000000000000000000000004000000000000000000005008000000000000000", a: 111, h: 28, s: 75})
	TotemEvt.Push({n: "Mutation", g: "000000000000000023038000000000000000000000000000000046053010000000000000000000000000022046034049003000000000015023047054066026007063059050043017043073072022011001000006018061076052000033074023000000000000002058053004000000029064001000000000033063003000000000000071004000000000049036000000000000000065000028039005038041000000000000022083079048033073081064000000000000043073019000000005054081007000000000025009000000000000003028011000", a: 107, h: 112, s: 26})
	TotemEvt.Push({n: "Shiny", g: "000000000000000038038000000000000000000000000000003050050002000000000000000000000001032041041031000000000000032032032052067020020067051033033031042067064025021001001019030067070034000031067018000000000000017067030000000002044059000000000000057041000000000000005069000000000000067002000000000000015069015042041013067012000000000000037076070041040068075034000000000000051067016000000016065057000000000001032008000000000000008031001000", a: 107, h: 41, s: 46})
	TotemEvt.Push({n: "Starfall", g: "000000000000000002044076034002014048000000000000000046051007000016040000000000000000044044000000023034000000000000000028075003000000053000000000000029056033020051044024039000000000000044081085077059036071016000000000000021051012008049026074000000000000021066025000000033061036000000000000097061018000000013063086002000000000021041062036032069040037003000000000000000012095091005000000000000000000000000000037034000000000000000000000", a: 97, h: 322, s: 30})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000001026062000000037048003000000000000040085034006053082083047000000003050079021000069062016011069047025063060014000000019002000000010078087036001000000000000000000000000011027000000000000000000023014000000000000000000000000000061084080023000000000000000000000000049011032084022000000003054078077055000000000040078010001055073014000000000000000000051080074073007000000000000000000000003046048007000000000000", a: 105, h: 136, s: 31})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000008000000000000000000000000000000000000000000002006000000000005016008016044032005006002000000018050053052027029054046003000000008052054054054054013049055027000000030056056056056056033033056047000007029057057058058058033035058046000000009056059059059058015052059027000000000019057060059030033060051002000000000000006018010021052038007005002000000000000000000000000000000002005000000000000000000001012000000000000000", a: 105, h: 28, s: 75})
	TotemEvt.Push({n: "Mutation", g: "000000000000000036058000000000000000000000000000001060068012000000000000000000000000018063062036000000000000003006022028054023009060031025018003051072068034020000000015033070075057006049063008000000000000000050060012000001041055002000000000027055005000000000011071011000000000062028000000000000011066009041051012045030000000000000025080077047035073078045000000000000039074030000000016066062000000000000018011000000000000005028002000", a: 105, h: 109, s: 27})
	TotemEvt.Push({n: "Shiny", g: "000000000000001044044000000000000000000000000000007063064007000000000000000000000000023061061023000000000000013013013026055025024054025013013011054067064042033001001032046068070044003040061006000000000000007062043004000001046052002000000001050043000000000000010068007000000007067009000000000000017069023049049020067016000000000000032074071045044070073031000000000000038069025000000025068042000000000000024009000000000000007023000000", a: 105, h: 42, s: 45})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000020065067057090042000000000000002056058013003059024000000000000000048034000001061021000000000000000033049000000035030000000000000026029044014048007057000000000000000052088064067082033043000000000000000036043038013070042022000000000000016064021000007070043006000000000000094058021000009033089021000000000000019044071014067053040012000000000000000000025086050000000000000000000000000000001053011000000000000000000000", a: 105, h: 319, s: 30})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000000000000000000000000000000000000023056000000028073025000000000006054079023005061093062096016000012090071000000038073018000036100066089038002000000000000000000000024089015000000000000000000000000000000000000000000000000028070098038000000000000000000000000040066030100035000000000041070069037000000000015081036006056078025010006000000000000020111106079000000000000000000000000000021046002000000000000", a: 100, h: 150, s: 37})
	TotemEvt.Push({n: "Eclipse", g: "000000000000000000000000000000000000000000000000000000014000000000000000000000000000000000010003000000010000000000009035035013035064030000000000000028062067069068035049067046000000000058060063066066065028065067007000001062062065068068068033067070017010002046066069071072056039070062000000000002036064066046013066061012000000000000000001000000028024002000009000000000000000000000007000000000000000000000000000000000007000000000000000", a: 93, h: 28, s: 73})
	TotemEvt.Push({n: "Mutation", g: "000000000000000003004000000000000000000000000000000035054000000000000000000000000000000064084012000000000000000000000000017066067062000000000000023042058061073025010071062067054030009074084005000000000000007090094028000005061043000000000000021081019000001000008092017000000000073014000000000000002084000024033002059005000000000000016090079051043076093030000000000000039082016000000002065072000000000000011001000000000000001020000000", a: 97, h: 132, s: 27})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000008000000000000000000000000000000031073001000000000000000000000000001074086023000000000000000000000000024078058052000000000000027048049055081034004076060049048032003043085024001000000000007083081013000000048069005000000000030074006000000000003072031000000001088019000000000000000068033029047011084015000000000000005081080053038074091034000000000000020086025000000007066054000000000000008007000000000000000010000000", a: 100, h: 45, s: 39})
	TotemEvt.Push({n: "Starfall", g: "000000000000000000000000005021016000000000000000000000009059089073111054000000000000000049055023015063034000000000000000067036000000064000000000000000006046066005000049028000000000000022095035034099024082000000000000000018080080057064048048000000000000006035049000000071048016000000000000058091002000000018100016000000000000013040062033049060042016000000000000000000007105080000000000000000000000000000000025013000000000000000000000", a: 97, h: 285, s: 26})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000007028000000010029000000000000000030079034000011076088035000000000043085035000026078040025083027006056079016000000045028000000023078075072011000000000000000000000000033044001000000000000000000007000000000000000000000000000010070078007000000000000000000000000051050056073010000000000034063063032009000005064074007000039085061063032000000000005063059054085021000000000000000000000002055056007000000000000", a: 108, h: 140, s: 44})
	TotemEvt.Push({n: "Shiny", g: "000000000000000002020000000000000000000000000000000029054000000000000000000000000000000066079009000000000000000000000000021065051037000000000000026036042048076030005076052044044031023071073027025000000019031069077034000014065032000000000000024073031000000000005063018000000014078019000000000000000060003017031003079012000000000000003069042071071048076026000000000000025073052009001045075051000000000000029021000000000000019043000000", a: 100, h: 49, s: 39})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000019000000000005000000000000000000053063000008063091025000000000019074059006030085042019083019000038094032000000059038000000039082059085027000000000001000000000000038061011000000000000000000006000000000000000000000000000010071086000000000000000000000000000057044052073017000000000031066068045000000000052073011000040097056052034000000000000061062037091019000000000000000000000004056073012000000000000", a: 104, h: 139, s: 43})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000026000000000000000000000000000000032063000000000000000000000000000002076088016000000000000000000000000024069051046000000000000026032037042072021002072052040041028016079075015009000000009018071088030000010070021000000000000007073032000000000013078020000000003083031000000000000000074013001014000082019000000000000009080043073072048078033000000000000028083053000000034084058000000000000031019000000000000010034000000", a: 100, h: 50, s: 39})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000040000000017047006000000000000039074025000007092098062000000000051099029000005073028002067039000055066016000000015019000000000088092076000000000000000000000000000020045003000000000000000000005000000000000000000000000000000066085025000000000000000000000000027045038100031000000000042102102051000000000037079014000038079050051025000000000000033073061088001000000000000000000000000056066014000000000000", a: 111, h: 141, s: 45})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000044000000000000000000000000000000052081000000000000000000000000000001086086033000000000000000000000000034052036055000000000000000000000045077000000065056007000000070078059039034000000021042057081071000032059026000000000000003059038005000000028071005000000000086039000000000000023070000011027000048041000000000000038060029078077046038045000000000000043077049010003037075075000000000000037000000000000000000032000000", a: 89, h: 50, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000001050000000015053014000000000000013057052002027080069076015000002034073051000031073022002047063008054082026000000018007000000000046088062010000000000000000000000000005029002000000000000000014029003000000000000000000000000026080083049000000000000000000000000029018016075052002000000027089099098000000000019079041000041086047033033000000000000014074071078023000000000000000000000000021063010000000000000", a: 106, h: 130, s: 37})
	TotemEvt.Push({n: "Shiny", g: "000000000000000015005000000000000000000000000000000036024000000000000000000000000000000055048000000000000000000000000000018041046019000000000000027034032043062020026066045037033025029065058015017000000015019063069022000008067045000000000000048066011000000000007079020000000023084007000000000000014079004024015006086014000000000000029083049078082052083032000000000000054084059006010061086057000000000000047021000000000000020051000000", a: 100, h: 47, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000048000000014038006000000000000013047065000001077092050000000000008068077004036078027008064051003036080029000000019002000000000053093071009000000000000000000000000013045004000000000000000000001000000000000000000000000000024074083012000000000000000000000000034015021088035000000000025095105104000000000046087025000023082058052051000000000000044073038091042000000000000000000000000034072016000000000000", a: 104, h: 129, s: 36})
	TotemEvt.Push({n: "Shiny", g: "000000000000000005025000000000000000000000000000000026053000000000000000000000000000004059058015000000000000000000000000039035005041000000000000040041038055069006000058060042041042028064063002001000000001005046075034000002065038000000000000035080015000000000004075000000000003089024000000000000000062000023039003078031000000000000017082068072071074080058000000000000044088042000000037091089000000000000047016000000000000011047007000", a: 96, h: 47, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000033000000000038017000000000000000040062000000081098096014000000001066080000005072044008040074007036080048005000018022000000000032092096028000000000000000000000000000043011000000000000000000002000000000000000000000000000000063087050000000000000000000000000015038000083057000000000000076103102000000000018084055000018071066052051000000000000000082064100044000000000000000000000000013069029000000000000", a: 106, h: 130, s: 37})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000008000000000000000000000000000000024065000000000000000000000000000000068063019000000000000000000000000028039028042000000000000000000000035066000000057046000000000074075056039032000000018037055076066000031061024000000000000000061040004000000031089000000000000088045000000000000025085000007029000056047000000000000044091036087096064036051000000000000050093061014005047091091000000000000045000000000000000000039000000", a: 89, h: 47, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000005021000000008022000000000000000028075032000007069078029000000000039082035000025072037022078026005051076016000000044026000000022074074069009000000000000000000000000034044001000000000000000000006000000000000000000000000000009067073005000000000000000000000000054048059072007000000000040067069035009000005072076006000045093069069035000000000004074064060097022000000000000000000000002060060007000000000000", a: 108, h: 134, s: 38})
	TotemEvt.Push({n: "Shiny", g: "000000000000000011001000000000000000000000000000000036021000000000000000000000000000000056052000000000000000000000000000018050057018000000000000027036041046069020029070046038035020021076065023024000000025035076072015000017072024000000000000036070016000000000014082020000000020073005000000000000011085005026016005074000000000000000024082056083082051084003000000000000043088062008011066088026000000000000038022000000000000027035000000", a: 103, h: 47, s: 39})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000011040000000011032001000000000000021076036000009070083028000000000023078041000041072023010067035006048074020000000024000000000008076089053000000000000000000000000000018042001000000000000000000003000000000000000000000000000026070078011000000000000000000000000054014033090019000000000050107110073000000000053073010000046100057055036000000000000069065040098019000000000000000000000004061079011000000000000", a: 107, h: 134, s: 38})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000017000000000000000000000000000000023050000000000000000000000000000001059071012000000000000000000000000021061042038000000000000024032034038063017001063047034032024014081075013008000000008017065084025000013076024000000000000011075033000000000016082022000000003084031000000000000001083017001016000082017000000000000012092054080079055081038000000000000031096063000000042096062000000000000036027000000000000012041000000", a: 100, h: 46, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000035000000015039004000000000000034069023000003087091051000000000046095032000006072027002063039000050066015000000013017000000000085092074000000000000000000000000000019046003000000000000000000002000000000000000000000000000002060081021000000000000000000000000026040041094026000000000053109112056000000000044084013000044086056056028000000000000044081064098000000000000000000000000000062072013000000000000", a: 111, h: 135, s: 40})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000017000000000000000000000000000000020036000000000000000000000000000000039069000000000000000000000000000000059055025000000000000000000000021070040026079032000000000042084080039041012000042043077083041000021077050000000000000026086030000000000000080021000000000091005000000000000000078000006018000075000000000000000000092009087092035068021000000000000014096080034022065096087000000000000056026000000000000016049000000", a: 100, h: 48, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000023000000004023000000000000000012061054000007066080031000000000026076052005024075048020079034001043085037000000042028000000021078069072015000000000000000000000000022060004000000000000000000009000000000000000000000000000011063080019000000000000000000000000052049047073009000000000026062065049008000000059077009000029091065065048000000000004067072040087027000000000000000000000002049074016000000000000", a: 105, h: 134, s: 39})
	TotemEvt.Push({n: "Shiny", g: "000000000000000011000000000000000000000000000000000032017000000000000000000000000000000055046000000000000000000000000000016051059018000000000000027038039050070021032074046039040021024078064024026000000027034076075016000017069022000000000000035073016000000000015083019000000023074005000000000000009085005027017005075000000000000000023081051082082052083003000000000000044084061007011061083027000000000000038021000000000000028037000000", a: 103, h: 48, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000011040000000013036003000000000000023078041000008074087030000000000020079039000039078027009069036005049079022000000025002000000006079093052000000000000000000000000000020045000000000000000000000004000000000000000000000000000028072082011000000000000000000000000052018030089021000000000041097104068000000000052077010000040094055052034000000000000061065040094018000000000000000000000004058076012000000000000", a: 107, h: 133, s: 38})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000017000000000000000000000000000000012040000000000000000000000000000000037066016000000000000000000000000000058040058000000000000025032033042055038001069051031031031016083073011010000000007013052083054000011073019000000000000005069064004000000015083033000000000062046000000000000000083025001014000057027000000000000010090044072077063066053000000000000031091073011000022083091000000000000035027000000000000007049010000", a: 97, h: 48, s: 41})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000032000000014041007000000000000032074026000002089092055000000000039101029000008075030003063039000053068019000000025023000000000089093072000000000000000000000000000022046000000000000000000000007000000000000000000000000000000062083024000000000000000000000000027048037101028000000000042104104052000000000041085013000037080050052026000000000000034081060095000000000000000000000000000057074014000000000000", a: 111, h: 134, s: 40})
	TotemEvt.Push({n: "Shiny", g: "000000000000000000027000000000000000000000000000000028061000000000000000000000000000000071061022000000000000000000000000029045031048000000000000000000000042068000000064046008000000076079054039033000000020040050074065000035062026000000000000006059042005000000033081005000000000088042000000000000025086000014027000055043000000000000041082036085084059037047000000000000049083056013004043083079000000000000045003000000000000000036000000", a: 89, h: 48, s: 41})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000006026000000009026000000000000000026076031000015072078028000000000045080032000030078039026083022004055076015000000049023000000025075074068008000000000000000000000000035042000000000000000000001007000000000000000000000000000011070071005000000000000000000000000058048056073007000000000037065066033010000005070075004000044087066066033000000000004071059058090019000000000000000000000003058059008000000000000", a: 108, h: 142, s: 45})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000017000000000005000000000000000000050059000010061081020000000000021072053005036086040019082012000038090032000000068032000000041078052082021000000000003000000000000038060010000000000000000000005000000000000000000000000000012074075000000000000000000000000000065040052075012000000000033071072048000000000057077004000044100054053036000000000000071063040097016000000000000000000000005061078012000000000000", a: 104, h: 142, s: 45})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000041000000018044003000000000000037069021000011088087050000000000058091027000012075024000068030000058062008000000031013000000000088095067000000000000000000000000000021042000000000000000000000001000000000000000000000000000004067078021000000000000000000000000028039047096022000000000049107110055000000000043082009000045080054055027000000000000044073065098000000000000000000000000000062067014000000000000", a: 111, h: 142, s: 47})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000007025000000008025000000000000000026073030000016068077027000000000043080032000025075037026079020004054073015000000048022000000023072074069010000000000000000000000000036042000000000000000000002009000000000000000000000000000013073069006000000000000000000000000060047059074009000000000040064066032011000006076070005000044090066067033000000000005073062060090022000000000000000000000003061061009000000000000", a: 108, h: 135, s: 38})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000016000000000007000000000000000000048058000011056077019000000000019071054005031082037020078012000036088030000000063031000000038073054081021000000000004000000000000037058010000000000000000000007000000000000000000000000000014076074000000000000000000000000000069038056078013000000000034071073048000000000062075005000045102058055036000000000000073067042098020000000000000000000000005064084012000000000000", a: 104, h: 134, s: 38})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000040000000017041002000000000000037070021000012080082047000000000051091028000009069021001063028000056061009000000029014000000000084092070000000000000000000000000000021038001000000000000000000002000000000000000000000000000009067079019000000000000000000000000036040046097026000000000052108110056000000000047081010000046087054056028000000000000046078067098000000000000000000000000000064074014000000000000", a: 111, h: 135, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000007025000000007024000000000000000026076030000012070075029000000000044080031000027073035024077022005057073014000000046022000000022073072066008000000000000000000000000035042000000000000000000000008000000000000000000000000000012070072006000000000000000000000000060048060077008000000000038065067033011000006076078004000043092066068034000000000004075066060094022000000000000000000000003062061008000000000000", a: 108, h: 137, s: 39})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000018000000000003000000000000000000052057000009058077021000000000021071053005034080035018076015000039088030000000061030000000035075050078020000000000002000000000000038058010000000000000000000007000000000000000000000000000012072076000000000000000000000000000069039055079013000000000034069072048000000000062080007000045103056055036000000000000076071043101019000000000000000000000005066081013000000000000", a: 104, h: 136, s: 39})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000040000000017041004000000000000035070020000010084080050000000000056090023000012067022000061030001056061008000000027015000000000086085065000000000000000000000000000021040001000000000000000000001000000000000000000000000000007066079022000000000000000000000000039039046098023000000000049105108055000000000048086010000046084053054028000000000000048081070102000000000000000000000000000067070017000000000000", a: 111, h: 136, s: 40})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000033000000002027000000000000000012067053000017071086031000000000036083053003032082050024084028000048083032000000050024000000024081064070010000000000000000000000000018044004000000000000000017036000000000000000000000000000033082082035000000000000000000000000049021023083023000000000056087087068000000000033082019000056077030028022000000000000039081061065006000000000000000000000000023045004000000000000", a: 103, h: 148, s: 47})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000021000000000005000000000000000002056062000008057090036000000000024078058007012085059022093036000043095032000000039051000000022084055086022000000000005000000000000028061010000000000000000000013000000000000000000000000000000063090013000000000000000000000000035054041081016000000000033065066044000000000038093014000042096052049032000000000000051075041089017000000000000000000000000045071013000000000000", a: 107, h: 147, s: 48})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000000000000000000000000000000000000035044000000040096006000000000000079091000000049077052078003000016080062014000052086000000051055004092038000000000025008000000000069088035000000000000000000004000000000000000000000000000000047067000000000000000000000000000038067070074012000000000023049049025012000000089074000000013100100099049000000000000064048032081026000000000000000000000000059064015000000000000", a: 105, h: 147, s: 49})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000001034000000003028000000000000000013066054000017073086030000000000036084054003032085049024084029000048082033000000049024000000024081066071010000000000000000000000000018045004000000000000000015036000000000000000000000000000033084082035000000000000000000000000049020021081022000000000055086085065000000000033082019000056076030028021000000000000040081062064005000000000000000000000000023047004000000000000", a: 103, h: 149, s: 46})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000022000000000005000000000000000003055062000007059091036000000000024079059008012087058023093036000044094034000000038051000000024083057086023000000000005000000000000029063010000000000000000000012000000000000000000000000000000061091014000000000000000000000000034053041078016000000000033064064043001000000039092015000043095051048032000000000000052075041088017000000000000000000000000044073013000000000000", a: 107, h: 148, s: 47})
	TotemEvt.Push({n: "Aurora", g: "000000000000000000000000000000000000000000000000000000000000000000035045000000041097007000000000000083090002000050075052077004000016079063015000050085000000050055008092037000000000024009000000001070090035000000000000000000004000000000000000000000000000000045068000000000000000000000000000038068069072012000000000024048048024015000000089073000000014099097097048000000000000065048032080028000000000000000000000000059066015000000000000", a: 105, h: 148, s: 48})
}

TotemMedSmall(vals, n) {
	i := 2
	while (i <= n)
		{
		v := vals[i]
		j := i - 1
		while (j >= 1 and vals[j] > v)
			{
			vals[j + 1] := vals[j]
			j--
			}
		vals[j + 1] := v
		i++
		}
	return vals[(n + 1) // 2]
}

TotemSlotRead(x0, x1, y0, y1, ih, gap, D) {
	global pTotemBits, TotemW, TotemH
	bw := x1 - x0 + 1
	bh := y1 - y0 + 1
	m := Round(bw * 0.12)
	if (m < 2)
		m := 2
	if (bw < 3 * m or bh < 3 * m)
		return {st: "junk", n: 0}
	Lb := []
	Lg := []
	Lr := []
	Rb := []
	Rg := []
	Rr := []
	Tb := []
	Tg := []
	Tr := []
	Bb := []
	Bg := []
	Br := []
	vb := []
	vg := []
	vr := []
	y := 0
	while (y < bh)
		{
		roff := ((y0 + y) * TotemW + x0) * 4
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, roff + ((i - 1) * 4), "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Lb[y] := TotemMedSmall(vb, m)
		Lg[y] := TotemMedSmall(vg, m)
		Lr[y] := TotemMedSmall(vr, m)
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, roff + ((bw - m + i - 1) * 4), "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Rb[y] := TotemMedSmall(vb, m)
		Rg[y] := TotemMedSmall(vg, m)
		Rr[y] := TotemMedSmall(vr, m)
		y++
		}
	x := 0
	while (x < bw)
		{
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, ((y0 + i - 1) * TotemW + x0 + x) * 4, "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Tb[x] := TotemMedSmall(vb, m)
		Tg[x] := TotemMedSmall(vg, m)
		Tr[x] := TotemMedSmall(vr, m)
		i := 1
		while (i <= m)
			{
			pv := NumGet(pTotemBits + 0, ((y0 + bh - m + i - 1) * TotemW + x0 + x) * 4, "UInt")
			vb[i] := pv & 0xFF
			vg[i] := (pv >> 8) & 0xFF
			vr[i] := (pv >> 16) & 0xFF
			i++
			}
		Bb[x] := TotemMedSmall(vb, m)
		Bg[x] := TotemMedSmall(vg, m)
		Br[x] := TotemMedSmall(vr, m)
		x++
		}
	VarSetCapacity(dd, bw * bh * 2, 0)
	cnt := []
	x := 0
	while (x < bw)
		{
		cnt[x] := 0
		x++
		}
	n := 0
	y := 0
	while (y < bh)
		{
		roff := ((y0 + y) * TotemW + x0) * 4
		x := 0
		while (x < bw)
			{
			pv := NumGet(pTotemBits + 0, roff + (x * 4), "UInt")
			qb := pv & 0xFF
			qg := (pv >> 8) & 0xFF
			qr := (pv >> 16) & 0xFF
			hb := Lb[y] + Floor((Rb[y] - Lb[y]) * x / (bw - 1))
			hg := Lg[y] + Floor((Rg[y] - Lg[y]) * x / (bw - 1))
			hr := Lr[y] + Floor((Rr[y] - Lr[y]) * x / (bw - 1))
			ub := Tb[x] + Floor((Bb[x] - Tb[x]) * y / (bh - 1))
			ug := Tg[x] + Floor((Bg[x] - Tg[x]) * y / (bh - 1))
			ur := Tr[x] + Floor((Br[x] - Tr[x]) * y / (bh - 1))
			bgb := (hb + ub) // 2
			bgg := (hg + ug) // 2
			bgr := (hr + ur) // 2
			dv := ((qb > bgb) ? qb - bgb : bgb - qb) + ((qg > bgg) ? qg - bgg : bgg - qg) + ((qr > bgr) ? qr - bgr : bgr - qr)
			NumPut(dv, dd, (y * bw + x) * 2, "UShort")
			if (dv >= D and x >= m and x < bw - m and y >= m and y < bh - m)
				{
				n++
				cnt[x] := cnt[x] + 1
				}
			x++
			}
		y++
		}
	area := (bh - 2 * m) * (bw - 2 * m)
	if (n * 100 < 5 * area)
		return {st: "empty", n: n}
	rs := []
	re := []
	nr := 0
	st := -1
	x := 0
	while (x < bw)
		{
		if (cnt[x] >= 2)
			{
			if (st < 0)
				st := x
			}
		else if (st >= 0)
			{
			nr++
			rs[nr] := st
			re[nr] := x - 1
			st := -1
			}
		x++
		}
	if (st >= 0)
		{
		nr++
		rs[nr] := st
		re[nr] := bw - 1
		}
	if (nr < 1)
		return {st: "empty", n: n}
	ms := []
	me := []
	nm := 0
	ri := 1
	while (ri <= nr)
		{
		if (nm > 0 and (rs[ri] - me[nm] - 1) <= gap)
			me[nm] := re[ri]
		else
			{
			nm++
			ms[nm] := rs[ri]
			me[nm] := re[ri]
			}
		ri++
		}
	bestN := -1
	a := 0
	b := 0
	mi := 1
	while (mi <= nm)
		{
		cs := 0
		x := ms[mi]
		while (x <= me[mi])
			{
			cs := cs + cnt[x]
			x++
			}
		if (cs > bestN)
			{
			bestN := cs
			a := ms[mi]
			b := me[mi]
			}
		mi++
		}
	gS := -1
	gE := -1
	gN := 0
	bS := -1
	bE := -1
	bN := -1
	y := m
	while (y < bh - m)
		{
		rn := 0
		x := a
		while (x <= b)
			{
			if (x >= m and x < bw - m and NumGet(dd, (y * bw + x) * 2, "UShort") >= D)
				rn++
			x++
			}
		if (rn > 0)
			{
			if (gS >= 0 and y - gE - 1 > gap)
				{
				if (gN > bN)
					{
					bS := gS
					bE := gE
					bN := gN
					}
				gS := -1
				}
			if (gS < 0)
				{
				gS := y
				gN := 0
				}
			gE := y
			gN := gN + rn
			}
		y++
		}
	if (gS >= 0 and gN > bN)
		{
		bS := gS
		bE := gE
		bN := gN
		}
	if (bS < 0)
		return {st: "empty", n: n}
	iw := b - a + 1
	ihh := bE - bS + 1
	ni := bN
	if (iw * 100 < 45 * ih or iw * 100 > 170 * ih or ihh * 100 < 55 * ih or ihh * 100 > 135 * ih)
		return {st: "junk", n: n}
	if (ni * 100 < 10 * iw * ihh or ni * 100 > 92 * iw * ihh)
		return {st: "junk", n: n}
	hd := []
	hi := 0
	while (hi <= 765)
		{
		hd[hi] := 0
		hi++
		}
	y := bS
	while (y <= bE)
		{
		x := a
		while (x <= b)
			{
			dv := NumGet(dd, (y * bw + x) * 2, "UShort")
			if (dv > 765)
				dv := 765
			hd[dv] := hd[dv] + 1
			x++
			}
		y++
		}
	tn := iw * ihh
	acc := 0
	pk := 765
	hi := 0
	while (hi <= 765)
		{
		acc := acc + hd[hi]
		if (acc * 100 >= 98 * tn)
			{
			pk := hi
			break
			}
		hi++
		}
	dn := Round(pk * 0.35)
	if (dn < D)
		dn := D
	if (pk - dn < 20)
		return {st: "junk", n: n}
	grid := []
	gsum := 0
	gi := 0
	while (gi < 12)
		{
		gj := 0
		while (gj < 12)
			{
			sy0 := (ihh * gi) // 12
			sy1 := (ihh * (gi + 1)) // 12
			if (sy1 <= sy0)
				sy1 := sy0 + 1
			sx0 := (iw * gj) // 12
			sx1 := (iw * (gj + 1)) // 12
			if (sx1 <= sx0)
				sx1 := sx0 + 1
			ct := 0.0
			cn := 0
			yy := sy0
			while (yy < sy1)
				{
				xx := sx0
				while (xx < sx1)
					{
					dv := NumGet(dd, ((bS + yy) * bw + a + xx) * 2, "UShort")
					if (dv > 765)
						dv := 765
					fv := (dv - dn) / (pk - dn)
					if (fv > 1)
						fv := 1
					if (fv > 0)
						ct := ct + fv
					cn++
					xx++
					}
				yy++
				}
			gv := Floor(ct / cn * 100)
			grid[gi * 12 + gj] := gv
			gsum := gsum + gv
			gj++
			}
		gi++
		}
	if (gsum < 1)
		return {st: "junk", n: n}
	gmean := gsum / 144
	gi := 0
	while (gi < 144)
		{
		grid[gi] := Round(grid[gi] / gmean * 20)
		gi++
		}
	sr := 0
	sg := 0
	sb := 0
	sc := 0
	y := bS
	while (y <= bE)
		{
		roff := ((y0 + y) * TotemW + x0) * 4
		x := a
		while (x <= b)
			{
			dv := NumGet(dd, (y * bw + x) * 2, "UShort")
			if (dv > 765)
				dv := 765
			if (dv >= dn)
				{
				pv := NumGet(pTotemBits + 0, roff + (x * 4), "UInt")
				sb := sb + (pv & 0xFF)
				sg := sg + ((pv >> 8) & 0xFF)
				sr := sr + ((pv >> 16) & 0xFF)
				sc++
				}
			x++
			}
		y++
		}
	if (sc < 4)
		return {st: "junk", n: n}
	ar2 := sr // sc
	ag2 := sg // sc
	ab2 := sb // sc
	mx2 := (ar2 > ag2) ? ar2 : ag2
	if (ab2 > mx2)
		mx2 := ab2
	mn2 := (ar2 < ag2) ? ar2 : ag2
	if (ab2 < mn2)
		mn2 := ab2
	isat := (mx2 > 0) ? ((mx2 - mn2) * 100) // mx2 : 0
	ihue := (isat >= 12) ? TotemHue(ar2, ag2, ab2) : -1
	return {st: "icon", n: n, g: grid, ar: Round(iw * 100 / ihh), hue: ihue, sat: isat, x0: x0 + a, x1: x0 + b, y0: y0 + bS, y1: y0 + bE}
}

TotemEvtBest(grid, ar100, hue, sat, ByRef bD, ByRef nD) {
	global TotemEvt
	per := {}
	for eI, et in TotemEvt
		{
		d := 0
		gi := 0
		while (gi < 144)
			{
			dv := grid[gi] - (SubStr(et.g, gi * 3 + 1, 3) + 0)
			d := d + ((dv < 0) ? 0 - dv : dv)
			gi++
			}
		d := d + Abs(ar100 - et.a) * 8
		if (et.h >= 0 and hue >= 0)
			{
			hd := Abs(et.h - hue)
			if (hd > 180)
				hd := 360 - hd
			d := d + hd * 20 + Abs(sat - et.s) * 15
			}
		else
			d := d + 2000
		if (!per.HasKey(et.n) or d < per[et.n])
			per[et.n] := d
		}
	bN := ""
	bD := 999999
	nD := 999999
	for pn, pd in per
		{
		if (pd < bD)
			{
			nD := bD
			bD := pd
			bN := pn
			}
		else if (pd < nD)
			nD := pd
		}
	return bN
}

TotemStripInit() {
	global hTotemMemDC, hTotemScreenDC, hTotemBM, pTotemBits
	global TotemW, TotemH, TotemX0, TotemY0, WindowWidth, WindowHeight
	nx0 := Round(WindowWidth * 0.836)
	ny0 := Round(WindowHeight * 0.876)
	nw := Round(WindowWidth * 0.162)
	nh := Round(WindowHeight * 0.048)
	if (nw < 48)
		nw := 48
	if (nh < 20)
		nh := 20
	if (hTotemMemDC and nw = TotemW and nh = TotemH)
		{
		TotemX0 := nx0
		TotemY0 := ny0
		return true
		}
	if (hTotemMemDC)
		{
		DllCall("DeleteObject", "Ptr", hTotemBM)
		DllCall("DeleteDC", "Ptr", hTotemMemDC)
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hTotemScreenDC)
		hTotemMemDC := 0
		}
	TotemX0 := nx0
	TotemY0 := ny0
	TotemW := nw
	TotemH := nh
	hTotemScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
	hTotemMemDC := DllCall("CreateCompatibleDC", "Ptr", hTotemScreenDC, "Ptr")
	VarSetCapacity(TotemBMI, 40, 0)
	NumPut(40, TotemBMI, 0, "UInt")
	NumPut(TotemW, TotemBMI, 4, "Int")
	NumPut(-TotemH, TotemBMI, 8, "Int")
	NumPut(1, TotemBMI, 12, "UShort")
	NumPut(32, TotemBMI, 14, "UShort")
	NumPut(0, TotemBMI, 16, "UInt")
	hTotemBM := DllCall("CreateDIBSection", "Ptr", hTotemScreenDC, "Ptr", &TotemBMI, "UInt", 0, "Ptr*", pTotemBits, "Ptr", 0, "UInt", 0, "Ptr")
	if (!hTotemBM)
		{
		hTotemMemDC := 0
		return false
		}
	DllCall("SelectObject", "Ptr", hTotemMemDC, "Ptr", hTotemBM)
	return true
}

TotemCaptureStrip() {
	global hTotemMemDC, hTotemScreenDC, TotemW, TotemH, TotemX0, TotemY0, RobloxHwnd
	if (!hTotemMemDC or !RobloxHwnd)
		return false
	RobloxClientRect(RobloxHwnd, twx, twy)
	DllCall("BitBlt", "Ptr", hTotemMemDC, "Int", 0, "Int", 0, "Int", TotemW, "Int", TotemH
		, "Ptr", hTotemScreenDC, "Int", twx + TotemX0, "Int", twy + TotemY0, "UInt", 0x00CC0020)
	return true
}

;====================================================================================================;
;
;====================================================================================================;

KbIsEdge(vb, vg, vr, kind) {
	if (kind = "enchant")
		return (vb - vg >= 35 and vr - vg >= 5 and vb > vr and vb >= 90)
	if (kind = "confirm")
		return (vg - vb >= 45 and vg - vr >= 25 and vg >= 110)
	if (kind = "red")
		return (vr - vg >= 60 and vr - vb >= 60 and vr >= 100)
	return false
}

KbRuns(ry, kind, minW, ByRef starts, ByRef ends) {
	global pAqBits, AqW, AqH
	starts := []
	ends := []
	if (ry < 0 or ry >= AqH)
		return 0
	roff := ry * AqW * 4
	runS := -1
	x := 0
	while (x <= AqW)
		{
		on := false
		if (x < AqW)
			{
			pv := NumGet(pAqBits + 0, roff + (x*4), "UInt")
			on := KbIsEdge(pv & 0xFF, (pv >> 8) & 0xFF, (pv >> 16) & 0xFF, kind)
			}
		if (on and runS < 0)
			runS := x
		else if (!on and runS >= 0)
			{
			if (x - runS >= minW)
				{
				starts.Push(runS)
				ends.Push(x)
				}
			runS := -1
			}
		x++
		}
	return starts.MaxIndex() ? starts.MaxIndex() : 0
}

KbBoxes(kind, ByRef bL, ByRef bR, ByRef bT, ByRef bB) {
	global pAqBits, AqW, AqH
	bL := []
	bR := []
	bT := []
	bB := []
	if (!pAqBits or AqW < 120 or AqH < 60)
		return 0
	minW := (kind = "red") ? 24 : 45
	kstep := (kind = "red") ? 3 : 8
	maxW := Round(AqW * 0.45)
	minH := 16
	maxH := 70
	cand := []
	y := 0
	while (y < AqH)
		{
		hits := 0
		roff := y * AqW * 4
		x := 0
		while (x < AqW)
			{
			pv := NumGet(pAqBits + 0, roff + (x*4), "UInt")
			if (KbIsEdge(pv & 0xFF, (pv >> 8) & 0xFF, (pv >> 16) & 0xFF, kind))
				hits++
			x += kstep
			}
		if (hits >= 5)
			cand.Push(y)
		y++
		}
	if (!cand.MaxIndex())
		return 0
	lines := []
	i := 1
	prev := -99
	while (i <= cand.MaxIndex())
		{
		if (cand[i] - prev > 2)
			lines.Push(cand[i])
		prev := cand[i]
		i++
		}
	a := 1
	while (a <= lines.MaxIndex())
		{
		ya := lines[a]
		KbRuns(ya, kind, minW, sa, ea)
		b := a + 1
		while (b <= lines.MaxIndex())
			{
			yb := lines[b]
			gap := yb - ya
			if (gap < minH)
				{
				b++
				continue
				}
			if (gap > maxH)
				break
			KbRuns(yb, kind, minW, sb, eb)
			ia := 1
			while (ia <= sa.MaxIndex())
				{
				if (ea[ia] - sa[ia] > maxW)
					{
					ia++
					continue
					}
				ib := 1
				while (ib <= sb.MaxIndex())
					{
					if (Abs(sa[ia] - sb[ib]) <= 8 and Abs(ea[ia] - eb[ib]) <= 8)
						{
						bL.Push(sa[ia])
						bR.Push(ea[ia])
						bT.Push(ya)
						bB.Push(yb)
						}
					ib++
					}
				ia++
				}
			b++
			}
		a++
		}
	return bL.MaxIndex() ? bL.MaxIndex() : 0
}

KbFind(kind, ByRef fx, ByRef fy, want := "") {
	global AqX0, AqY0
	fx := -1
	fy := -1
	if (!AqGrab())
		return false
	if (!KbBoxes(kind, gL, gR, gT, gB))
		return false
	if (!KbBoxes("red", rL, rR, rT, rB))
		return false
	i := 1
	while (i <= gL.MaxIndex())
		{
		j := 1
		while (j <= rL.MaxIndex())
			{
			if (Abs(gT[i] - rT[j]) <= 5 and Abs(gB[i] - rB[j]) <= 5)
				{
				ok := (kind = "enchant") ? (rL[j] > gR[i]) : (rR[j] < gL[i])
				if (ok)
					{
					if (want = "red")
						{
						fx := AqX0 + ((rL[j] + rR[j]) // 2)
						fy := AqY0 + ((rT[j] + rB[j]) // 2)
						}
					else
						{
						fx := AqX0 + ((gL[i] + gR[i]) // 2)
						fy := AqY0 + ((gT[i] + gB[i]) // 2)
						}
					return true
					}
				}
			j++
			}
		i++
		}
	return false
}

KbWaitFor(kind, ByRef fx, ByRef fy, ms) {
	started := A_TickCount
	Loop
		{
		if (KbFind(kind, fx, fy))
			return true
		if (A_TickCount - started >= ms)
			return false
		sleep 150
		}
}

KbKey(k) {
	if (k = "")
		return false
	SetKeyDelay, 60, 90
	Send, %k%
	SetKeyDelay, -1, -1
	sleep 200
	return true
}

KbSpot(kind, ByRef fx, ByRef fy) {
	global KeeperEnchantX, KeeperEnchantY, KeeperConfirmX, KeeperConfirmY
	if (kind = "enchant")
		{
		if (Round(KeeperEnchantX) > 0 and Round(KeeperEnchantY) > 0)
			{
			fx := Round(KeeperEnchantX)
			fy := Round(KeeperEnchantY)
			return true
			}
		}
	else if (kind = "confirm")
		{
		if (Round(KeeperConfirmX) > 0 and Round(KeeperConfirmY) > 0)
			{
			fx := Round(KeeperConfirmX)
			fy := Round(KeeperConfirmY)
			return true
			}
		}
	return false
}

KbAt(kind, ByRef fx, ByRef fy) {
	if (KbSpot(kind, fx, fy))
		return true
	return KbFind(kind, fx, fy)
}

KbGone(kind, ms) {
	started := A_TickCount
	miss := 0
	Loop
		{
		if (!KbFind(kind, gx, gy))
			{
			miss++
			if (miss >= 2)
				return true
			}
		else
			miss := 0
		if (A_TickCount - started >= ms)
			return false
		sleep 120
		}
}

KbRodOn() {
	global pAqBits, AqW, AqH, AqY0, WindowHeight
	if (!AqGrab())
		return false
	y0 := Round(WindowHeight * 0.923) - AqY0
	y1 := Round(WindowHeight * 0.942) - AqY0
	if (y0 < 0)
		y0 := 0
	if (y1 >= AqH)
		y1 := AqH - 1
	hits := 0
	y := y0
	while (y <= y1)
		{
		roff := y * AqW * 4
		x := 0
		while (x < AqW)
			{
			pv := NumGet(pAqBits + 0, roff + (x*4), "UInt")
			vb := pv & 0xFF
			vg := (pv >> 8) & 0xFF
			vr := (pv >> 16) & 0xFF
			if (vb > 200 and vr > 130 and vb - vg > 90 and vr - vg > 30)
				hits++
			x += 2
			}
		y++
		}
	return (hits >= 40)
}

KbTap(x, y) {
	MouseMove, %x%, %y%
	sleep 180
	Click, Down
	sleep 90
	Click, Up
	sleep 120
	return
}

KbTapSaved(x, y) {
	global RobloxHwnd
	VarSetCapacity(KbSpt, 8, 0)
	NumPut(x, KbSpt, 0, "Int")
	NumPut(y, KbSpt, 4, "Int")
	if (RobloxHwnd)
		DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &KbSpt)
	KbSx := NumGet(KbSpt, 0, "Int")
	KbSy := NumGet(KbSpt, 4, "Int")
	CoordMode, Mouse, Screen
	MouseMove, %KbSx%, %KbSy%
	sleep 180
	Click, Down
	sleep 90
	Click, Up
	sleep 120
	CoordMode, Mouse, Client
	return
}

;====================================================================================================;
;
;====================================================================================================;

AqRegion() {
	global hAqMemDC, hAqScreenDC, hAqBM, pAqBits, AqW, AqH, AqX0, AqY0
	global WindowWidth, WindowHeight
	nx0 := Round(WindowWidth * 0.04)
	ny0 := Round(WindowHeight * 0.33)
	nw := Round(WindowWidth * 0.92)
	nh := Round(WindowHeight * 0.65)
	if (nw < 120 or nh < 60)
		return false
	if (hAqMemDC and nw = AqW and nh = AqH and nx0 = AqX0 and ny0 = AqY0)
		return true
	if (hAqMemDC)
		{
		DllCall("DeleteObject", "Ptr", hAqBM)
		DllCall("DeleteDC", "Ptr", hAqMemDC)
		DllCall("ReleaseDC", "Ptr", 0, "Ptr", hAqScreenDC)
		hAqMemDC := 0
		}
	AqX0 := nx0
	AqY0 := ny0
	AqW := nw
	AqH := nh
	hAqScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
	hAqMemDC := DllCall("CreateCompatibleDC", "Ptr", hAqScreenDC, "Ptr")
	VarSetCapacity(AqBMI, 40, 0)
	NumPut(40, AqBMI, 0, "UInt")
	NumPut(AqW, AqBMI, 4, "Int")
	NumPut(-AqH, AqBMI, 8, "Int")
	NumPut(1, AqBMI, 12, "UShort")
	NumPut(32, AqBMI, 14, "UShort")
	NumPut(0, AqBMI, 16, "UInt")
	hAqBM := DllCall("CreateDIBSection", "Ptr", hAqScreenDC, "Ptr", &AqBMI, "UInt", 0, "Ptr*", pAqBits, "Ptr", 0, "UInt", 0, "Ptr")
	if (!hAqBM)
		{
		hAqMemDC := 0
		return false
		}
	DllCall("SelectObject", "Ptr", hAqMemDC, "Ptr", hAqBM)
	return true
}

AqGrab() {
	global hAqMemDC, hAqScreenDC, AqW, AqH, AqX0, AqY0, RobloxHwnd
	if (!AqRegion() or !RobloxHwnd)
		return false
	RobloxClientRect(RobloxHwnd, awx, awy)
	DllCall("BitBlt", "Ptr", hAqMemDC, "Int", 0, "Int", 0, "Int", AqW, "Int", AqH
		, "Ptr", hAqScreenDC, "Int", awx + AqX0, "Int", awy + AqY0, "UInt", 0x00CC0020)
	return true
}

AqEdge(ry, x) {
	global pAqBits, AqW, AqH
	if (ry < 0 or ry >= AqH or x < 0 or x >= AqW)
		return false
	pv := NumGet(pAqBits + 0, (ry*AqW*4) + (x*4), "UInt")
	vb := pv & 0xFF
	vg := (pv >> 8) & 0xFF
	return (vg >= 240 and vb >= 100 and vb <= 160)
}

AqRowRuns(ry, minW, ByRef starts, ByRef ends) {
	global AqW
	starts := []
	ends := []
	runS := -1
	x := 0
	while (x <= AqW)
		{
		on := (x < AqW) ? AqEdge(ry, x) : false
		if (on and runS < 0)
			runS := x
		else if (!on and runS >= 0)
			{
			if (x - runS >= minW)
				{
				starts.Push(runS)
				ends.Push(x)
				}
			runS := -1
			}
		x++
		}
	return starts.MaxIndex() ? starts.MaxIndex() : 0
}

AqFindAll() {
	global pAqBits, AqW, AqH, AqX0, AqY0
	global AqBtnN, AqBtnCX, AqBtnCY, AqBtnKind, AqBtnW, AqBtnH
	AqBtnN := 0
	AqBtnCX := []
	AqBtnCY := []
	AqBtnKind := []
	AqBtnW := 0
	AqBtnH := 0
	if (!pAqBits or AqW < 120 or AqH < 60)
		return 0

	minW := 55
	maxW := Round(AqW * 0.45)
	minH := 16
	maxH := 96

	cand := []
	y := 0
	while (y < AqH)
		{
		hits := 0
		roff := y * AqW * 4
		x := 0
		while (x < AqW)
			{
			pv := NumGet(pAqBits + 0, roff + (x*4), "UInt")
			vb := pv & 0xFF
			if (vb >= 100 and vb <= 160 and ((pv >> 8) & 0xFF) >= 240)
				hits++
			x += 8
			}
		if (hits >= 6)
			cand.Push(y)
		y++
		}
	if (!cand.MaxIndex())
		return 0

	lines := []
	i := 1
	prev := -99
	while (i <= cand.MaxIndex())
		{
		if (cand[i] - prev > 2)
			lines.Push(cand[i])
		prev := cand[i]
		i++
		}

	used := {}
	a := 1
	while (a <= lines.MaxIndex())
		{
		ya := lines[a]
		AqRowRuns(ya, minW, sa, ea)
		b := a + 1
		while (b <= lines.MaxIndex())
			{
			yb := lines[b]
			gap := yb - ya
			if (gap < minH)
				{
				b++
				continue
				}
			if (gap > maxH)
				break
			AqRowRuns(yb, minW, sb, eb)
			ia := 1
			while (ia <= sa.MaxIndex())
				{
				wA := ea[ia] - sa[ia]
				if (wA > maxW)
					{
					ia++
					continue
					}
				ib := 1
				while (ib <= sb.MaxIndex())
					{
					if (Abs(sa[ia] - sb[ib]) <= 6 and Abs(ea[ia] - eb[ib]) <= 6)
						{
						key := Round((sa[ia] + ea[ia]) / 2) . "_" . ya
						if (!used.HasKey(key))
							{
							used[key] := 1
							AqAddBtn(sa[ia], ea[ia], ya, yb)
							}
						}
					ib++
					}
				ia++
				}
			b++
			}
		a++
		}
	AqSortBtns()
	return AqBtnN
}

AqRemember() {
	global AqBtnN, AqBtnCX, AqBtnCY, AqHoverX, AqHoverY, AqHoverOk
	if (AqBtnN >= 1)
		{
		AqHoverX := AqBtnCX[1]
		AqHoverY := AqBtnCY[1]
		AqHoverOk := true
		}
}

AqShiftBetween(ox, on, nx, nn, pitch) {
	if (on < 1 or nn < 1 or pitch < 20)
		return 0
	lo := 3
	hi := Round(pitch * 0.92)
	ds := []
	i := 1
	while (i <= on)
		{
		j := 1
		while (j <= nn)
			{
			d := ox[i] - nx[j]
			if (d >= lo and d <= hi)
				ds.Push(d)
			j++
			}
		i++
		}
	n := ds.MaxIndex()
	if (!n)
		return pitch // 4
	i := 2
	while (i <= n)
		{
		v := ds[i]
		j := i - 1
		while (j >= 1 and ds[j] > v)
			{
			ds[j+1] := ds[j]
			j--
			}
		ds[j+1] := v
		i++
		}
	return ds[(n // 2) + 1]
}

AqAddBtn(s, e, ya, yb) {
	global pAqBits, AqW, AqX0, AqY0
	global AqBtnN, AqBtnCX, AqBtnCY, AqBtnKind, AqBtnW, AqBtnH
	sg := 0
	sn := 0
	x := s
	while (x < e)
		{
		pv := NumGet(pAqBits + 0, (ya*AqW*4) + (x*4), "UInt")
		vb := pv & 0xFF
		vg := (pv >> 8) & 0xFF
		vr := (pv >> 16) & 0xFF
		if (vg >= 240 and vb >= 100 and vb <= 160)
			{
			sg := sg + (vg - vr)
			sn++
			}
		x++
		}
	if (sn < 12)
		return
	gr := sg // sn
	AqBtnN++
	AqBtnCX.Push(AqX0 + ((s + e) // 2))
	AqBtnCY.Push(AqY0 + ((ya + yb) // 2))
	AqBtnKind.Push((gr > 60) ? "buy" : "use")
	if (e - s > AqBtnW)
		AqBtnW := e - s
	if (yb - ya > AqBtnH)
		AqBtnH := yb - ya
}

AqSortBtns() {
	global AqBtnN, AqBtnCX, AqBtnCY, AqBtnKind
	i := 2
	while (i <= AqBtnN)
		{
		j := i
		while (j > 1 and AqBtnCX[j-1] > AqBtnCX[j])
			{
			t := AqBtnCX[j-1]
			AqBtnCX[j-1] := AqBtnCX[j]
			AqBtnCX[j] := t
			t := AqBtnCY[j-1]
			AqBtnCY[j-1] := AqBtnCY[j]
			AqBtnCY[j] := t
			t := AqBtnKind[j-1]
			AqBtnKind[j-1] := AqBtnKind[j]
			AqBtnKind[j] := t
			j--
			}
		i++
		}
}

AqScan() {
	global AqBtnN
	if (!AqGrab())
		return 0
	AqFindAll()
	AqRemember()
	return AqBtnN
}

AqPanelOpen() {
	return (AqScan() > 0)
}

AqPanelSure() {
	tries := 0
	while (tries < 3)
		{
		tries++
		if (AqScan() > 0)
			return true
		sleep 150
		}
	return false
}

AqWheel(n, dir) {
	global AqBtnN, AqHoverX, AqHoverY, AqHoverOk
	if (AqBtnN < 1 and !AqHoverOk)
		{
		if (AqScan() < 1)
			return false
		}
	if (!AqHoverOk)
		return false
	hx := AqHoverX
	hy := AqHoverY
	MouseMove, hx, hy
	sleep 60
	Loop, %n%
		{
		if (dir > 0)
			Click, WheelDown
		else
			Click, WheelUp
		sleep 30
		}
	sleep 130
	return true
}

AqRecoverRow() {
	global WindowWidth, WindowHeight, AqHoverX, AqHoverY, AqHoverOk
	AqHoverX := Round(WindowWidth * 0.50)
	AqHoverY := Round(WindowHeight * 0.62)
	AqHoverOk := true
	spent := 0
	Loop, 6
		{
		if (!AqWheel(5, -1))
			break
		spent := spent + 5
		if (AqScan() >= 1)
			return true
		}
	if (spent > 0)
		AqWheel(spent, 1)
	AqHoverOk := false
	return false
}

AqWaitPanel(want) {
	global AquariumOpenDelay
	started := A_TickCount
	cap := AquariumOpenDelay + 3000
	Loop
		{
		sleep 150
		now := (AqScan() > 0) ? 1 : 0
		if (now = want)
			return true
		if (A_TickCount - started >= cap)
			return false
		}
}

AqTap(x, y) {
	MouseMove, %x%, %y%
	sleep 55
	Click
	return
}

AqLeftX() {
	global AqBtnN, AqBtnCX
	return (AqBtnN >= 1) ? AqBtnCX[1] : -99999
}

AqScrollHome() {
	global AquariumScrollSteps, AqBtnN
	tries := 0
	same := 0
	last := -99999
	while (tries < 20)
		{
		tries++
		if (!AqWheel(AquariumScrollSteps, -1))
			return false
		AqScan()
		cur := AqLeftX()
		if (AqBtnN >= 1 and cur = last)
			{
			same++
			if (same >= 1)
				return true
			}
		else
			same := 0
		last := cur
		}
	return true
}

AqMeasurePitch() {
	global AqBtnN, AqBtnCX, AqCardPitch, AqBtnW
	AqCardPitch := 0
	if (AqScan() < 1)
		return false
	if (AqBtnN >= 2)
		{
		best := 0
		i := 2
		while (i <= AqBtnN)
			{
			d := AqBtnCX[i] - AqBtnCX[i-1]
			if (d > best)
				best := d
			i++
			}
		AqCardPitch := best
		}
	if (AqCardPitch < 20)
		AqCardPitch := Round(AqBtnW * 1.15)
	return (AqCardPitch >= 20)
}

NoiseIsCore(pv, cB, cG, cR, ctol) {
	vb := pv & 0xFF
	vg := (pv >> 8) & 0xFF
	vr := (pv >> 16) & 0xFF
	if (Abs(vb - cB) <= ctol and Abs(vg - cG) <= ctol and Abs(vr - cR) <= ctol)
		return true
	if (vg < 34 or vg > 104)
		return false
	if (vr > 52 or vb > 76)
		return false
	if (vg < vr + 10 or vg < vb + 4)
		return false
	vl := (vr + vg + vb) // 3
	if (vl < 14 or vl > 74)
		return false
	return true
}

NfNow() {
	global NfFakeT, QpcFreq
	if (NfFakeT)
		return NfFakeT
	DllCall("QueryPerformanceCounter", "Int64*", t)
	return t
}

NfLoadBlob(hex) {
	if (A_PtrSize != 8)
		return 0
	n := StrLen(hex) // 2
	p := DllCall("VirtualAlloc", "Ptr", 0, "Ptr", n, "UInt", 0x3000, "UInt", 0x04, "Ptr")
	if (!p)
		return 0
	Loop, %n%
		NumPut("0x" . SubStr(hex, 2 * A_Index - 1, 2), p + 0, A_Index - 1, "UChar")
	if (!DllCall("VirtualProtect", "Ptr", p, "Ptr", n, "UInt", 0x20, "UIntP", oldProt))
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	return p
}

NfNativeInit() {
	global NfNativeReady, pNfDiffRow, pNfIconHist
	static NfDiffHex := "5356575541544155415641574889CE4889D7418B5904498B691031C04531DB41BCFFFFFFFF41BDFFFFFFFF4439C00F8DAE000000440FB636440FB63F4529FE4585F6790341F7DE4589F2440FB67601440FB67F014529FE4585F6790341F7DE4501F2440FB67602440FB67F024529FE4585F6790341F7DE4501F241D1E34183E30F453B117E044183CB014589DF4183E7014589DE41D1EE4183E6014501F74589DE41C1EE024183E6014501F74589DE41C1EE034183E6014501F74183FF037C154183FC007D0C4189C44183EC0379034531E44189C5FFC04801DE4801DFE949FFFFFF4183FC000F8C8C0000004489E0480FAFC34889CE4801C64889D74801C74531D24531DB31D24489E04439E80F8F48000000440FB636440FB67E010FB64E024501F34501FB4101CB4439F17D034489F14129CF4501FA440FB6374401F2440FB677014401F2440FB677024401F2FFC04801DE4801DFE9AFFFFFFF4489650044896D044489550844895D0C895510B801000000E90200000031C0415F415E415D415C5D5F5E5BC3"
	static NfIconHex := "535657554154415541564157418B19418B69044531ED4183FD030F8DE8000000498B41104589EF440FAFFA41C1E7024889C74C01FF4989FA4189D7456BFF0C4D01FA4531F6453B710C0F8DB10000004489E8410FAF410C4401F0410341080FAFC2C1E0024889CE4801C64531DB41BCFFFFFFFF4139D30F8D5B0000000FB60639D87C200FB6460139D87C180FB6460239D87C104283049F014183FC007D2D4589DCEB284183FC007C224489D84429E039E87C124589E74539DF7D0A438304BA0141FFC7EBF141BCFFFFFFFF41FFC34883C604E99CFFFFFF4183FC007C1B89D04429E039E87C124589E74139D77D0A438304BA0141FFC7EBF141FFC6E945FFFFFF41FFC5E90EFFFFFF415F415E415D415C5D5F5E5BC3"
	if (NfNativeReady)
		return
	NfNativeReady := true
	pNfDiffRow := 0
	pNfIconHist := 0
	p1 := NfLoadBlob(NfDiffHex)
	p2 := NfLoadBlob(NfIconHex)
	VarSetCapacity(prm, 24, 0)
	VarSetCapacity(c1, 40 * 8, 0)
	VarSetCapacity(r1, 40 * 8, 0)
	Loop, 40
		{
		v := Mod(A_Index * 7, 200)
		o := (A_Index - 1) * 8
		NumPut(v, c1, o, "UChar"), NumPut(v + 3, c1, o + 1, "UChar"), NumPut(v + 1, c1, o + 2, "UChar")
		NumPut(v, r1, o, "UChar"), NumPut(v + 3, r1, o + 1, "UChar"), NumPut(v + 1, r1, o + 2, "UChar")
		if (A_Index >= 11 and A_Index <= 20)
			NumPut(v + 90, r1, o, "UChar")
		}
	VarSetCapacity(o1, 24, 0)
	VarSetCapacity(o2, 24, 0)
	NumPut(36, prm, 0, "Int"), NumPut(8, prm, 4, "Int")
	NumPut(&o1, prm, 16, "Int64")
	rvN := p1 ? DllCall(p1, "Ptr", &c1, "Ptr", &r1, "Int", 40, "Ptr", &prm, "Int") : -9
	NumPut(&o2, prm, 16, "Int64")
	rvA := NfDiffRowAhk(&c1, &r1, 40, &prm)
	ok1 := (p1 != 0 and rvN = rvA and rvA = 1)
	Loop, 5
		if (NumGet(o1, (A_Index - 1) * 4, "Int") != NumGet(o2, (A_Index - 1) * 4, "Int"))
			ok1 := false
	if (ok1)
		pNfDiffRow := p1
	w := 30
	h := 12
	VarSetCapacity(img, w * h * 4, 0)
	Loop, % w * h
		{
		x := Mod(A_Index - 1, w)
		y := (A_Index - 1) // w
		v := ((x >= 8 and x <= 18 and y >= 3 and y <= 9) or (x = 24 and y >= 2)) ? 230 : 40
		o := (A_Index - 1) * 4
		NumPut(v, img, o, "UChar"), NumPut(v, img, o + 1, "UChar"), NumPut(v, img, o + 2, "UChar")
		}
	VarSetCapacity(h1, w * 6 * 4, 0)
	VarSetCapacity(h2, w * 6 * 4, 0)
	NumPut(200, prm, 0, "Int"), NumPut(5, prm, 4, "Int"), NumPut(3, prm, 8, "Int"), NumPut(3, prm, 12, "Int")
	NumPut(&h1, prm, 16, "Int64")
	if (p2)
		DllCall(p2, "Ptr", &img, "Int", w, "Int", h, "Ptr", &prm)
	NumPut(&h2, prm, 16, "Int64")
	NfIconHistAhk(&img, w, h, &prm)
	ok2 := (p2 != 0 and NumGet(h2, 12 * 4, "Int") = 3 and NumGet(h2, (3 * w + 12) * 4, "Int") = 3 and NumGet(h2, (3 * w + 24) * 4, "Int") = 0)
	Loop, % w * 6
		if (NumGet(h1, (A_Index - 1) * 4, "Int") != NumGet(h2, (A_Index - 1) * 4, "Int"))
			ok2 := false
	if (ok2)
		pNfIconHist := p2
}

NfDiffRowAhk(pCur, pRef, n, pPrm) {
	T := NumGet(pPrm + 0, 0, "Int")
	step := NumGet(pPrm + 0, 4, "Int")
	pOut := NumGet(pPrm + 0, 16, "Int64")
	sr := 0
	first := -1
	last := -1
	i := 0
	while (i < n)
		{
		o := i * step
		d := Abs(NumGet(pCur + 0, o, "UChar") - NumGet(pRef + 0, o, "UChar")) + Abs(NumGet(pCur + 0, o + 1, "UChar") - NumGet(pRef + 0, o + 1, "UChar")) + Abs(NumGet(pCur + 0, o + 2, "UChar") - NumGet(pRef + 0, o + 2, "UChar"))
		sr := ((sr << 1) & 0xF) | ((d > T) ? 1 : 0)
		if (((sr & 1) + ((sr >> 1) & 1) + ((sr >> 2) & 1) + ((sr >> 3) & 1)) >= 3)
			{
			if (first < 0)
				first := (i >= 3) ? (i - 3) : 0
			last := i
			}
		i++
		}
	if (first < 0)
		return 0
	tint := 0
	sl := 0
	slr := 0
	j := first
	while (j <= last)
		{
		o := j * step
		cb := NumGet(pCur + 0, o, "UChar"), cg := NumGet(pCur + 0, o + 1, "UChar"), cr := NumGet(pCur + 0, o + 2, "UChar")
		tint += cg - ((cb > cr) ? cb : cr)
		sl += cb + cg + cr
		slr += NumGet(pRef + 0, o, "UChar") + NumGet(pRef + 0, o + 1, "UChar") + NumGet(pRef + 0, o + 2, "UChar")
		j++
		}
	NumPut(first, pOut + 0, 0, "Int"), NumPut(last, pOut + 0, 4, "Int"), NumPut(tint, pOut + 0, 8, "Int"), NumPut(sl, pOut + 0, 12, "Int"), NumPut(slr, pOut + 0, 16, "Int")
	return 1
}

NfIconHistAhk(pBits, w, h, pPrm) {
	thr := NumGet(pPrm + 0, 0, "Int")
	minrun := NumGet(pPrm + 0, 4, "Int")
	y0 := NumGet(pPrm + 0, 8, "Int")
	rpb := NumGet(pPrm + 0, 12, "Int")
	pOut := NumGet(pPrm + 0, 16, "Int64")
	band := 0
	while (band < 3)
		{
		pRaw := pOut + band * w * 4
		pSol := pOut + (3 + band) * w * 4
		r := 0
		while (r < rpb)
			{
			y := y0 + band * rpb + r
			q := pBits + y * w * 4
			runS := -1
			x := 0
			while (x < w)
				{
				o := x * 4
				wh := (NumGet(q + 0, o, "UChar") >= thr and NumGet(q + 0, o + 1, "UChar") >= thr and NumGet(q + 0, o + 2, "UChar") >= thr)
				if (wh)
					{
					NumPut(NumGet(pRaw + 0, o, "Int") + 1, pRaw + 0, o, "Int")
					if (runS < 0)
						runS := x
					}
				else if (runS >= 0)
					{
					if (x - runS >= minrun)
						{
						k := runS
						while (k < x)
							{
							NumPut(NumGet(pSol + 0, k * 4, "Int") + 1, pSol + 0, k * 4, "Int")
							k++
							}
						}
					runS := -1
					}
				x++
				}
			if (runS >= 0 and w - runS >= minrun)
				{
				k := runS
				while (k < w)
					{
					NumPut(NumGet(pSol + 0, k * 4, "Int") + 1, pSol + 0, k * 4, "Int")
					k++
					}
				}
			r++
			}
		band++
		}
}

NoiseWarnKind() {
	global pNoteBits, NoteW, NoteH, FishBarLeft, NoteTop, WindowWidth, WindowHeight, QpcFreq
	global NoiseWNow, NfRing, NfRingT, NfRingN, NfRingIdx, NfRowBytes, NfN, NfKS
	global NfNativeReady, NfLatchKind, NfLatchT, NfWhy
	NoiseWNow := ""
	if (!pNoteBits or NoteH < 80 or NoteW < 100)
		return ""
	if (!NfNativeReady)
		NfNativeInit()
	if (!IsObject(NfKS))
		NfKS := [-0.9, -0.8, -0.6, -0.4, -0.2, 0.0, 0.2, 0.4, 0.6, 0.8, 0.9]
	cx := (WindowWidth * 0.5) - FishBarLeft
	cy := (WindowHeight * 0.52) - NoteTop
	R := WindowHeight * 0.139
	x0 := Round(cx - 1.7 * R)
	x1 := Round(cx + 1.7 * R)
	if (x0 < 0)
		x0 := 0
	if (x1 > NoteW - 1)
		x1 := NoteW - 1
	n := (x1 - x0) // 2
	if (n < 60)
		return ""
	rowBytes := n * 8
	if (NfRowBytes != rowBytes or !IsObject(NfRingT))
		{
		NfRowBytes := rowBytes
		VarSetCapacity(NfRing, 32 * 11 * rowBytes, 0)
		NfRingT := []
		NfRingN := 0
		NfRingIdx := 0
		NfLatchKind := ""
		NfLatchT := 0
		}
	now := NfNow()
	slot := NfRingIdx
	if (NfRingN > 0)
		{
		prevSlot := Mod(slot + 31, 32)
		if (((now - NfRingT[prevSlot]) / QpcFreq) < 0.040)
			slot := prevSlot
		}
	i := 0
	while (i < 11)
		{
		y := Round(cy + R * NfKS[i + 1])
		if (y < 0)
			y := 0
		if (y > NoteH - 1)
			y := NoteH - 1
		DllCall("RtlMoveMemory", "Ptr", &NfRing + ((slot * 11 + i) * rowBytes), "Ptr", pNoteBits + ((y * NoteW + x0) * 4), "Ptr", rowBytes)
		i++
		}
	if (slot = NfRingIdx)
		{
		NfRingT[slot] := now
		NfRingIdx := Mod(slot + 1, 32)
		if (NfRingN < 32)
			NfRingN := NfRingN + 1
		}
	kind := NfSingle(strong, weak)
	if (kind != "")
		NfWhy := "single " . kind
	for ri, lo in [0.12, 0.80]
		{
		if (kind != "")
			break
		ref := -1
		s := 0
		while (s < NfRingN)
			{
			if (s != slot)
				{
				age := (now - NfRingT[s]) / QpcFreq
				if (age >= lo and age <= lo + 0.45 and (ref < 0 or NfRingT[s] > NfRingT[ref]))
					ref := s
				}
			s++
			}
		if (ref < 0)
			continue
		kind := NfClassify(slot, ref, n, R, cx - x0, strong)
		if (kind != "")
			break
		}
	if (kind = "")
		return ""
	if (weak)
		{
		if (NfLatchKind != kind or ((now - NfLatchT) / QpcFreq) > 0.4)
			return ""
		NfLatchT := now
		NoiseWNow := kind
		return kind
		}
	latched := strong or (NfLatchKind = kind and ((now - NfLatchT) / QpcFreq) <= 0.4)
	NfLatchKind := kind
	NfLatchT := now
	if (!latched)
		return ""
	NoiseWNow := kind
	return kind
}

NfClassify(slot, ref, n, R, cxs, ByRef strong) {
	global NfRing, NfRowBytes, NfKS, pNfDiffRow, NfPrm, NfOut, NfWhy, NfPrmBuf, NfOutBuf
	strong := false
	if (!NfPrm)
		{
		VarSetCapacity(NfPrmBuf, 24, 0)
		VarSetCapacity(NfOutBuf, 24, 0)
		NfPrm := &NfPrmBuf
		NfOut := &NfOutBuf
		}
	NumPut(36, NfPrm + 0, 0, "Int"), NumPut(8, NfPrm + 0, 4, "Int"), NumPut(NfOut, NfPrm + 0, 16, "Int64")
	w := []
	fl := []
	fr := []
	gchg := 0
	tint := 0
	sl := 0
	slr := 0
	cnt := 0
	mA := Round((cxs - 1.2 * R) / 2)
	mB := Round((cxs + 1.2 * R) / 2)
	lA := 0
	lB := Round((cxs - 1.25 * R) / 2)
	rA := Round((cxs + 1.25 * R) / 2)
	rB := n - 1
	if (mA < 0)
		mA := 0
	if (mB > n - 1)
		mB := n - 1
	if (lB < 4 or rB - rA < 4 or mB - mA < 20)
		return ""
	k := 0
	while (k < 11)
		{
		pc := &NfRing + ((slot * 11 + k) * NfRowBytes)
		pr := &NfRing + ((ref * 11 + k) * NfRowBytes)
		for mi, mo in [lA, rA]
			{
			mn := (mo = lA) ? (lB - lA + 1) : (rB - rA + 1)
			if (pNfDiffRow)
				rv := DllCall(pNfDiffRow, "Ptr", pc + mo * 8, "Ptr", pr + mo * 8, "Int", mn, "Ptr", NfPrm, "Int")
			else
				rv := NfDiffRowAhk(pc + mo * 8, pr + mo * 8, mn, NfPrm)
			if (rv and NumGet(NfOut + 0, 4, "Int") - NumGet(NfOut + 0, 0, "Int") >= 4)
				{
				gchg := gchg + 1
				break
				}
			}
		if (pNfDiffRow)
			rv := DllCall(pNfDiffRow, "Ptr", pc + mA * 8, "Ptr", pr + mA * 8, "Int", mB - mA + 1, "Ptr", NfPrm, "Int")
		else
			rv := NfDiffRowAhk(pc + mA * 8, pr + mA * 8, mB - mA + 1, NfPrm)
		if (rv)
			{
			a := mA + NumGet(NfOut + 0, 0, "Int")
			b := mA + NumGet(NfOut + 0, 4, "Int")
			w[k + 1] := (b - a) * 2 / R
			fl[k + 1] := a
			fr[k + 1] := b
			tint += NumGet(NfOut + 0, 8, "Int")
			sl += NumGet(NfOut + 0, 12, "Int")
			slr += NumGet(NfOut + 0, 16, "Int")
			cnt += b - a + 1
			}
		else
			{
			w[k + 1] := 0
			fl[k + 1] := -1
			fr[k + 1] := -1
			}
		k++
		}
	if (cnt < 1)
		return ""
	if (gchg >= 5)
		{
		if ((sl - slr) / (cnt * 3) > -6)
			return ""
		tok := 0
		bok := 0
		Loop, 3
			{
			if (w[A_Index] <= 1.5)
				tok += 1
			if (w[A_Index + 8] >= 1.9 and w[A_Index + 8] <= 2.3)
				bok += 1
			}
		if (tok < 2 or bok < 2)
			return ""
		}
	shape := NfShape(w)
	gm := tint / cnt
	dl := (sl - slr) / (cnt * 3)
	if (shape = "" and gm >= 40)
		{
		gok := 0
		for i, v in [w[4], w[5], w[6], w[7], w[8]]
			if (v >= 1.5 and v <= 2.4)
				gok := gok + 1
		if (gok >= 3)
			shape := "CIR"
		}
	if (shape = "")
		return ""
	kind := ""
	if (shape = "CIR" and gm >= 25)
		{
		kind := "GREEN"
		strong := (gm >= 45)
		}
	else if (shape = "SQ" and dl >= 10)
		{
		kind := "WHITE"
		strong := (dl >= 20)
		}
	else if (shape = "TRI" and dl <= -6)
		{
		kind := "BLACK"
		strong := (dl <= -15)
		}
	if (kind = "")
		return ""
	if (gchg >= 5)
		{
		if (kind != "BLACK")
			{
			strong := false
			return ""
			}
		gext := 0
		k := 0
		while (k < 11)
			{
			pc := &NfRing + ((slot * 11 + k) * NfRowBytes)
			pr := &NfRing + ((ref * 11 + k) * NfRowBytes)
			for mi, mo in [lA, rA]
				{
				mn := (mo = lA) ? (lB - lA + 1) : (rB - rA + 1)
				if (pNfDiffRow)
					rv := DllCall(pNfDiffRow, "Ptr", pc + mo * 8, "Ptr", pr + mo * 8, "Int", mn, "Ptr", NfPrm, "Int")
				else
					rv := NfDiffRowAhk(pc + mo * 8, pr + mo * 8, mn, NfPrm)
				if (rv and (NumGet(NfOut + 0, 4, "Int") - NumGet(NfOut + 0, 0, "Int") + 1) * 2 >= mn)
					{
					gext := gext + 1
					break
					}
				}
			k++
			}
		if (gext >= 5)
			{
			strong := false
			return ""
			}
		}
	if (kind = "BLACK")
		{
		dk := 0
		tot := 0
		for i, yv in [-0.2, 0.0, 0.2, 0.4, 0.6]
			{
			hw := 0.40 + 0.6 * yv
			pc := &NfRing + ((slot * 11 + i + 3) * NfRowBytes)
			pr := &NfRing + ((ref * 11 + i + 3) * NfRowBytes)
			for j2, sg in [-1, 1]
				{
				ja := Round((cxs + sg * 0.2 * R) / 2)
				jb := Round((cxs + sg * hw * R) / 2)
				j := (ja < jb) ? ja : jb
				je := (ja < jb) ? jb : ja
				while (j <= je)
					{
					o := j * 8
					sc := NumGet(pc + 0, o, "UChar") + NumGet(pc + 0, o + 1, "UChar") + NumGet(pc + 0, o + 2, "UChar")
					sr := NumGet(pr + 0, o, "UChar") + NumGet(pr + 0, o + 1, "UChar") + NumGet(pr + 0, o + 2, "UChar")
					tot += 1
					if (sr - sc >= 36 and sc * 5 <= sr * 4)
						dk += 1
					j += 2
					}
				}
			}
		if (tot < 1 or dk * 10 < tot * 6)
			{
			strong := false
			return ""
			}
		}
	okr := 0
	k := 0
	while (k < 11)
		{
		a := fl[k + 1]
		b := fr[k + 1]
		if (a >= 0 and b - a >= 4)
			{
			pc := &NfRing + ((slot * 11 + k) * NfRowBytes)
			firstHit := -1
			lastHit := -1
			j := a
			while (j <= b)
				{
				o := j * 8
				pb := NumGet(pc + 0, o, "UChar"), pg := NumGet(pc + 0, o + 1, "UChar"), prr := NumGet(pc + 0, o + 2, "UChar")
				mx := (pb > pg) ? pb : pg
				if (prr > mx)
					mx := prr
				mn := (pb < pg) ? pb : pg
				if (prr < mn)
					mn := prr
				if (kind = "BLACK")
					hit := (mx <= 95)
				else if (kind = "WHITE")
					hit := (mn >= 200 and mx - mn <= 40)
				else
					hit := (pg >= 150 and pg - ((pb > prr) ? pb : prr) >= 50)
				if (hit)
					{
					if (firstHit < 0)
						firstHit := j
					lastHit := j
					}
				j++
				}
			if (firstHit >= 0 and (firstHit - a) <= 0.35 * (b - a) and (b - lastHit) <= 0.35 * (b - a))
				okr := okr + 1
			}
		k++
		}
	if (okr < 5)
		{
		strong := false
		return ""
		}
	NfWhy := shape . " g" . Round(gm) . " dL" . Round(dl)
	return kind
}

NfShape(w) {
	global NfKS
	sq := 0
	Loop, 11
		if (w[A_Index] >= 1.9 and w[A_Index] <= 2.3)
			sq := sq + 1
	if (sq >= 9)
		return "SQ"
	cen := [w[4], w[5], w[6], w[7], w[8]]
	cok := 0
	for i, v in cen
		if (v >= 1.75 and v <= 2.3)
			cok := cok + 1
	cmed := NfMedian(cen)
	tnar := (w[1] >= 0.7 and w[1] <= 1.85 and w[2] >= 0.7 and w[2] <= 1.85 and cmed - (w[1] + w[2]) / 2 >= 0.3)
	bnar := (w[10] >= 0.7 and w[10] <= 1.85 and w[11] >= 0.7 and w[11] <= 1.85 and cmed - (w[10] + w[11]) / 2 >= 0.3)
	if (cok >= 3 and (tnar or bnar))
		return "CIR"
	tok := 0
	for i, v in [w[1], w[2], w[3]]
		if (v <= 1.5)
			tok := tok + 1
	bok := 0
	for i, v in [w[9], w[10], w[11]]
		if (v >= 1.9 and v <= 2.3)
			bok := bok + 1
	upm := NfMedian([w[4], w[5]])
	dnm := NfMedian([w[7], w[8]])
	topm := NfMedian([w[1], w[2], w[3]])
	botm := NfMedian([w[9], w[10], w[11]])
	if (tok >= 2 and bok >= 2 and dnm - upm >= 0.15 and botm - topm >= 0.6)
		return "TRI"
	return ""
}

NfMedian(arr) {
	a := []
	for i, v in arr
		a.Push(v)
	nA := a.Length()
	i := 1
	while (i < nA)
		{
		j := i + 1
		while (j <= nA)
			{
			if (a[j] < a[i])
				{
				t := a[i]
				a[i] := a[j]
				a[j] := t
				}
			j++
			}
		i++
		}
	if (Mod(nA, 2) = 1)
		return a[(nA + 1) // 2]
	return (a[nA // 2] + a[nA // 2 + 1]) / 2
}

NfSingle(ByRef strong, ByRef weak) {
	global pNoteBits, NoteW, NoteH, FishBarLeft, NoteTop, WindowWidth, WindowHeight, NfSP, NfSPR
	strong := false
	weak := false
	if (!pNoteBits or NoteH < 80 or NoteW < 100)
		return ""
	R := WindowHeight * 0.139
	cx := (WindowWidth * 0.5) - FishBarLeft
	cy := (WindowHeight * 0.52) - NoteTop
	if (!IsObject(NfSP) or NfSPR != R)
		NfBuildPts(R)
	gi := 0
	for i, p in NfSP.disc
		gi += NfIsGreen(cx + p[1], cy + p[2])
	gi := gi / NfSP.disc.Length()
	if (gi >= 0.7)
		{
		ge := 0
		for i, p in NfSP.edge
			ge += NfIsGreen(cx + p[1], cy + p[2])
		if (ge <= 1)
			{
			strong := (gi >= 0.85)
			return "GREEN"
			}
		}
	wi := 0
	li := 0
	for i, p in NfSP.sq
		{
		v := NfPx(cx + p[1], cy + p[2])
		pb := v & 0xFF, pg := (v >> 8) & 0xFF, pr := (v >> 16) & 0xFF
		l := (pb + pg + pr) / 3
		li += l
		mx := (pb > pg) ? pb : pg
		if (pr > mx)
			mx := pr
		mn := (pb < pg) ? pb : pg
		if (pr < mn)
			mn := pr
		if (l >= 130 and mx - mn <= 50)
			wi += 1
		}
	nS := NfSP.sq.Length()
	li := li / nS
	if (wi / nS >= 0.85)
		{
		lo := 0
		wo := 0
		for i, p in NfSP.sqo
			{
			v := NfPx(cx + p[1], cy + p[2])
			pb := v & 0xFF, pg := (v >> 8) & 0xFF, pr := (v >> 16) & 0xFF
			l := (pb + pg + pr) / 3
			lo += l
			mx := (pb > pg) ? pb : pg
			if (pr > mx)
				mx := pr
			mn := (pb < pg) ? pb : pg
			if (pr < mn)
				mn := pr
			if (l >= 130 and mx - mn <= 50)
				wo += 1
			}
		nO := NfSP.sqo.Length()
		lo := lo / nO
		if (li - lo >= 40 and wo / nO <= 0.5)
			{
			gc := 0
			gs := 0
			for i, yv in [-0.40, -0.30, -0.20]
				{
				gc += NfLum(cx, cy + yv * R)
				gs += NfLum(cx - 0.25 * R, cy + yv * R) + NfLum(cx + 0.25 * R, cy + yv * R)
				}
			if (gs / 6 - gc / 3 >= 12)
				strong := (li - lo >= 80)
			else
				weak := true
			return "WHITE"
			}
		}
	ki := 0
	m := 0
	for i, p in NfSP.tri
		{
		l := NfLum(cx + p[1], cy + p[2])
		m += l
		if (l <= 110)
			ki += 1
		}
	nT := NfSP.tri.Length()
	m := m / nT
	if (ki / nT >= 0.85)
		{
		tout := 0
		for i, p in NfSP.tout
			tout += NfLum(cx + p[1], cy + p[2])
		tout := tout / NfSP.tout.Length()
		sadd := (m * 0.5 > 20) ? m * 0.5 : 20
		if (sadd > 40)
			sadd := 40
		if ((tout >= 50 and m <= 0.70 * tout) or (tout >= 15 and m <= 0.5 * tout))
			{
			side := 0
			for i, p in NfSP.side
				if (NfLum(cx + p[1], cy + p[2]) >= m + sadd)
					side += 1
			corn := 0
			for i, p in NfSP.corn
				if (NfLum(cx + p[1], cy + p[2]) <= 110)
					corn += 1
			if (side >= 4 and corn >= 3)
				{
				gl := 0
				for i, p in NfSP.glyph
					if (NfLum(cx + p[1], cy + p[2]) >= m + 30)
						gl += 1
				if (gl >= 4)
					{
					strong := (m <= 0.55 * tout or (side >= 5 and m <= 0.70 * tout))
					return "BLACK"
					}
				}
			}
		}
	return ""
}

NfPx(x, y) {
	global pNoteBits, NoteW, NoteH
	xx := Round(x)
	yy := Round(y)
	if (xx < 0)
		xx := 0
	if (xx > NoteW - 1)
		xx := NoteW - 1
	if (yy < 0)
		yy := 0
	if (yy > NoteH - 1)
		yy := NoteH - 1
	return NumGet(pNoteBits + 0, ((yy * NoteW) + xx) * 4, "UInt")
}

NfLum(x, y) {
	v := NfPx(x, y)
	return ((v & 0xFF) + ((v >> 8) & 0xFF) + ((v >> 16) & 0xFF)) / 3
}

NfIsGreen(x, y) {
	v := NfPx(x, y)
	pb := v & 0xFF, pg := (v >> 8) & 0xFF, pr := (v >> 16) & 0xFF
	return (pg >= 110 and pg - pr >= 60 and pg - pb >= 15) ? 1 : 0
}

NfBuildPts(R) {
	global NfSP, NfSPR
	NfSPR := R
	NfSP := {disc: [], edge: [], sq: [], sqo: [], tri: [], side: [], corn: [], tout: [], glyph: []}
	yy := -0.8
	while (yy <= 0.81)
		{
		xx := -0.8
		while (xx <= 0.81)
			{
			if (xx * xx + yy * yy <= 0.7225 and Abs(xx) > 0.12)
				NfSP.disc.Push([xx * R, yy * R])
			xx += 0.2
			}
		yy += 0.2
		}
	a := 0
	while (a < 8)
		{
		NfSP.edge.Push([1.12 * R * Cos(a * 0.7853981634), 1.12 * R * Sin(a * 0.7853981634)])
		a++
		}
	yy := -0.75
	while (yy <= 0.76)
		{
		xx := -0.75
		while (xx <= 0.76)
			{
			if (Abs(xx) > 0.15)
				NfSP.sq.Push([xx * R, yy * R])
			xx += 0.25
			}
		yy += 0.25
		}
	v := -0.9
	while (v <= 0.91)
		{
		NfSP.sqo.Push([-1.25 * R, v * R]), NfSP.sqo.Push([1.25 * R, v * R]), NfSP.sqo.Push([v * R, -1.25 * R]), NfSP.sqo.Push([v * R, 1.25 * R])
		v += 0.3
		}
	yy := -0.5
	while (yy <= 0.81)
		{
		hw := 0.65 + 0.5 * yy
		if (hw < 0.05)
			hw := 0.05
		xx := -1.0
		while (xx <= 1.01)
			{
			if (Abs(xx) <= hw - 0.2 and Abs(xx) > 0.15)
				NfSP.tri.Push([xx * R, yy * R])
			xx += 0.2
			}
		yy += 0.2
		}
	for i, yv in [-0.6, -0.35, -0.1]
		{
		hw := 0.65 + 0.5 * yv
		NfSP.side.Push([-(hw + 0.25) * R, yv * R]), NfSP.side.Push([(hw + 0.25) * R, yv * R])
		}
	NfSP.corn := [[-0.65 * R, 0.55 * R], [0.65 * R, 0.55 * R], [-0.45 * R, 0.7 * R], [0.45 * R, 0.7 * R]]
	NfSP.glyph := [[0, -0.40 * R], [0, -0.25 * R], [0, -0.10 * R], [0, 0.05 * R], [0, 0.20 * R], [0, 0.50 * R]
		, [-0.05 * R, -0.20 * R], [0.05 * R, -0.20 * R], [-0.05 * R, 0.10 * R], [0.05 * R, 0.10 * R]]
	NfSP.tout := [[-0.8 * R, -0.85 * R], [0.8 * R, -0.85 * R], [-1.1 * R, -0.5 * R], [1.1 * R, -0.5 * R], [-1.25 * R, 0], [1.25 * R, 0], [-0.45 * R, -1.05 * R], [0.45 * R, -1.05 * R]]
}

NoiseZoneIcons() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, WindowHeight, WindowWidth
	global NoiseZWx, NoiseZGx, NoiseZKx, NfIconN, pNfIconHist, NfNativeReady, NfHist, NfHistW, NfHPrm, NfHistBuf, NfHPrmBuf
	NoiseZWx := -1
	NoiseZGx := -1
	NoiseZKx := -1
	NfIconN := 0
	if (!pCaptureBits or CaptureW < 200 or CaptureH < 12)
		return false
	if (!NfNativeReady)
		NfNativeInit()
	w := CaptureW
	if (NfHistW != w)
		{
		NfHistW := w
		VarSetCapacity(NfHistBuf, w * 6 * 4, 0)
		NfHist := &NfHistBuf
		VarSetCapacity(NfHPrmBuf, 24, 0)
		NfHPrm := &NfHPrmBuf
		}
	D := WindowHeight * 0.018
	minrun := Round(D * 0.25)
	if (minrun < 5)
		minrun := 5
	NfZoneHist(w, 0, CaptureH // 3, minrun)
	cand := []
	sumw := 0
	x := 0
	st := -1
	while (x <= w and cand.Length() < 4)
		{
		on := false
		if (x < w)
			on := (NumGet(NfHist + 0, (3 * w + x) * 4, "Int") + NumGet(NfHist + 0, (4 * w + x) * 4, "Int") + NumGet(NfHist + 0, (5 * w + x) * 4, "Int")) > 0
		if (on and st < 0)
			st := x
		else if (!on and st >= 0)
			{
			wid := x - st
			if (wid >= D * 0.45 and wid <= D * 1.7)
				{
				cand.Push([st, x - 1, -1])
				sumw += wid
				}
			st := -1
			}
		x++
		}
	if (cand.Length() < 2)
		return false
	for i, c in cand
		{
		y := CaptureH - 1
		while (y >= 0)
			{
			run := 0
			best := 0
			off := (y * w + c[1]) * 4
			k := c[1]
			while (k <= c[2])
				{
				px := NumGet(pCaptureBits + 0, off, "UInt")
				if (((px >> 16) & 0xFF) >= 200 and ((px >> 8) & 0xFF) >= 200 and (px & 0xFF) >= 200)
					{
					run += 1
					if (run > best)
						best := run
					}
				else
					run := 0
				off += 4
				k++
				}
			if (best >= minrun)
				break
			y--
			}
		c[3] := y
		}
	ybot := -1
	for i, c in cand
		{
		if (c[3] < 4)
			continue
		agree := 0
		for j, d in cand
			if (j != i and d[3] >= 0 and Abs(d[3] - c[3]) <= 3)
				agree += 1
		if (agree >= 1 and c[3] > ybot)
			ybot := c[3]
		}
	if (ybot < 4)
		return false
	rpb := Round(1.1 * (sumw / cand.Length()) / 3)
	if (rpb < 1)
		rpb := 1
	y0 := ybot - (3 * rpb) + 1
	if (y0 < 0)
		y0 := 0
	NfZoneHist(w, y0, rpb, minrun)
	for i, c in cand
		{
		if (c[3] < 4 or Abs(c[3] - ybot) > 3)
			continue
		cT := 0
		cM := 0
		cB := 0
		k := c[1]
		while (k <= c[2])
			{
			cT += NumGet(NfHist + 0, k * 4, "Int")
			cM += NumGet(NfHist + 0, (w + k) * 4, "Int")
			cB += NumGet(NfHist + 0, (2 * w + k) * 4, "Int")
			k++
			}
		cmax := (cT > cM) ? cT : cM
		if (cB > cmax)
			cmax := cB
		cmin := (cT < cM) ? cT : cM
		if (cB < cmin)
			cmin := cB
		if (cmax < 1)
			continue
		kind := ""
		if (cT <= 0.45 * cB)
			kind := "TRI"
		else if (cmin >= 0.75 * cmax)
			kind := "SQ"
		else if (cT >= 0.35 * cM and cT <= 0.75 * cM and cB >= 0.45 * cM and cB <= 0.90 * cM)
			kind := "CIR"
		cx := Round(FishBarLeft + (c[1] + c[2]) / 2)
		sep := WindowWidth * 0.035
		if ((NoiseZWx >= 0 and Abs(cx - NoiseZWx) < sep) or (NoiseZGx >= 0 and Abs(cx - NoiseZGx) < sep) or (NoiseZKx >= 0 and Abs(cx - NoiseZKx) < sep))
			continue
		if (kind = "SQ" and NoiseZWx < 0)
			NoiseZWx := cx
		else if (kind = "CIR" and NoiseZGx < 0)
			NoiseZGx := cx
		else if (kind = "TRI" and NoiseZKx < 0)
			NoiseZKx := cx
		}
	NfIconN := (NoiseZWx >= 0) + (NoiseZGx >= 0) + (NoiseZKx >= 0)
	return (NfIconN >= 2)
}

NfZoneHist(w, y0, rpb, minrun) {
	global pCaptureBits, CaptureH, pNfIconHist, NfHist, NfHPrm
	DllCall("RtlZeroMemory", "Ptr", NfHist, "Ptr", w * 6 * 4)
	NumPut(200, NfHPrm + 0, 0, "Int"), NumPut(minrun, NfHPrm + 0, 4, "Int"), NumPut(y0, NfHPrm + 0, 8, "Int"), NumPut(rpb, NfHPrm + 0, 12, "Int"), NumPut(NfHist, NfHPrm + 0, 16, "Int64")
	if (pNfIconHist)
		DllCall(pNfIconHist, "Ptr", pCaptureBits, "Int", w, "Int", CaptureH, "Ptr", NfHPrm)
	else
		NfIconHistAhk(pCaptureBits, w, CaptureH, NfHPrm)
}


HalibutCircleX() {
	global QpcFreq, HaliLastX, HaliLastT
	DllCall("QueryPerformanceCounter", "Int64*", hnow)
	hx := HalibutFindCircle()
	if (hx >= 0)
		{
		HaliLastX := hx
		HaliLastT := hnow
		return hx
		}
	if (HaliLastT and ((hnow - HaliLastT) / QpcFreq) < 0.15)
		return HaliLastX
	HaliLastT := 0
	return -1
}

HalibutBlue(px) {
	b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
	return (b >= 90 and b - r >= 45 and b - g >= 45 and r <= 90 and g <= 90)
}

HalibutFindCircle() {
	global pNoteBits, NoteW, NoteH, FishBarLeft, WindowHeight
	if (!pNoteBits or NoteH < 20 or NoteW < 20)
		return -1
	D := WindowHeight * 0.040
	gapMax := Round(D * 0.3)
	for ri, fr in [0.55, 0.45, 0.65]
		{
		p := pNoteBits + (Round(NoteH * fr) * NoteW * 4)
		runS := -1
		runE := -1
		x := 0
		while (x < NoteW + gapMax + 2)
			{
			if (x < NoteW and HalibutBlue(NumGet(p + 0, x * 4, "UInt")))
				{
				if (runS < 0)
					runS := x
				runE := x
				}
			else if (runS >= 0 and (x - runE > gapMax))
				{
				w := runE - runS + 1
				if (w >= D * 0.35 and w <= D * 1.5)
					{
					cx := HalibutVerify(runS, runE, D)
					if (cx >= 0)
						return FishBarLeft + cx
					}
				runS := -1
				}
			x += 2
			}
		}
	return -1
}

HalibutVerify(s, e, D) {
	global pNoteBits, NoteW, NoteH
	x0 := s - Round(D * 0.3)
	x1 := e + Round(D * 0.3)
	if (x0 < 0)
		x0 := 0
	if (x1 > NoteW - 1)
		x1 := NoteW - 1
	n := 0, minX := 99999, maxX := -1, minY := 99999, maxY := -1
	y := 0
	while (y < NoteH)
		{
		p := pNoteBits + (y * NoteW * 4)
		x := x0
		while (x <= x1)
			{
			if (HalibutBlue(NumGet(p + 0, x * 4, "UInt")))
				{
				n++
				if (x < minX)
					minX := x
				if (x > maxX)
					maxX := x
				if (y < minY)
					minY := y
				maxY := y
				}
			x += 2
			}
		y += 2
		}
	if (n < 4)
		return -1
	w := maxX - minX + 2
	h := maxY - minY + 2
	if (w < D * 0.45 or w > D * 1.4 or h < D * 0.45 or h > D * 1.4)
		return -1
	if (Abs(w - h) > 0.3 * ((w > h) ? w : h))
		return -1
	if ((n * 4) / (0.7854 * w * h) < 0.6)
		return -1
	cy := (minY + maxY) / 2
	if (cy < NoteH * 0.3 or cy > NoteH * 0.8 or maxY >= NoteH - 3)
		return -1
	return (minX + maxX) / 2
}

NoiseGimmickTarget() {
	global QpcFreq, NoiseZoneTgt, NoiseZoneT, NoiseZoneKind
	global NoiseZScanT, NoiseZWx, NoiseZGx, NoiseZKx, NoiseZOK, NoiseZFreshT
	global NoisePendKind, NoisePendT, NoiseZPrevOK, NoiseOnZoneN
	global WindowWidth, NfIconN, NfCW, NfCG, NfCK, NfPW, NfPG, NfPK, NfGoneN
	DllCall("QueryPerformanceCounter", "Int64*", gnow)
	gk := NoiseWarnKind()
	seq := (NoisePendT > 0 and ((gnow - NoisePendT) / QpcFreq) < 2.0)
	if (gk != "")
		{
		if (gk != "BLACK")
			{
			NoisePendKind := gk
			NoisePendT := gnow
			}
		else if (NoisePendKind = "" or NoisePendKind = "BLACK" or !seq)
			{
			NoisePendKind := "BLACK"
			NoisePendT := gnow
			}
		}
	pend := (NoisePendT > 0 and ((gnow - NoisePendT) / QpcFreq) < 2.20)
	zgone := false
	gint := 1.00
	if (pend or NoiseZoneTgt >= 0)
		gint := 0.15
	if (NoiseZScanT < 1 or ((gnow - NoiseZScanT) / QpcFreq) >= gint)
		{
		NoiseZScanT := gnow
		NoiseZoneIcons()
		tolX := WindowWidth * 0.015
		one := (NfIconN = 3)
		NfCW := (NoiseZWx >= 0 and (one or (NfPW >= 0 and Abs(NoiseZWx - NfPW) <= tolX))) ? NoiseZWx : -1
		NfCG := (NoiseZGx >= 0 and (one or (NfPG >= 0 and Abs(NoiseZGx - NfPG) <= tolX))) ? NoiseZGx : -1
		NfCK := (NoiseZKx >= 0 and (one or (NfPK >= 0 and Abs(NoiseZKx - NfPK) <= tolX))) ? NoiseZKx : -1
		NfPW := NoiseZWx
		NfPG := NoiseZGx
		NfPK := NoiseZKx
		if (NfIconN >= 2)
			{
			NoiseZFreshT := gnow
			NfGoneN := 0
			}
		else if (NoiseZoneTgt >= 0 and ((gnow - NoiseZoneT) / QpcFreq) >= 1.2)
			{
			NfGoneN := NfGoneN + 1
			if (NfGoneN >= 2)
				zgone := true
			}
		}
	NoiseZPrevOK := NoiseZOK
	NoiseZOK := (NoiseZFreshT > 0 and ((gnow - NoiseZFreshT) / QpcFreq) < 0.60)
	if (NoiseZoneTgt >= 0)
		{
		zage := (gnow - NoiseZoneT) / QpcFreq
		zgap := (NoiseZFreshT > 0) ? ((gnow - NoiseZFreshT) / QpcFreq) : 99
		if (!zgone and zage < 1.85 and zgap < 1.00)
			return NoiseZoneTgt
		if (!zgone and zage < 4.00 and NoiseZOK)
			return NoiseZoneTgt
		NoiseZoneTgt := -1
		NoiseZoneKind := ""
		NoisePendKind := ""
		NoisePendT := 0
		}
	if (!pend or !NoiseZOK)
		return -1
	gz := -1
	if (NoisePendKind = "WHITE")
		gz := NfCW
	else if (NoisePendKind = "GREEN")
		gz := NfCG
	else if (NoisePendKind = "BLACK")
		gz := NfCK
	if (gz < 0)
		return -1
	NoiseZoneTgt := gz
	NoiseZoneT := gnow
	NfGoneN := 0
	NoiseZoneKind := NoisePendKind
	NoisePendT := 0
	return gz
}
PinionPlan(fishX, noteX, ByRef isNote) {
	global RunLeft, RunWidth, WindowWidth, WindowHeight, QpcFreq, NoteBias
	global NoteLockY, NoteH, NoteFresh, NoteAllN
	global PnState, PnImpactAt, PnCoverX, PnNoteX, PnFall, PnFallN, PnPrevY, PnPrevT, PnPrevX, PnProg, PnWhy
	global PnRes, PnGlueAt, PnGlueLo, PnGlueHi, PnAwayAt, PnTwoN, PnResBlockUntil
	global PnSeenY, PnSeenAt, PnLandAt, PnLeaveAt, PnGone, NoteMissAt, NoteAllX, NoteAllY, NoteOriginX
	isNote := false
	DllCall("QueryPerformanceCounter", "Int64*", pnNow)
	p := PinProgress()
	if (p >= 0)
		PnProg := p
	if (RunWidth <= 0)
		return fishX
	halfW := RunWidth / 2
	barC := RunLeft + halfW
	margin := RunWidth * 0.30
	if (margin < 14)
		margin := 14
	reach := halfW - margin
	if (reach < 4)
		reach := 4
	if (fishX >= 0)
		{
		if (Abs(fishX - barC) <= WindowWidth * 0.010)
			{
			if (!PnGlueAt)
				{
				PnGlueAt := pnNow
				PnGlueLo := barC
				PnGlueHi := barC
				}
			if (barC < PnGlueLo)
				PnGlueLo := barC
			if (barC > PnGlueHi)
				PnGlueHi := barC
			}
		else
			PnGlueAt := 0
		if (Abs(fishX - barC) > WindowWidth * 0.06)
			{
			if (!PnAwayAt)
				PnAwayAt := pnNow
			}
		else
			PnAwayAt := 0
		}
	if (NoteFresh)
		{
		vDrop := (PnFallN >= 3 and PnFall > 0) ? PnFall : (WindowHeight * 0.60)
		twoOk := (NoteAllN >= 2)
		if (twoOk and fishX >= 0)
			{
			twoI := 1
			while (twoI <= NoteAllN)
				{
				if (NoteAllY[twoI] >= NoteH - WindowHeight * 0.07 and Abs((NoteOriginX + NoteAllX[twoI]) - fishX) <= WindowWidth * 0.02)
					twoOk := false
				twoI++
				}
			}
		PnTwoN := twoOk ? (PnTwoN + 1) : 0
		if ((PnState = 1 or PnRes) and PnNoteX >= 0)
			{
			if (!NoteMissAt and NoteLockY >= 0 and noteX >= 0 and Abs(noteX - PnNoteX) <= 60 and NoteLockY > PnSeenY)
				{
				PnGone := false
				PnSeenY := NoteLockY
				PnSeenAt := pnNow
				PnPrevY := NoteLockY
				PnPrevT := pnNow
				PnPrevX := noteX
				PnLandAt := pnNow + Round(((NoteH - NoteLockY) / vDrop) * QpcFreq)
				PnLeaveAt := PnLandAt + Round(0.08 * QpcFreq)
				landAt := PnLandAt + Round(0.15 * QpcFreq)
				if (landAt > PnImpactAt)
					PnImpactAt := landAt
				}
			else if (NoteMissAt or noteX < 0 or Abs(noteX - PnNoteX) > 60 or NoteLockY < PnSeenY or (pnNow - PnSeenAt) >= 0.06 * QpcFreq)
				PnGone := true
			}
		}
	if (!PnRes)
		{
		if (PnGlueAt and ((pnNow - PnGlueAt) / QpcFreq) >= 0.30 and (PnGlueHi - PnGlueLo) >= WindowWidth * 0.08)
			PnRes := 1
		else if (PnTwoN >= 3 and fishX >= 0 and Abs(fishX - barC) <= WindowWidth * 0.03 and pnNow >= PnResBlockUntil)
			PnRes := 1
		if (PnRes)
			{
			PnState := 0
			PnNoteX := -1
			PnGone := false
			}
		}
	else if (PnAwayAt and ((pnNow - PnAwayAt) / QpcFreq) >= 0.25)
		{
		PnRes := 0
		PnGlueAt := 0
		PnTwoN := 0
		PnNoteX := -1
		PnGone := false
		PnResBlockUntil := pnNow + Round(1.5 * QpcFreq)
		}
	if (PnRes)
		{
		if (noteX >= 0)
			{
			if (NoteFresh and !NoteMissAt and NoteLockY >= 0 and (PnNoteX < 0 or Abs(noteX - PnNoteX) > 60 or NoteLockY < PnSeenY))
				{
				PnNoteX := noteX
				PnSeenY := NoteLockY
				PnSeenAt := pnNow
				PnLandAt := pnNow + Round(((NoteH - NoteLockY) / vDrop) * QpcFreq)
				PnLeaveAt := PnLandAt + Round(0.08 * QpcFreq)
				PnGone := false
				}
			if (!PnGone or pnNow < PnLeaveAt)
				{
				isNote := true
				PnWhy := "resonance: note"
				return noteX
				}
			PnWhy := "resonance: no note"
			return (fishX >= 0) ? fishX : barC
			}
		PnNoteX := -1
		PnGone := false
		PnWhy := "resonance: no note"
		return (fishX >= 0) ? fishX : barC
		}
	if (PnState = 1)
		{
		if (pnNow >= PnImpactAt or (PnGone and pnNow >= PnLeaveAt))
			PnState := 0
		else
			{
			if (fishX >= 0)
				{
				if (fishX >= PnNoteX - reach and fishX <= PnNoteX + reach)
					PnCoverX := fishX
				else
					PnCoverX := PnNoteX
				}
			isNote := (PnCoverX != fishX and Abs(barC - PnCoverX) <= NoteHoldZone(RunWidth))
			PnWhy := "hold"
			return PnCoverX
			}
		}
	if (noteX < 0 or NoteBias <= 0)
		{
		PnWhy := "no note"
		return fishX
		}
	if (NoteFresh and NoteLockY >= 0 and !(NoteMissAt and Abs(noteX - PnNoteX) <= 60 and pnNow >= PnLeaveAt))
		{
		if (PnPrevT and Abs(noteX - PnPrevX) <= 60 and NoteLockY > PnPrevY)
			{
			dtS := (pnNow - PnPrevT) / QpcFreq
			if (dtS > 0.02 and dtS < 0.4)
				{
				v := (NoteLockY - PnPrevY) / dtS
				if (v < WindowHeight * 0.45)
					v := WindowHeight * 0.45
				if (v > WindowHeight * 0.80)
					v := WindowHeight * 0.80
				PnFall := (PnFall > 0) ? (PnFall * 0.8 + v * 0.2) : v
				PnFallN := PnFallN + 1
				}
			}
		PnPrevY := NoteLockY
		PnPrevT := pnNow
		PnPrevX := noteX
		}
	if (NoteLockY < 0 or !PnPrevT)
		return fishX
	vFall := (PnFallN >= 3 and PnFall > 0) ? PnFall : (WindowHeight * 0.60)
	tti := (NoteH - NoteLockY) / vFall - ((pnNow - PnPrevT) / QpcFreq)
	if (tti < -0.05)
		{
		PnWhy := "no note"
		return fishX
		}
	if (fishX >= 0 and fishX >= noteX - reach and fishX <= noteX + reach)
		cover := fishX
	else
		cover := noteX
	vBar := WindowWidth * 0.30
	tGo := Abs(cover - barC) / vBar
	if (tGo + 0.15 > tti + 0.05)
		{
		PnWhy := "skip: too far"
		return fishX
		}
	tTravel := tGo + 0.90
	if (fishX >= 0 and cover != fishX)
		{
		tOff := tti + Abs(cover - fishX) / vBar + 0.10
		floor := 0.12 + (100 - NoteBias) * 0.005
		if (PnProg >= 0)
			{
			if (PnProg - 0.092 * tOff < floor)
				{
				PnWhy := "skip: progress " . Round(PnProg * 100) . "%"
				return fishX
				}
			}
		else if (tOff > 1.6)
			{
			PnWhy := "skip: progress unknown"
			return fishX
			}
		}
	if (tti > tTravel + 0.10)
		{
		PnWhy := "wait " . Round(tti - tTravel, 1) . "s"
		return fishX
		}
	PnState := 1
	PnNoteX := noteX
	PnCoverX := cover
	PnSeenY := NoteLockY
	PnSeenAt := PnPrevT
	PnGone := false
	PnLandAt := pnNow + Round(tti * QpcFreq)
	PnLeaveAt := PnLandAt + Round(0.08 * QpcFreq)
	PnImpactAt := PnLandAt + Round(0.15 * QpcFreq)
	isNote := (cover != fishX and Abs(barC - cover) <= NoteHoldZone(RunWidth))
	PnWhy := "go " . Round(Abs(cover - barC)) . "px"
	return cover
}

PinProgress() {
	global pCaptureBits, CaptureW, PnProgRow, PnPrmW, PnPrmWI, PnPrmP, PnPrmPI
	if (!pCaptureBits or PnProgRow < 4 or CaptureW < 40)
		return -1
	best := -1
	bestN := 0
	r := PnProgRow - 4
	while (r <= PnProgRow + 4)
		{
		p := pCaptureBits + (r * CaptureW * 4)
		ww := 0
		pw := 0
		i0 := PcFind(p, CaptureW, 4, PnPrmW)
		if (i0 >= 0)
			{
			i1 := PcFind(p + (i0 + 1) * 4, CaptureW - i0 - 1, 4, PnPrmWI)
			ww := (i1 < 0) ? (CaptureW - i0) : (i1 + 1)
			j0 := PcFind(p + (i0 + ww) * 4, CaptureW - i0 - ww, 4, PnPrmP)
			if (j0 >= 0 and j0 <= 6)
				{
				js := i0 + ww + j0
				j1 := PcFind(p + (js + 1) * 4, CaptureW - js - 1, 4, PnPrmPI)
				pw := (j1 < 0) ? (CaptureW - js) : (j1 + 1)
				}
			}
		else
			{
			j0 := PcFind(p, CaptureW, 4, PnPrmP)
			if (j0 >= 0)
				{
				j1 := PcFind(p + (j0 + 1) * 4, CaptureW - j0 - 1, 4, PnPrmPI)
				pw := (j1 < 0) ? (CaptureW - j0) : (j1 + 1)
				}
			}
		if (ww + pw > bestN)
			{
			bestN := ww + pw
			best := ww / (ww + pw)
			}
		r += 2
		}
	if (bestN < CaptureW * 0.15)
		return -1
	return best
}

NoteTarget() {
	global SpecialRod, RunLeft, RunWidth, NoteDbgRod, HalibutPlayMinigame
	NoteDbgRod := NoteDbgRod + 1
	if (SpecialRod = "Noiseform")
		return NoiseGimmickTarget()
	if (SpecialRod = "Halibut Harpoon")
		return HalibutPlayMinigame ? HalibutCircleX() : -1
	if (SpecialRod != "Pinions Aria")
		return -1
	ref := (RunWidth > 0) ? RunLeft + (RunWidth / 2) : -1
	return NoteScan(ref)
}

FindBarRelative() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, BarScanRow
	global RunLeft, RunWidth, RelBarL, RelBarR, RelBarRow
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	rowOff := row * CaptureW * 4
	sum := 0
	mx := 0
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		l := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		sum += l
		if (l > mx)
			mx := l
		x++
		}
	avg := sum // CaptureW
	thr := (mx - avg) * 35 // 100
	if (thr < 30)
		thr := 30
	thr += avg
	if (mx < thr)
		return false
	bestW := 0
	bestS := -1
	bestE := -1
	runS := -1
	runE := -1
	gap := 0
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		l := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		if (l >= thr)
			{
			if (runS < 0)
				runS := x
			runE := x
			gap := 0
			}
		else if (runS >= 0)
			{
			gap++
			if (gap > 4)
				{
				if (runE - runS + 1 > bestW)
					{
					bestW := runE - runS + 1
					bestS := runS
					bestE := runE
					}
				runS := -1
				gap := 0
				}
			}
		x++
		}
	if (runS >= 0 and runE - runS + 1 > bestW)
		{
		bestW := runE - runS + 1
		bestS := runS
		bestE := runE
		}
	if (bestW < 8 or bestW > CaptureW * 0.6)
		return false
	RunLeft := FishBarLeft + bestS
	RunWidth := bestW
	RelBarL := bestS
	RelBarR := bestE
	RelBarRow := row
	return true
}

FindFishRelative() {
	global pCaptureBits, CaptureW, FishBarLeft, RelBarL, RelBarR, RelBarRow, LastFishX
	if (RelBarR - RelBarL < 20)
		return -1
	rowOff := RelBarRow * CaptureW * 4
	sumB := 0
	sumG := 0
	sumR := 0
	n := 0
	x := RelBarL
	while (x <= RelBarR)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		sumB += px & 0xFF
		sumG += (px >> 8) & 0xFF
		sumR += (px >> 16) & 0xFF
		n++
		x++
		}
	mB := sumB // n
	mG := sumG // n
	mR := sumR // n
	madSum := 0
	x := RelBarL
	while (x <= RelBarR)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		madSum += Abs((px & 0xFF) - mB) + Abs(((px >> 8) & 0xFF) - mG) + Abs(((px >> 16) & 0xFF) - mR)
		x++
		}
	thr := (madSum // n) * 3
	if (thr < 16)
		thr := 16
	bestScore := 0
	bestS := -1
	bestE := -1
	runS := -1
	runE := -1
	runSum := 0
	x := RelBarL
	while (x <= RelBarR)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		d := Abs((px & 0xFF) - mB) + Abs(((px >> 8) & 0xFF) - mG) + Abs(((px >> 16) & 0xFF) - mR)
		if (d >= thr)
			{
			if (runS < 0)
				{
				runS := x
				runSum := 0
				}
			runE := x
			runSum += d
			}
		else if (runS >= 0)
			{
			if (runE - runS + 1 <= 25 and runSum > bestScore)
				{
				bestScore := runSum
				bestS := runS
				bestE := runE
				}
			runS := -1
			}
		x++
		}
	if (runS >= 0 and runE - runS + 1 <= 25 and runSum > bestScore)
		{
		bestScore := runSum
		bestS := runS
		bestE := runE
		}
	if (bestS < 0)
		return -1
	fx := FishBarLeft + ((bestS + bestE) / 2)
	LastFishX := fx
	return fx
}

BarWPush(w) {
	global BarWRing, BarWMed
	if (!IsObject(BarWRing))
		BarWRing := []
	BarWRing.Push(w)
	if (BarWRing.MaxIndex() > 5)
		BarWRing.RemoveAt(1)
	n := BarWRing.MaxIndex()
	srt := []
	Loop, %n%
		srt.Push(BarWRing[A_Index])
	i := 2
	while (i <= n)
		{
		v := srt[i]
		j := i - 1
		while (j >= 1 and srt[j] > v)
			{
			srt[j+1] := srt[j]
			j--
			}
		srt[j+1] := v
		i++
		}
	BarWMed := srt[(n // 2) + 1]
}

BarPresent() {
	global RbBarL, RbBarW
	global BarLeftColor, BarRightColor, BarScanRow, RelLock, SpecialRod, PinFishX
	global ControlMode, LineBarL, LineBarW, RunLeft, RunWidth, LineFishSeen, NoiseBarL, NoiseBarW
	global BarWidthTrusted, CastBarL, CastBarW, RemBarL, RemBarW, MiguBarL, MiguBarW, HaliBarL, HaliBarW
	global VgBarL, VgBarW, TryBarL, TryBarW, SwFound, SwBarL, SwBarW
	BarWidthTrusted := true
	if (SpecialRod = "Stellarwave Melody")
		{
		if (SwScan() and SwFound)
			{
			RunLeft := SwBarL
			RunWidth := SwBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Castbound")
		{
		if (CastboundScan())
			{
			RunLeft := CastBarL
			RunWidth := CastBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Noiseform")
		{
		if (NoiseScan())
			{
			RunLeft := NoiseBarL
			RunWidth := NoiseBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Remembrance")
		{
		if (RemBarScan())
			{
			RunLeft := RemBarL
			RunWidth := RemBarW
			return true
			}
		return false
		}
	if (SpecialRod = "MiguRod")
		{
		if (MiguBarScan())
			{
			RunLeft := MiguBarL
			RunWidth := MiguBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Halibut Harpoon")
		{
		if (HalibutBarScan())
			{
			RunLeft := HaliBarL
			RunWidth := HaliBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Tryhard Rod")
		{
		if (TryhardScan())
			{
			RunLeft := TryBarL
			RunWidth := TryBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Recordbreaker")
		{
		if (RbReelScan())
			{
			RunLeft := RbBarL
			RunWidth := RbBarW
			return true
			}
		return false
		}
	if (ControlMode = "Lines")
		{
		if (LineScan())
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		if (LineFishSeen and LineBarW >= 1)
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Verdant Oath")
		{
		if (VerdantBarScan())
			{
			RunLeft := VgBarL
			RunWidth := VgBarW
			return true
			}
		return false
		}
	if (SpecialRod = "Pinions Aria")
		{
		PinionScan()
		if (LineScan())
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		if (LineFishSeen and LineBarW >= 1)
			{
			RunLeft := LineBarL
			RunWidth := LineBarW
			return true
			}
		return false
		}
	if (BarLeftColor != "" and BarRightColor != "" and RelLock != 1)
		{
		if (FindBarByColor())
			{
			RelLock := 2
			return true
			}
		if (RelLock = 2)
			return false
		}
	if (RelLock != 2)
		{
		ok := FindBarRelative()
		if (ok and RelLock = 0 and FindFishRelative() >= 0)
			RelLock := 1
		if (RelLock = 1)
			return ok
		}
	BarWidthTrusted := false
	if (ScanRowBar(BarScanRow, 6))
		return true
	return CalibrateBarRow(6)
}

FindArrowX() {
	global ArrowColor, ArrowColorTolerance, CaptureW, CaptureH, BarScanRow
	if (ArrowColor = "")
		return -1
	tol := ArrowColorTolerance
	if (tol < 8)
		tol := 8
	aList := ColorListParse(ArrowColor)
	if (aList.n < 1)
		return -1
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	ax := ColorListCenterX(aList, tol, row, 0, CaptureW - 1)
	if (ax >= 0)
		return ax
	Loop, 5
		{
		y2 := Floor(CaptureH * (A_Index*2 - 1) / 10)
		ax := ColorListCenterX(aList, tol, y2, 0, CaptureW - 1)
		if (ax >= 0)
			return ax
		}
	return -1
}

FishLineVisible() {
	global pCaptureBits, CaptureW, CaptureH, FishColor, FishBarColorTolerance, BarScanRow
	global ControlMode, LineFishSeen, SpecialRod, CastFishX, RemWhiteX, MiguFishX, HaliFishX, TryFishX, SwFishX
	global RbFishX
	if (SpecialRod = "Recordbreaker")
		{
		RbReelScan()
		return (RbFishX >= 0)
		}
	if (SpecialRod = "Stellarwave Melody")
		return (SwScan() and SwFishX >= 0)
	if (SpecialRod = "Castbound")
		{
		CastboundScan()
		return (CastFishX >= 0)
		}
	if (SpecialRod = "Halibut Harpoon")
		return (HalibutBarScan() and HaliFishX >= 0)
	if (SpecialRod = "Remembrance")
		{
		RemembranceScan()
		return (RemWhiteX >= 0)
		}
	if (SpecialRod = "MiguRod")
		{
		MiguScan()
		return (MiguFishX >= 0 and BarPresent())
		}
	if (SpecialRod = "Tryhard Rod")
		return (TryhardScan() and TryFishX >= 0)
	if (ControlMode = "Lines")
		{
		LineScan()
		return LineFishSeen
		}
	if (SpecialRod = "Verdant Oath")
		return (VerdantFishX() >= 0 and VerdantBarScan())
	fList := ColorListParse(FishColor)
	if (fList.n < 1)
		return false
	tol := FishBarColorTolerance
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	rowOffset := row * CaptureW * 4
	x := 0
	while (x < CaptureW)
		{
		if (ColorListHitPx(fList, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			{
			runStart := x
			while (x < CaptureW)
				{
				if (!ColorListHitPx(fList, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
					break
				x++
				}
			runLen := x - runStart
			if (runLen > 25)
				continue
			cx := runStart + (runLen // 2)
			hits := 0
			Loop, 7
				{
				y2 := Floor(CaptureH * (A_Index*2 - 1) / 14)
				if (y2 >= CaptureH)
					y2 := CaptureH - 1
				if (ColorListHitPx(fList, NumGet(pCaptureBits + 0, (y2*CaptureW*4) + (cx*4), "UInt"), tol))
					hits++
				}
			if (hits >= 5)
				return true
			continue
			}
		x++
		}
	return false
}

MedianOf(arr) {
	n := arr.MaxIndex()
	if (!n)
		return 0
	vals := []
	for i, v in arr
		vals.Push(v)
	i := 2
	while (i <= n)
		{
		key := vals[i]
		j := i - 1
		while (j >= 1 and vals[j] > key)
			{
			vals[j+1] := vals[j]
			j--
			}
		vals[j+1] := key
		i++
		}
	mid := (n // 2) + 1
	if (Mod(n, 2) = 0)
		return (vals[n//2] + vals[(n//2)+1]) / 2
	return vals[mid]
}

; ---- Single-row bounded scans -------------------------------------------------------------

ScanRowFirst(targetBGR, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	rowOffset := y * CaptureW * 4
	x := xFrom
	while (x <= xTo)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		if (Abs((px & 0xFF) - tB) <= tol and Abs(((px >> 8) & 0xFF) - tG) <= tol and Abs(((px >> 16) & 0xFF) - tR) <= tol)
			return FishBarLeft + x
		x++
		}
	return -1
}

ScanRowLast(targetBGR, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	rowOffset := y * CaptureW * 4
	x := xTo
	while (x >= xFrom)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		if (Abs((px & 0xFF) - tB) <= tol and Abs(((px >> 8) & 0xFF) - tG) <= tol and Abs(((px >> 16) & 0xFF) - tR) <= tol)
			return FishBarLeft + x
		x--
		}
	return -1
}

ScanRowCenter(targetBGR, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	rowOffset := y * CaptureW * 4
	runStart := -1
	runEnd := -1
	x := xFrom
	while (x <= xTo)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		if (Abs((px & 0xFF) - tB) <= tol and Abs(((px >> 8) & 0xFF) - tG) <= tol and Abs(((px >> 16) & 0xFF) - tR) <= tol)
			{
			if (runStart < 0)
				runStart := x
			runEnd := x
			}
		else if (runStart >= 0 and (x - runEnd) > 4)
			break
		x++
		}
	if (runStart < 0)
		return -1
	return FishBarLeft + ((runStart + runEnd) / 2)
}


ColorListParse(s) {
	global ColorListCache, ColorListCacheN
	if (!IsObject(ColorListCache))
		{
		ColorListCache := {}
		ColorListCacheN := 0
		}
	if (ColorListCache.HasKey(s))
		return ColorListCache[s]
	if (ColorListCacheN > 96)
		{
		ColorListCache := {}
		ColorListCacheN := 0
		}
	o := {n: 0, r: [], g: [], b: []}
	Loop, Parse, s, `,;| , %A_Space%%A_Tab%
		{
		v := ColNorm(A_LoopField)
		if (v < 0)
			continue
		o.n := o.n + 1
		o.r.Push((v >> 16) & 0xFF)
		o.g.Push((v >> 8) & 0xFF)
		o.b.Push(v & 0xFF)
		}
	ColorListCache[s] := o
	ColorListCacheN := ColorListCacheN + 1
	return o
}

ColMain(s) {
	o := ColorListParse(s)
	if (o.n < 1)
		return 0
	return (o.r[1] << 16) | (o.g[1] << 8) | o.b[1]
}

ColCount(s) {
	o := ColorListParse(s)
	return o.n
}

ColorListHitPx(o, px, tol) {
	pb := px & 0xFF
	pg := (px >> 8) & 0xFF
	pr := (px >> 16) & 0xFF
	i := 1
	n := o.n
	while (i <= n)
		{
		if (Abs(pr - o.r[i]) <= tol and Abs(pg - o.g[i]) <= tol and Abs(pb - o.b[i]) <= tol)
			return true
		i++
		}
	return false
}

ColorListFirstX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	x := xFrom
	while (x <= xTo)
		{
		if (ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			return FishBarLeft + x
		x++
		}
	return -1
}

ColorListLastX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	x := xTo
	while (x >= xFrom)
		{
		if (ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			return FishBarLeft + x
		x--
		}
	return -1
}

ColorListLineX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	x := xFrom
	while (x <= xTo)
		{
		if (!ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			{
			x++
			continue
			}
		runStart := x
		while (x <= xTo and ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			x++
		runLen := x - runStart
		if (runLen <= 25)
			{
			cx := runStart + (runLen // 2)
			hits := 0
			Loop, 7
				{
				y2 := Floor(CaptureH * (A_Index*2 - 1) / 14)
				if (y2 >= CaptureH)
					y2 := CaptureH - 1
				if (ColorListHitPx(o, NumGet(pCaptureBits + 0, (y2*CaptureW*4) + (cx*4), "UInt"), tol))
					hits++
				}
			if (hits >= 5)
				return FishBarLeft + cx
			}
		}
	return -1
}

ColorListCenterX(o, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	if (o.n < 1 or y < 0 or y >= CaptureH)
		return -1
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	runStart := -1
	runEnd := -1
	x := xFrom
	while (x <= xTo)
		{
		if (ColorListHitPx(o, NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt"), tol))
			{
			if (runStart < 0)
				runStart := x
			runEnd := x
			}
		else if (runStart >= 0 and (x - runEnd) > 4)
			break
		x++
		}
	if (runStart < 0)
		return -1
	return FishBarLeft + ((runStart + runEnd) / 2)
}

; ---- Color-free structural bar detector -----------------------------------------------------

StructBar() {
	global CaptureW, CaptureH, RunLeft, RunWidth, BarScanRow, BarRowAgreement
	if (CaptureW < 24 or CaptureH < 4)
		return false
	nRows := 9
	if (CaptureH < nRows)
		nRows := CaptureH
	ls := []
	ws := []
	cs := []
	ys := []
	Loop, % nRows
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / (nRows*2))
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		if (!ScanRowBar(y, 8))
			continue
		if (RunWidth < CaptureW * 0.05 or RunWidth > CaptureW * 0.72)
			continue
		ls.Push(RunLeft)
		ws.Push(RunWidth)
		cs.Push(RunLeft + RunWidth/2)
		ys.Push(y)
		}
	cnt := cs.MaxIndex()
	if (!cnt)
		cnt := 0
	if (cnt < 4)
		{
		BarRowAgreement := cnt
		return false
		}
	mc := MedianOf(cs)
	mw := MedianOf(ws)
	agree := 0
	bi := 0
	bd := 999999
	for i, c in cs
		{
		if (Abs(c - mc) <= CaptureW * 0.10 and ws[i] >= mw*0.6 and ws[i] <= mw*1.6)
			{
			agree++
			d := Abs(c - mc)
			if (d < bd)
				{
				bd := d
				bi := i
				}
			}
		}
	BarRowAgreement := agree
	if (agree < 4 or !bi)
		return false
	RunLeft := ls[bi]
	RunWidth := ws[bi]
	BarScanRow := ys[bi]
	return true
}


StripSig() {
	global pCaptureBits, CaptureW, CaptureH
	if (!pCaptureBits or CaptureW < 4 or CaptureH < 1)
		return 0
	sg := 0
	yN := 3
	Loop, % yN
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / (yN*2))
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		off := y * CaptureW * 4
		x := 0
		while (x < CaptureW)
			{
			sg := sg + ((NumGet(pCaptureBits + 0, off + (x*4), "UInt") & 0xFFFFFF) * (x + 1))
			x += 3
			}
		}
	return sg
}

; ---- Minigame presence, scored 0-100 ---------------------------------------------------------

NoteHoldZone(w) {
	z := w * 0.20
	if (z < 10)
		z := 10
	return z
}

MgDetect() {
	global SpecialRod, CaptureW, RunWidth
	global MgSawBar, MgSawFish, MgSawArrow, MgConf
	MgSawBar := false
	MgSawFish := false
	MgSawArrow := false
	if (SpecialRod = "Tranquility")
		{
		MgSawFish := ManiaVisible()
		MgConf := MgSawFish ? 80 : 0
		return MgConf
		}
	sc := 0
	if (FishLineVisible())
		{
		MgSawFish := true
		sc += 55
		}
	if (MinigameVisible(6))
		{
		MgSawBar := true
		sc += 40
		}
	if (sc = 0 and FindArrowX() >= 0)
		{
		MgSawArrow := true
		sc := 30
		}
	if (MgSawBar and RunWidth > 10 and RunWidth < CaptureW * 0.7)
		sc += 5
	if (sc > 100)
		sc := 100
	MgConf := sc
	return sc
}

MgAccumulate() {
	global MgScore
	c := MgDetect()
	if (c >= 90)
		{
		MgScore := 6
		return true
		}
	if (c >= 55)
		MgScore := MgScore + 2
	else if (c >= 30)
		MgScore := MgScore + 1
	else
		MgScore := MgScore - 2
	if (MgScore < 0)
		MgScore := 0
	if (MgScore > 6)
		MgScore := 6
	return (MgScore >= 4)
}

BarByEdges() {
	global RunLeft, RunWidth, LineBarL, LineBarW, LastBarL, LastBarR, CaptureW, MgInPlay
	if (!MgInPlay)
		return false
	if (!LineScan())
		return false
	if (LineBarW < 8 or LineBarW > CaptureW * 0.92)
		return false
	RunLeft := LineBarL
	RunWidth := LineBarW
	LastBarL := LineBarL
	LastBarR := LineBarL + LineBarW - 1
	return true
}

BarSpanFill(lList, rList, tol, y, xFrom, xTo) {
	global pCaptureBits, CaptureW, CaptureH
	if (y < 0 or y >= CaptureH or xTo <= xFrom)
		return 0
	if (xFrom < 0)
		xFrom := 0
	if (xTo > CaptureW - 1)
		xTo := CaptureW - 1
	rowOffset := y * CaptureW * 4
	n := 0
	m := 0
	x := xFrom
	while (x <= xTo)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		n++
		if (ColorListHitPx(lList, px, tol) or ColorListHitPx(rList, px, tol))
			m++
		x += 3
		}
	return (n > 0) ? (m / n) : 0
}

;
RemBarScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, RemembranceMode
	global RemBarScanned, RemBarFound, RemBarL, RemBarW, RemBarRing
	if (RemBarScanned)
		return RemBarFound
	RemBarScanned := true
	RemBarFound := false
	if (CaptureW < 40 or CaptureH < 6)
		return false
	if (RemembranceMode = "Departed")
		{
		bLo := 55
		bHi := 110
		}
	else
		{
		bLo := 145
		bHi := 235
		}
	bRows := [Floor(CaptureH * 0.2), Floor(CaptureH * 0.5), Floor(CaptureH * 0.8)]
	VarSetCapacity(bHits, CaptureW, 0)
	for bI, bY in bRows
		{
		bOff := bY * CaptureW * 4
		bX := 0
		while (bX < CaptureW)
			{
			bP := NumGet(pCaptureBits + 0, bOff + (bX*4), "UInt")
			bB := bP & 0xFF
			bG := (bP >> 8) & 0xFF
			bR := (bP >> 16) & 0xFF
			if (Abs(bR - bG) <= 10 and Abs(bG - bB) <= 10)
				{
				bLum := (bR + bG + bB) // 3
				if (bLum >= bLo and bLum <= bHi)
					NumPut(NumGet(bHits, bX, "UChar") + 1, bHits, bX, "UChar")
				}
			bX++
			}
		}
	bMinRef := Round(CaptureW * 0.08)
	bMaxRef := Round(CaptureW * 0.35)
	if (!IsObject(RemBarRing))
		RemBarRing := []
	bHaveRef := (RemBarRing.MaxIndex() >= 3)
	bRef := bHaveRef ? Round(MedianOf(RemBarRing)) : Round(CaptureW * 0.206)
	bAccLo := bHaveRef ? Round(bRef * 0.7) : bMinRef
	bAccHi := bHaveRef ? Round(bRef * 1.3) : bMaxRef
	bGap := Round(CaptureW * 0.018)
	if (bGap < 6)
		bGap := 6
	bBestL := -1
	bBestLen := 0
	bRunS := -1
	bLast := -1
	bX := 0
	while (bX <= CaptureW)
		{
		bOn := false
		if (bX < CaptureW)
			bOn := (NumGet(bHits, bX, "UChar") >= 2)
		if (bOn)
			{
			if (bRunS < 0)
				bRunS := bX
			bLast := bX
			}
		else if (bRunS >= 0 and ((bX - bLast) > bGap or bX = CaptureW))
			{
			if ((bLast - bRunS + 1) > bBestLen)
				{
				bBestLen := bLast - bRunS + 1
				bBestL := bRunS
				}
			bRunS := -1
			}
		bX++
		}
	if (bBestL >= 0 and bBestLen >= bAccLo and bBestLen <= bAccHi)
		{
		RemBarL := FishBarLeft + bBestL
		RemBarW := bBestLen
		RemBarRing.Push(bBestLen)
		if (RemBarRing.MaxIndex() > 5)
			RemBarRing.RemoveAt(1)
		RemBarFound := true
		return true
		}
	bSum := 0
	bBest := -1
	bBestSum := 0
	bX := 0
	while (bX < CaptureW)
		{
		bSum := bSum + NumGet(bHits, bX, "UChar")
		if (bX >= bRef)
			bSum := bSum - NumGet(bHits, bX - bRef, "UChar")
		if (bX >= bRef - 1 and bSum > bBestSum)
			{
			bBestSum := bSum
			bBest := bX - bRef + 1
			}
		bX++
		}
	if (bBest < 0 or bBestSum < bRef * 3 * 0.45)
		return false
	RemBarL := FishBarLeft + bBest
	RemBarW := bRef
	RemBarFound := true
	return true
}

RemembranceScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, BarScanRow
	global FishColor, FishBarColorTolerance
	global RemWhiteX, RemBlackX, RemTargetX, RemScanned, RemFound
	if (RemScanned)
		return RemFound
	RemScanned := true
	RemFound := false
	RemWhiteX := -1
	RemBlackX := -1
	RemTargetX := -1
	if (CaptureW < 40 or CaptureH < 6)
		return false

	rRows := []
	Loop, 5
		{
		ry := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (ry >= CaptureH)
			ry := CaptureH - 1
		rRows.Push(ry)
		}

	wList := ColorListParse(FishColor)
	if (wList.n < 1)
		wList := ColorListParse("0xFFFFFF")
	wR := wList.r[1]
	wG := wList.g[1]
	wB := wList.b[1]
	wTol := FishBarColorTolerance
	if (wTol < 6)
		wTol := 6
	wMaxW := Round(CaptureW * 0.03)
	if (wMaxW < 8)
		wMaxW := 8
	wBestX := -1
	wBestV := 0
	for wPass, wRowI in [3, 2, 4]
		{
		wRy := rRows[wRowI]
		wOff := wRy * CaptureW * 4
		wRunS := -1
		wX := 0
		while (wX <= CaptureW)
			{
			wHit := false
			if (wX < CaptureW)
				{
				wPx := NumGet(pCaptureBits + 0, wOff + (wX*4), "UInt")
				wHit := (Abs(((wPx >> 16) & 0xFF) - wR) <= wTol and Abs(((wPx >> 8) & 0xFF) - wG) <= wTol and Abs((wPx & 0xFF) - wB) <= wTol)
				}
			if (wHit)
				{
				if (wRunS < 0)
					wRunS := wX
				}
			else if (wRunS >= 0)
				{
				wRunW := wX - wRunS
				if (wRunW >= 2 and wRunW <= wMaxW)
					{
					wCx := wRunS + (wRunW // 2)
					wVotes := 0
					for rI, ry in rRows
						{
						if (RemWhiteAt(wCx, ry, wR, wG, wB, wTol))
							wVotes++
						}
					if (wVotes > wBestV)
						{
						wBestV := wVotes
						wBestX := wCx
						}
					}
				wRunS := -1
				}
			wX++
			}
		if (wBestV >= 4)
			break
		}
	if (wBestV < 4)
		return false
	RemWhiteX := FishBarLeft + wBestX

	rOff := Round(CaptureW * 0.02)
	if (rOff < 8)
		rOff := 8
	bX := -1
	bV := 0
	rx := rOff
	while (rx < CaptureW - rOff)
		{
		if (IsDarkNotch(rx, BarScanRow, rOff))
			{
			rVotes := 0
			for rI, ry in rRows
				{
				if (IsDarkNotch(rx, ry, rOff))
					rVotes++
				}
			if (rVotes >= 3 and rVotes > bV)
				{
				bV := rVotes
				bX := rx
				}
			}
		rx++
		}
	if (bX >= 0)
		RemBlackX := FishBarLeft + bX

	RemFound := true
	RemTargetX := RemAimX(RemWhiteX, RemBlackX)
	return true
}

RemWhiteAt(hx, hy, hr, hg, hb, htol) {
	global pCaptureBits, CaptureW, CaptureH
	if (hy < 0 or hy >= CaptureH)
		return false
	hOff := hy * CaptureW * 4
	hI := hx - 5
	if (hI < 0)
		hI := 0
	hE := hx + 5
	if (hE > CaptureW - 1)
		hE := CaptureW - 1
	while (hI <= hE)
		{
		hP := NumGet(pCaptureBits + 0, hOff + (hI*4), "UInt")
		if (Abs(((hP >> 16) & 0xFF) - hr) <= htol and Abs(((hP >> 8) & 0xFF) - hg) <= htol and Abs((hP & 0xFF) - hb) <= htol)
			return true
		hI++
		}
	return false
}

RemAimX(wx, bx) {
	global RunWidth, RemembranceMode
	rHalf := RunWidth / 2
	if (rHalf < 4 or bx < 0)
		return wx
	rDep := (RemembranceMode = "Departed")
	rClear := rHalf + (rDep ? (RunWidth * 0.15) : (RunWidth * 0.06))
	if (Abs(bx - wx) > rClear + rHalf)
		return wx
	if (bx > wx)
		{
		rAim := bx - rClear
		if (!rDep)
			{
			rLo := wx - rHalf + 2
			if (rAim < rLo)
				rAim := rLo
			}
		return rAim
		}
	rAim := bx + rClear
	if (!rDep)
		{
		rHi := wx + rHalf - 2
		if (rAim > rHi)
			rAim := rHi
		}
	return rAim
}

RodNow() {
	global QpcFreq
	DllCall("QueryPerformanceCounter", "Int64*", q)
	return q / QpcFreq
}

RodKeyIndex(name, strict := false) {
	for i, k in ["Shift", "Ctrl", "Alt", "Space", "F"]
		if (k = name)
			return i
	return strict ? 0 : 1
}

RodKeySend(name) {
	return ["LShift", "LCtrl", "LAlt", "Space", "f"][RodKeyIndex(name)]
}

RodKeyExit(why := "", code := "") {
	RodKeyEnd()
}

RodKeyPress(key) {
	global RodKeyHeld, RodKeyUpT
	if (RodKeyHeld != "")
		RodKeyEnd()
	RodKeyUpT := RodNow() + 0.05
	RodKeyHeld := key
	SendInput, % "{" . key . " down}"
}

RodKeyTick() {
	global RodKeyHeld, RodKeyUpT
	if (RodKeyHeld = "")
		return
	if (RodNow() < RodKeyUpT)
		return
	RodKeyEnd()
}

RodKeyEnd() {
	global RodKeyHeld
	if (RodKeyHeld = "")
		return
	k := RodKeyHeld
	RodKeyHeld := ""
	SendInput, % "{" . k . " up}"
}

RodKeyLead(ms, gap, fd) {
	if ms is not number
		ms := 0
	ms := ms < -500 ? -500 : (ms > 500 ? 500 : ms)
	return 0.012 + 0.5 * gap + 0.5 * fd + ms / 1000.0
}

RodFrame(ts, gap) {
	n := ts.Length()
	if (n < 3)
		return gap
	s := []
	i := n > 12 ? n - 11 : 2
	while (i <= n)
		{
		v := ts[i] - ts[i - 1]
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		i++
		}
	f := s[(s.Length() + 1) // 2]
	return f < gap ? gap : (f > 0.12 ? 0.12 : f)
}

RodGapAdd(gaps, d) {
	if (d > 0.002 and d < 0.25)
		{
		gaps.Push(d)
		if (gaps.Length() > 9)
			gaps.RemoveAt(1)
		}
	n := gaps.Length()
	if (!n)
		return 1 / 60
	s := []
	for i, v in gaps
		{
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		}
	g := s[(n + 1) // 2]
	return g < 0.004 ? 0.004 : (g > 0.12 ? 0.12 : g)
}

RodWrap(d) {
	d := Mod(d + 180.0, 360.0)
	if (d < 0)
		d += 360.0
	return d - 180.0
}

FairyTrackTop() {
	global WindowWidth, WindowHeight
	return 0.88251 * WindowHeight - 14.63 - 0.01548 * WindowWidth
}

FairyTopY() {
	global WindowWidth
	y := FairyTrackTop() - 0.2154 * WindowWidth
	return y < 0 ? 0.0 : y
}

FairyReset() {
	global WindowWidth, WindowHeight, FishBarLeft, NoteTop, NoteW, NoteFullH, pNoteBits, FairyLws, FairyLw, FairyLwKeep, FairyLfx
	global FairyReady, FairyS, FairyOx, FairyOy, FairyBx, FairyHx, FairyHy0, FairyHy1, FairyHst, FairySyE, FairyXa, FairyXb
	global FairyGaps, FairyGap, FairyLastT, FairyOn, FairyT0, FairySeenT, FairyFirstT, FairyPrevHc, FairySy, FairyRowsY
	FairyLws := []
	FairyLw := FairyLwKeep > 0 ? FairyLwKeep : 0
	FairyLfx := ""
	FairyReady := false
	FairyOn := false
	FairyFirstT := ""
	FairyPrevHc := ""
	FairyLastT := ""
	FairyRowsY := ""
	if (!pNoteBits or NoteW < 32 or NoteFullH < 32 or WindowWidth < 200 or WindowHeight < 150)
		return
	W := WindowWidth
	if (!IsObject(FairyGaps))
		FairyGaps := []
	if (FairyGap = "")
		FairyGap := 1 / 60
	FairyS := W / 2560.0
	FairyOx := Round(FishBarLeft)
	FairyOy := NoteTop
	FairyBx := W / 2.0 - 0.5 - FairyOx
	FairyHx := Round(W / 2.0 - 0.5 + 4 * FairyS) - FairyOx
	FairySyE := FairyTrackTop() - 0.15041 * W - FairyOy
	FairyHy0 := Round(FairySyE - 0.03 * W - 25 * FairyS)
	FairyHy1 := Round(FairySyE + 0.03 * W + 25 * FairyS)
	m := Ceil(19 * FairyS) + 1
	FairyHy0 := FairyHy0 < m ? m : FairyHy0
	FairyHy1 := FairyHy1 > NoteFullH - 1 - m ? NoteFullH - 1 - m : FairyHy1
	FairyHst := Round(2 * FairyS) < 1 ? 1 : Round(2 * FairyS)
	FairyXa := Round(FairyBx - 345 * FairyS)
	FairyXb := Round(FairyBx + 345 * FairyS)
	FairyXa := FairyXa < 1 ? 1 : FairyXa
	FairyXb := FairyXb > NoteW - 2 ? NoteW - 2 : FairyXb
	if (FairyHx - m < 0 or FairyHx + m > NoteW - 1 or FairyHy1 - FairyHy0 < 20 or FairyXb - FairyXa < 40)
		return
	FairyReady := true
}

FairyObsClear() {
	global FairyTs, FairyXs, FairyV, FairyTArr, FairyRej, FairyLastX, FairyLastXT, FairyStillT, FairyObsT, FairyPlanT, FairyDone, FairyFd, FairyGap
	FairyFd := FairyGap
	FairyTs := []
	FairyXs := []
	FairyV := ""
	FairyTArr := ""
	FairyRej := 0
	FairyLastX := ""
	FairyLastXT := ""
	FairyStillT := ""
	FairyObsT := ""
	FairyPlanT := ""
	FairyDone := 0
}

FairyHole(ByRef hc, ByRef hl) {
	global pNoteBits, NoteW, FairyHx, FairyHy0, FairyHy1, FairyHst
	pb := pNoteBits + FairyHx * 4
	rw := NoteW * 4
	st := FairyHst
	y := FairyHy0
	best := 0
	bs := -1
	rs := -1
	while (y <= FairyHy1)
		{
		v := NumGet(pb + y * rw, 0, "UInt")
		if ((v & 255) < 16 and ((v >> 8) & 255) < 16 and ((v >> 16) & 255) < 16)
			{
			if (rs < 0)
				rs := y
			}
		else if (rs >= 0)
			{
			if (y - rs > best)
				best := y - rs, bs := rs
			rs := -1
			}
		y += st
		}
	if (rs >= 0 and y - rs > best)
		best := y - rs, bs := rs
	if (best < 2 * st)
		return false
	top := bs
	be := bs + best - st
	lim := bs - st + 1
	while (top - 1 >= lim and top - 1 >= 0)
		{
		v := NumGet(pb + (top - 1) * rw, 0, "UInt")
		if (!((v & 255) < 16 and ((v >> 8) & 255) < 16 and ((v >> 16) & 255) < 16))
			break
		top--
		}
	lim := be + st - 1
	while (be + 1 <= lim)
		{
		v := NumGet(pb + (be + 1) * rw, 0, "UInt")
		if (!((v & 255) < 16 and ((v >> 8) & 255) < 16 and ((v >> 16) & 255) < 16))
			break
		be++
		}
	hl := be - top + 1
	hc := (top + be) / 2.0
	return true
}

FairyWide(hc) {
	global pNoteBits, NoteW, FairyHx, FairyS
	pb := pNoteBits + FairyHx * 4 + Round(hc) * NoteW * 4
	for i, dx in [-8, -4, 4, 8]
		{
		v := NumGet(pb + Round(dx * FairyS) * 4, 0, "UInt")
		if (!((v & 255) < 20 and ((v >> 8) & 255) < 20 and ((v >> 16) & 255) < 20))
			return false
		}
	for i, dx in [-18, 18]
		{
		v := NumGet(pb + Round(dx * FairyS) * 4, 0, "UInt")
		if ((v & 255) < 50 and ((v >> 8) & 255) < 50 and ((v >> 16) & 255) < 50)
			return false
		}
	return true
}

FairyRows(sy) {
	global NoteW, NoteFullH, FairyS, FairyRowsY, FairyR1, FairyR2, FairyR3, FairyCore
	y := Round(sy)
	if (FairyRowsY = y)
		return true
	FairyRowsY := ""
	r1 := Round(sy - 68 * FairyS), r2 := Round(sy - 64 * FairyS), r3 := Round(sy - 60 * FairyS)
	if (r1 < 0 or r3 > NoteFullH - 1)
		return false
	FairyR1 := r1 * NoteW * 4, FairyR2 := r2 * NoteW * 4, FairyR3 := r3 * NoteW * 4
	FairyCore := []
	for i, dy in [-34, -24, -14, -4, 6, 16]
		{
		cy := Round(sy + dy * FairyS)
		if (cy < 0 or cy > NoteFullH - 1)
			return false
		FairyCore.Push(cy * NoteW * 4)
		}
	FairyRowsY := y
	return true
}

FairyCap(xa, xb, pred, ByRef cx) {
	global pNoteBits, FairyR2, FairyS, FairyHst
	pb := pNoteBits + FairyR2
	st := FairyHst
	x := xa
	rs := -1
	best := ""
	bd := 0
	while (x <= xb + st)
		{
		grn := false
		if (x <= xb)
			{
			v := NumGet(pb + x * 4, 0, "UInt"), g := (v >> 8) & 255
			grn := (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			}
		if (grn)
			{
			if (rs < 0)
				rs := x
			}
		else if (rs >= 0)
			{
			if (FairyCapAt(rs - st - Ceil(3 * FairyS), x + Ceil(3 * FairyS), c, mass))
				{
				d := pred = "" ? -mass : Abs(c - pred)
				if (best = "" or d < bd)
					best := c, bd := d
				}
			rs := -1
			}
		x += st
		}
	if (best = "")
		return false
	cx := best
	return true
}

FairyCapAt(lo, hi, ByRef cx, ByRef mass) {
	global pNoteBits, NoteW, FairyR1, FairyR2, FairyR3, FairyCore, FairyS
	lo := lo < 0 ? 0 : lo
	hi := hi > NoteW - 1 ? NoteW - 1 : hi
	p1 := pNoteBits + FairyR1, p2 := pNoteBits + FairyR2, p3 := pNoteBits + FairyR3
	sm := 0, sx := 0, w := 0, x := lo
	while (x <= hi)
		{
		o := x * 4, c := 0
		v := NumGet(p1 + o, 0, "UInt"), g := (v >> 8) & 255
		if (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			c++
		v := NumGet(p2 + o, 0, "UInt"), g := (v >> 8) & 255
		if (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			c++
		v := NumGet(p3 + o, 0, "UInt"), g := (v >> 8) & 255
		if (g - (v & 255) >= 28 and g - ((v >> 16) & 255) >= 8)
			c++
		if (c)
			sm += c, sx += c * x, w++
		x++
		}
	if (sm < 9 * FairyS or w < 3 * FairyS or w > 22 * FairyS)
		return false
	cx := sx / sm
	mass := sm
	o := Round(cx) * 4
	dk := 0
	for i, ro in FairyCore
		{
		v := NumGet(pNoteBits + ro + o, 0, "UInt"), b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
		m := b > g ? b : g
		m := m > r ? m : r
		if (m < 75)
			dk++
		}
	return dk >= 4
}

FairyStep(t) {
	global FairyReady, FairyGaps, FairyGap, FairyLastT, FairyS, FairyBx, FairyXa, FairyXb
	global FairyOn, FairyT0, FairySeenT, FairyFirstT, FairyPrevHc, FairySy, FairyDone, FairyV, FairyLastX, FairyLastXT
	if (!FairyReady)
		return
	if (FairyLastT != "")
		FairyGap := RodGapAdd(FairyGaps, t - FairyLastT)
	FairyLastT := t
	hc := -1
	hl := 0
	ok := false
	stable := false
	if (FairyHole(hc, hl) and hl >= 10 * FairyS)
		{
		if (FairyFirstT = "")
			FairyFirstT := t
		ok := (hl >= 30 * FairyS and hl <= 44 * FairyS and FairyWide(hc))
		stable := (ok and FairyPrevHc != "" and Abs(hc - FairyPrevHc) <= FairyS + 0.5)
		FairyPrevHc := ok ? hc : ""
		}
	else
		{
		FairyFirstT := ""
		FairyPrevHc := ""
		}
	if (!FairyOn)
		{
		if (stable and t - FairyFirstT >= 0.2)
			{
			if (FairySeenT = "" or t - FairySeenT >= 1.0 or !FairyDone)
				{
				FairyObsClear()
				FairyOn := true
				FairyT0 := t
				FairySy := hc
				}
			FairySeenT := t
			}
		if (!FairyOn)
			return
		}
	else if (ok)
		{
		if (Abs(hc - FairySy) <= 2.5 * FairyS + 0.5)
			{
			FairySy += 0.2 * (hc - FairySy)
			FairySeenT := t
			}
		else if (stable)
			{
			FairyObsClear()
			FairySy := hc
			FairyT0 := t
			FairySeenT := t
			}
		}
	if (t - FairySeenT > 0.35 or t - FairyT0 > 2.5)
		{
		FairyOn := false
		return
		}
	if (FairyDone or !FairyRows(FairySy))
		return
	pred := ""
	got := false
	if (FairyLastX != "")
		{
		dt := t - FairyLastXT
		dir := FairyLastX < FairyBx ? 1 : -1
		v := FairyV != "" ? FairyV : dir * 443 * FairyS
		pred := FairyLastX + v * dt
		w := 24 * FairyS + (FairyV != "" ? 0.2 : 0.8) * 443 * FairyS * dt
		xa := Round(pred - w), xb := Round(pred + w)
		xa := xa < FairyXa ? FairyXa : xa
		xb := xb > FairyXb ? FairyXb : xb
		if (xb > xa)
			got := FairyCap(xa, xb, pred, cx)
		}
	if (!got)
		got := FairyCap(FairyXa, FairyXb, pred, cx)
	if (got)
		FairyObserve(t, cx)
	FairyFire(t)
}

FairyObserve(t, x) {
	global FairyTs, FairyXs, FairyV, FairyTArr, FairyRej, FairyLastX, FairyLastXT, FairyStillT, FairyObsT, FairyBx, FairyS, FairyDone, FairyFd, FairyGap
	FairyObsT := t
	if (FairyLastX != "" and Abs(x - FairyLastX) < 0.4 * FairyS)
		{
		if (FairyStillT = "")
			FairyStillT := FairyLastXT
		sd := 2.5 * FairyFd > 0.15 ? 2.5 * FairyFd : 0.15
		if (FairyV != "" and t - FairyStillT >= sd and Abs(FairyV) * (t - FairyStillT) >= 6 * FairyS)
			FairyDone := 2
		return
		}
	FairyStillT := ""
	n := FairyTs.Length()
	if (FairyV != "" and n >= 3)
		{
		gt := 443 * FairyS * FairyFd
		if (Abs(x - (FairyBx + FairyV * (t - FairyTArr))) > (gt > 18 * FairyS ? gt : 18 * FairyS))
			{
			FairyRej++
			if (FairyRej >= 3)
				FairyTs := [], FairyXs := [], FairyV := "", FairyTArr := "", FairyRej := 0, FairyLastX := "", FairyLastXT := ""
			return
			}
		}
	else if (n)
		{
		dt := t - FairyTs[n]
		d := x - FairyXs[n]
		if (dt <= 0 or Abs(d) > 1500 * FairyS * dt + 12 * FairyS or d * (FairyBx - FairyXs[n]) <= 0)
			FairyTs := [], FairyXs := [], FairyV := "", FairyTArr := ""
		}
	FairyRej := 0
	FairyLastX := x
	FairyLastXT := t
	FairyTs.Push(t)
	FairyXs.Push(x)
	if (FairyTs.Length() > 40)
		FairyTs.RemoveAt(1), FairyXs.RemoveAt(1)
	FairyFd := RodFrame(FairyTs, FairyGap)
	FairyFit()
}

FairyFit() {
	global FairyTs, FairyXs, FairyV, FairyTArr, FairyBx, FairyS, FairyFd
	n := FairyTs.Length()
	if (n < 3 or FairyTs[n] - FairyTs[1] < 0.06)
		{
		FairyV := "", FairyTArr := ""
		return
		}
	t0 := FairyTs[1]
	st := 0, sx := 0, stt := 0, stx := 0
	Loop, %n%
		{
		a := FairyTs[A_Index] - t0, b := FairyXs[A_Index]
		st += a, sx += b, stt += a * a, stx += a * b
		}
	den := n * stt - st * st
	if (den <= 0)
		return
	k := (n * stx - st * sx) / den
	c := (sx - k * st) / n
	worst := 0, wi := 0
	Loop, %n%
		{
		e := Abs(FairyXs[A_Index] - (c + k * (FairyTs[A_Index] - t0)))
		if (e > worst)
			worst := e, wi := A_Index
		}
	if (worst > 7 * FairyS and worst > 0.6 * 443 * FairyS * FairyFd)
		{
		FairyTs.RemoveAt(wi), FairyXs.RemoveAt(wi)
		FairyV := "", FairyTArr := ""
		return
		}
	sp := Abs(k)
	if (k * (FairyBx - FairyXs[n]) <= 0)
		return
	FairyV := "", FairyTArr := ""
	nom := (sp > 313 * FairyS ? 443.0 : 221.5) * FairyS
	tol := 0.15 + 1.5 * FairyFd / (FairyTs[n] - FairyTs[1])
	tol := tol > 0.3 ? 0.3 : tol
	if (Abs(sp - nom) > tol * nom)
		return
	k := k > 0 ? nom : -nom
	sa := 0
	Loop, %n%
		sa += FairyTs[A_Index] - (FairyXs[A_Index] - FairyBx) / k
	FairyV := k
	FairyTArr := sa / n
}

FairyFire(t) {
	global FairyDone, FairyV, FairyTArr, FairyTs, FairyT0, FairyObsT, FairyGap, FairyFd, FairyKeyMs, FairyPlanT, FairyPressT
	global FairyS, FairyKey
	if (FairyDone or FairyV = "" or FairyTs.Length() < 4 or t - FairyT0 < 0.08)
		return
	T := FairyTArr - RodKeyLead(FairyKeyMs, FairyGap, FairyFd)
	FairyPlanT := T
	now := RodNow()
	late := 38.0 * FairyS / Abs(FairyV)
	if (now > T + (late > 0.03 ? late : 0.03))
		{
		FairyDone := 3
		return
		}
	if (T - now > FairyGap)
		return
	if (FairyObsT = "" or now - FairyObsT > (FairyGap * 2.5 > 0.05 ? FairyGap * 2.5 : 0.05))
		return
	if (T > now)
		PreciseSleep((T - now) * 1000.0)
	RodKeyPress(RodKeySend(FairyKey))
	FairyPressT := RodNow()
	FairyDone := 1
}

RbTopY() {
	global WindowWidth, WindowHeight
	y := 0.3855 * WindowHeight - 1.4 * Max(0.1323 * WindowHeight, 0.0744 * WindowWidth)
	return y < 0 ? 0.0 : y
}

RbReset() {
	global WindowWidth, WindowHeight, FishBarLeft, NoteTop, NoteW, NoteFullH, pNoteBits
	global RbReady, RbOx, RbOy, RbR0, RbHs, RbMcx, RbMcy, RbGeoW, RbGeoH, RbLcx, RbLcy, RbLR, RbGaps, RbGap, RbLastT
	global RbOn, RbSeenT, RbFindN, RbParkN, RbBackN, RbBarWs, RbBarWR, RbBarC, RbFishC, RbFishT, RbFresh, RbFreshT, RbStA, RbStT
	RbFresh := false
	RbFreshT := ""
	RbStA := ""
	RbStT := ""
	RbBarWs := []
	RbBarWR := 0
	RbBarC := ""
	RbFishC := ""
	RbFishT := ""
	RbReady := false
	RbOn := false
	RbLastT := ""
	RbFindN := 0
	RbParkN := 0
	RbBackN := 0
	if (!pNoteBits or NoteW < 32 or NoteFullH < 32 or WindowWidth < 200 or WindowHeight < 150)
		return
	W := WindowWidth, H := WindowHeight
	if (RbGeoW != W or RbGeoH != H)
		{
		RbGeoW := W
		RbGeoH := H
		RbLcx := ""
		RbLcy := ""
		RbLR := ""
		}
	if (!IsObject(RbGaps))
		RbGaps := []
	if (RbGap = "")
		RbGap := 1 / 60
	RbOx := Round(FishBarLeft)
	RbOy := NoteTop
	RbR0 := 0.13035 * H
	RbHs := 1.4 * Max(0.1323 * H, 0.0744 * W)
	RbMcx := 0.5 * W - 0.2 - RbOx
	RbMcy := 0.3855 * H - RbOy
	if (RbLcx != "")
		RbSetGeo(RbLcx - RbOx, RbLcy - RbOy, RbLR)
	else
		RbSetGeo(RbMcx, RbMcy, RbR0)
	RbReady := true
}

RbDiskClear() {
	global RbTs, RbUs, RbW, RbS0, RbLap, RbArcOk, RbArcPrev, RbTgt, RbPrevA, RbPrevAT, RbStillT, RbDone, RbAppT, RbReadT, RbPlanT, RbLastA, RbFd, RbGap
	global RbLearnOn, RbLearnA, RbLearnT0, RbPressS0, RbPressW, RbLearnR, RbXtra, RbXtra0, RbRim0
	RbRim0 := ""
	RbLearnR := ""
	RbXtra := 0
	RbXtra0 := 0
	RbFd := RbGap
	RbLearnOn := false
	RbLearnA := ""
	RbLearnT0 := ""
	RbPressS0 := ""
	RbPressW := ""
	RbTs := []
	RbUs := []
	RbW := ""
	RbS0 := ""
	RbLap := ""
	RbArcOk := false
	RbArcPrev := ""
	RbTgt := ""
	RbPrevA := ""
	RbPrevAT := ""
	RbStillT := ""
	RbDone := 0
	RbAppT := ""
	RbReadT := ""
	RbPlanT := ""
	RbLastA := ""
}

RbOff(cx, cy, r, k) {
	global NoteW, NoteFullH, RbSin, RbCos
	x := Round(cx + r * RbSin[k + 1]), y := Round(cy - r * RbCos[k + 1])
	if (x < 0 or y < 0 or x > NoteW - 1 or y > NoteFullH - 1)
		return -1
	return (y * NoteW + x) * 4
}

RbSetGeo(cx, cy, R) {
	global NoteW, NoteFullH, RbSin, RbCos, RbGeoX, RbGeoY, RbGeoR, RbGeoNW, RbGeoNH, RbTNc, RbTNf1, RbTNf2, RbTArc
	if (!IsObject(RbSin))
		{
		RbSin := [], RbCos := []
		Loop, 720
			{
			a := (A_Index - 1) * 0.5 * 0.017453292519943295
			RbSin.Push(Sin(a)), RbCos.Push(Cos(a))
			}
		}
	if (RbGeoX = cx and RbGeoY = cy and RbGeoR = R and RbGeoNW = NoteW and RbGeoNH = NoteFullH and IsObject(RbTArc))
		return
	RbGeoX := cx, RbGeoY := cy, RbGeoR := R, RbGeoNW := NoteW, RbGeoNH := NoteFullH
	RbTNc := [], RbTNf1 := [], RbTNf2 := [], RbTArc := []
	Loop, 180
		RbTNc.Push(RbOff(cx, cy, 0.80 * R, (A_Index - 1) * 4))
	Loop, 720
		{
		k := A_Index - 1
		RbTNf1.Push(RbOff(cx, cy, 0.78 * R, k))
		RbTNf2.Push(RbOff(cx, cy, 0.84 * R, k))
		RbTArc.Push(RbOff(cx, cy, 0.91 * R, k))
		}
}

RbIsDisk() {
	global RbGeoX, RbGeoY, RbGeoR
	return RbIsDiskAt(RbGeoX, RbGeoY, RbGeoR)
}

RbIsDiskAt(cx, cy, R) {
	global pNoteBits, RbSin
	if (!IsObject(RbSin))
		RbSetGeo(cx, cy, R)
	pb := pNoteBits
	dk := 0, bad := 0
	Loop, 32
		{
		odd := A_Index & 1
		o := RbOff(cx, cy, odd ? 0.45 * R : 0.62 * R, Mod((A_Index - 1) // 2 * 45 + (odd ? 0 : 22), 720))
		if (o < 0)
			{
			if (++bad > 4)
				return false
			continue
			}
		v := NumGet(pb + o, 0, "UInt")
		if ((v & 255) < 80 and ((v >> 8) & 255) < 80 and ((v >> 16) & 255) < 80)
			dk++
		else if (++bad > 4)
			return false
		}
	if (dk < 28)
		return false
	lt := 0
	Loop, 8
		{
		o := RbOff(cx, cy, 0.18 * R, (A_Index - 1) * 90 + 20)
		if (o < 0)
			continue
		v := NumGet(pb + o, 0, "UInt")
		if ((v & 255) > 90 or ((v >> 8) & 255) > 90 or ((v >> 16) & 255) > 90)
			lt++
		}
	return lt >= 5
}

RbSearch() {
	global pNoteBits, NoteW, NoteFullH, RbMcx, RbMcy, RbHs, RbR0, RbBackN
	if (RbBackN > 0)
		{
		RbBackN--
		return false
		}
	g := Round(0.2 * RbR0)
	g := g < 2 ? 2 : g
	x0 := Round(RbMcx - RbHs), x1 := Round(RbMcx + RbHs), y0 := Round(RbMcy - RbHs), y1 := Round(RbMcy + RbHs)
	x0 := x0 < 0 ? 0 : x0
	y0 := y0 < 0 ? 0 : y0
	x1 := x1 > NoteW - 1 ? NoteW - 1 : x1
	y1 := y1 > NoteFullH - 1 ? NoteFullH - 1 : y1
	n := 0, sx := 0, sy := 0
	y := y0
	while (y <= y1)
		{
		pr := pNoteBits + y * NoteW * 4
		x := x0
		while (x <= x1)
			{
			v := NumGet(pr + x * 4, 0, "UInt")
			if ((v & 255) < 50 and ((v >> 8) & 255) < 50 and ((v >> 16) & 255) < 50)
				n++, sx += x, sy += y
			x += g
			}
		y += g
		}
	if (n * g * g < 1.6 * RbR0 * RbR0)
		return false
	cx := sx / n, cy := sy / n, R := RbR0
	ok := RbRing(cx, cy, R) and RbRing(cx, cy, R)
	if (!ok or R < 0.6 * RbR0 or R > 1.6 * RbR0 or !RbIsDiskAt(cx, cy, R))
		{
		RbBackN := 4
		return false
		}
	RbSetGeo(cx, cy, R)
	return true
}

RbRing(ByRef cx, ByRef cy, ByRef R) {
	global pNoteBits, NoteW, NoteFullH, RbSin, RbCos
	if (!IsObject(RbSin))
		RbSetGeo(cx, cy, R)
	xs := [], ys := []
	Loop, 16
		{
		k := (A_Index - 1) * 45
		s := RbSin[k + 1], c := RbCos[k + 1]
		r := Floor(0.85 * R)
		re := Ceil(1.2 * R)
		hit := -1
		while (r <= re)
			{
			ok := true
			Loop, 2
				{
				x := Round(cx + (r + A_Index - 1) * s), y := Round(cy - (r + A_Index - 1) * c)
				if (x < 0 or y < 0 or x > NoteW - 1 or y > NoteFullH - 1)
					{
					ok := false
					break
					}
				v := NumGet(pNoteBits + (y * NoteW + x) * 4, 0, "UInt")
				if (!((v & 255) <= 18 and ((v >> 8) & 255) <= 18 and ((v >> 16) & 255) <= 18))
					{
					ok := false
					break
					}
				}
			if (ok)
				{
				hit := r - 0.5
				break
				}
			r++
			}
		if (hit > 0)
			xs.Push(hit * s), ys.Push(-hit * c)
		}
	Loop, 2
		{
		n := xs.Length()
		if (n < 10)
			return false
		a11 := 0, a12 := 0, a13 := 0, a22 := 0, a23 := 0, b1 := 0, b2 := 0, b3 := 0
		Loop, %n%
			{
			x := xs[A_Index], y := ys[A_Index], z := -(x * x + y * y)
			a11 += x * x, a12 += x * y, a13 += x, a22 += y * y, a23 += y
			b1 += x * z, b2 += y * z, b3 += z
			}
		det := a11 * (a22 * n - a23 * a23) - a12 * (a12 * n - a23 * a13) + a13 * (a12 * a23 - a22 * a13)
		if (Abs(det) < 1e-9)
			return false
		d1 := b1 * (a22 * n - a23 * a23) - a12 * (b2 * n - a23 * b3) + a13 * (b2 * a23 - a22 * b3)
		d2 := a11 * (b2 * n - b3 * a23) - b1 * (a12 * n - a23 * a13) + a13 * (a12 * b3 - b2 * a13)
		d3 := a11 * (a22 * b3 - a23 * b2) - a12 * (a12 * b3 - b2 * a13) + b1 * (a12 * a23 - a22 * a13)
		D := d1 / det, E := d2 / det, F := d3 / det
		ncx := -D / 2, ncy := -E / 2
		rr := ncx * ncx + ncy * ncy - F
		if (rr <= 0)
			return false
		rin := Sqrt(rr)
		worst := 0, wi := 0
		Loop, %n%
			{
			e := Abs(Sqrt((xs[A_Index] - ncx) ** 2 + (ys[A_Index] - ncy) ** 2) - rin)
			if (e > worst)
				worst := e, wi := A_Index
			}
		if (worst <= 1.5 + 0.01 * rin)
			{
			cx += ncx, cy += ncy, R := rin * 1.017
			return true
			}
		xs.RemoveAt(wi), ys.RemoveAt(wi)
		}
	return false
}

RbNeedle(pred, sp := 45) {
	global pNoteBits, RbTNc, RbTNf1, RbTNf2, RbXtra
	pb := pNoteBits
	wf := []
	any := false
	wn := 0
	RbXtra := 0
	for i, o in RbTNc
		{
		w := 0
		if (o >= 0)
			{
			v := NumGet(pb + o, 0, "UInt"), b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
			if (b >= 170 and g >= 170 and r >= 170)
				{
				mn := b < g ? b : g
				mn := mn < r ? mn : r
				mx := b > g ? b : g
				mx := mx > r ? mx : r
				if (mx - mn <= sp)
					w := 1, any := true, wn++
				}
			}
		wf.Push(w)
		}
	if (!any)
		return -1
	s0 := 0
	Loop, 180
		{
		if (!wf[A_Index])
			{
			s0 := A_Index - 1
			break
			}
		}
	if (wf[s0 + 1])
		return -1
	best := -1, bd := 0, rs := -1, k := 1
	while (k <= 181)
		{
		j := Mod(s0 + k, 180)
		on := k <= 180 and wf[j + 1]
		if (on and rs < 0)
			rs := s0 + k
		else if (!on and rs >= 0)
			{
			ln := s0 + k - rs
			mid := Mod((rs + (ln - 1) / 2.0) * 2.0, 360.0)
			d := pred = "" ? -ln : Abs(RodWrap(mid - pred))
			if (best < 0 or d < bd)
				best := rs, bl := ln, bd := d
			rs := -1
			}
		k++
		}
	if (best < 0 or bl > 8)
		return -1
	RbXtra := wn - bl
	lo := best * 4 - 6, hi := (best + bl - 1) * 4 + 6
	sw := 0, sa := 0, f := -1, l := -1, k := lo
	while (k <= hi)
		{
		j := Mod(k, 720)
		j := j < 0 ? j + 720 : j
		c := 0
		for i, tb in [RbTNf1, RbTNf2]
			{
			o := tb[j + 1]
			if (o < 0)
				continue
			v := NumGet(pb + o, 0, "UInt"), b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
			if (b < 170 or g < 170 or r < 170)
				continue
			mn := b < g ? b : g
			mn := mn < r ? mn : r
			mx := b > g ? b : g
			mx := mx > r ? mx : r
			if (mx - mn <= sp)
				c++
			}
		if (c)
			{
			sw += c, sa += c * k
			if (f < 0)
				f := k
			l := k
			}
		k++
		}
	if (sw < 2 or (l - f + 1) * 0.5 > 16)
		return -1
	a := Mod(sa / sw * 0.5, 360.0)
	return a < 0 ? a + 360.0 : a
}

RbArcRead(na) {
	global pNoteBits, RbTArc, RbArcOk, RbArcPrev, RbTgt
	if (na < 0)
		return
	pb := pNoteBits
	cl := []
	k := 1
	while (k <= 720)
		{
		c := 0
		o := RbTArc[k]
		if (o >= 0)
			{
			v := NumGet(pb + o, 0, "UInt")
			if ((v & 255) >= 150 or ((v >> 8) & 255) >= 150 or ((v >> 16) & 255) >= 150)
				c := RbArcCls(v)
			}
		cl.Push(c)
		k += 2
		}
	runs := RbRuns(cl, 1)
	arc := ""
	for i, rn in runs
		{
		if (rn[2] >= 20 and rn[2] <= 160)
			{
			if (arc != "")
				return
			arc := rn
			}
		}
	if (arc = "")
		{
		RbArcPrev := ""
		return
		}
	RbArcEdge(arc, 1, lo, hi)
	wd := hi - lo
	if (na >= 0 and RodWrap(na - lo) >= -8 and RodWrap(na - hi) <= 8)
		return
	if (wd < 20 or wd > 160)
		{
		RbArcPrev := ""
		return
		}
	tg := Mod(lo + wd / 2.0 + 360.0, 360.0)
	yn := 0
	for i, rn in RbRuns(cl, 2)
		{
		if (rn[2] >= 3 and Mod(rn[1] - arc[1] + 360, 360) < arc[2])
			{
			yn++
			yrun := rn
			}
		}
	if (yn = 1)
		{
		RbArcEdge(yrun, 2, ylo, yhi)
		tg := Mod(ylo + (yhi - ylo) / 2.0 + 360.0, 360.0)
		}
	if (RbArcPrev != "" and Abs(RodWrap(tg - RbArcPrev)) <= 2)
		{
		RbArcOk := true
		RbTgt := tg
		RbLog("arc tgt=" . Round(tg, 1) . " w=" . Round(wd, 1) . " y=" . (yn = 1 ? Round(yhi - ylo, 1) : "-"))
		}
	RbArcPrev := tg
}

RbArcCls(v) {
	b := v & 255, g := (v >> 8) & 255, r := (v >> 16) & 255
	mx := b > g ? b : g
	mx := mx > r ? mx : r
	mn := b < g ? b : g
	mn := mn < r ? mn : r
	d := mx - mn
	if (mx < 150 or d * 255 < 90 * mx)
		return 0
	if (mx = r)
		h := 60.0 * (g - b) / d
	else if (mx = g)
		h := 120.0 + 60.0 * (b - r) / d
	else
		h := 240.0 + 60.0 * (r - g) / d
	return (h >= 40 and h <= 75) ? 2 : 1
}

RbArcEdge(rn, lvl, ByRef lo, ByRef hi) {
	global pNoteBits, RbTArc
	a := 2 * rn[1]
	e := 2 * (rn[1] + rn[2] - 1)
	o := RbTArc[Mod(a + 719, 720) + 1]
	if (o >= 0 and RbArcCls(NumGet(pNoteBits + o, 0, "UInt")) >= lvl)
		a--
	o := RbTArc[Mod(e + 1, 720) + 1]
	if (o >= 0 and RbArcCls(NumGet(pNoteBits + o, 0, "UInt")) >= lvl)
		e++
	lo := a * 0.5 - 0.25
	hi := (e + 1) * 0.5 - 0.25
}

RbRuns(cl, lvl) {
	n := cl.Length()
	s0 := -1
	Loop, %n%
		{
		if (cl[A_Index] < lvl)
			{
			j := A_Index
			nx := j = n ? 1 : j + 1
			pv := j = 1 ? n : j - 1
			if (!(cl[nx] >= lvl and cl[pv] >= lvl))
				{
				s0 := j - 1
				break
				}
			}
		}
	out := []
	if (s0 < 0)
		return out
	rs := -1, k := 1
	while (k <= n)
		{
		j := Mod(s0 + k, n)
		on := cl[j + 1] >= lvl
		if (!on and rs >= 0)
			{
			nx := Mod(j + 1, n)
			if (k < n and cl[nx + 1] >= lvl)
				on := true
			}
		if (on and rs < 0)
			rs := k
		else if (!on and rs >= 0)
			{
			out.Push([Mod(s0 + rs, n), k - rs])
			rs := -1
			}
		k++
		}
	if (rs >= 0)
		out.Push([Mod(s0 + rs, n), n + 1 - rs])
	return out
}

RbLog(m) {
}

RbSee(t, pres) {
}

RbStep(t) {
	global RbReady, RbGaps, RbGap, RbLastT, RbOn, RbSeenT, RbFindN, RbDone, RbAppT, RbReadT, RbArcOk, RbW, RbS0, RbTs, RbUs, RbLastA
	global RbLcx, RbLcy, RbLR, RbOx, RbOy, RbGeoX, RbGeoY, RbGeoR, RbMcx, RbMcy, RbR0, RbFresh, RbFreshT, RbStA, RbStT
	global RbTgt, RbMdQ, PrecisionDownAt, PrecisionResendAt, QpcFreq, PfCap
	if (!RbReady)
		return
	if (RbLastT != "")
		RbGap := RodGapAdd(RbGaps, t - RbLastT)
	RbLastT := t
	if (PrecisionResendAt != RbMdQ)
		{
		RbMdQ := PrecisionResendAt
		if (PrecisionResendAt)
			RbLog("mdown q=" . Round(PrecisionResendAt / QpcFreq, 4) . (PrecisionResendAt = PrecisionDownAt ? "" : " again"))
		}
	pres := RbIsDisk()
	if (!pres and !RbOn)
		{
		RbStT := ""
		RbFindN++
		if (Mod(RbFindN, RbLcx = "" ? 2 : 8) = 0 and RbSearch())
			pres := true
		}
	if (pres)
		{
		if (!RbOn)
			{
			if (!RbFresh and (RbSeenT = "" or t - RbSeenT >= 0.6 or !RbDone))
				{
				RbFresh := true
				RbFreshT := t
				RbStT := ""
				RbStA := ""
				RbDone := 0
				RbLog("seen q=" . Round(t, 4))
				}
			if (RbFresh)
				{
				st := RbSettle(t)
				if (st or t - RbFreshT >= 0.6)
					{
					RbFresh := false
					if (st or (RbStT != "" and t - RbStT >= 0.08))
						RbLcx := RbGeoX + RbOx, RbLcy := RbGeoY + RbOy, RbLR := RbGeoR
					else
						RbGeoBack()
					RbDiskClear()
					RbOn := true
					RbAppT := st ? t : RbFreshT + 0.3
					RbCursorCheck()
					RbLog("on q=" . Round(t, 4) . " st=" . (st ? 1 : 0) . " c=" . Round(RbGeoX + RbOx, 1) . "," . Round(RbGeoY + RbOy, 1) . " r=" . Round(RbGeoR, 1) . " gap=" . Round(RbGap * 1000, 1) . " cap=" . PfCap)
					}
				}
			}
		RbSeenT := t
		}
	else if (RbFresh and t - RbSeenT > 0.25)
		{
		RbFresh := false
		RbGeoBack()
		}
	if (!RbOn)
		return
	if (t - RbSeenT > 0.25)
		{
		RbOn := false
		RbLog("off q=" . Round(t, 4) . " done=" . RbDone . " arc=" . (RbArcOk ? 1 : 0) . " w=" . (RbW = "" ? "-" : Round(RbW)))
		return
		}
	if (RbDone = 1)
		{
		RbLearn(t, pres)
		RbSee(t, pres)
		return
		}
	if (RbDone or t - RbAppT > 4.0)
		return
	pred := ""
	if (RbW != "")
		pred := Mod(RbW * (t - RbS0), 360.0)
	else if (RbLastA != "")
		pred := RbLastA
	a := RbNeedle(pred)
	if (!RbArcOk)
		RbArcRead(a)
	if (a >= 0)
		{
		RbReadT := t
		RbLastA := a
		if (!RbTaken(t, a))
			RbObserve(t, a)
		else
			RbLog("taken q=" . Round(t, 4) . " a=" . Round(a, 1) . " tgt=" . (RbArcOk ? Round(RbTgt, 1) : "-"))
		}
	RbFire(t)
}

RbGeoBack() {
	global RbLcx, RbLcy, RbLR, RbOx, RbOy
	if (RbLcx != "")
		RbSetGeo(RbLcx - RbOx, RbLcy - RbOy, RbLR)
}

RbSettle(t) {
	global RbGeoX, RbGeoY, RbGeoR, RbR0, RbStA, RbStT, RbLcx, RbLcy, RbLR, RbOx, RbOy
	cx := RbGeoX, cy := RbGeoY, R := RbGeoR
	ok := RbRing(cx, cy, R) and R >= 0.6 * RbR0 and R <= 1.6 * RbR0 and RbIsDiskAt(cx, cy, R)
	if (!ok and RbLcx != "" and Abs(RbGeoX - (RbLcx - RbOx)) + Abs(RbGeoY - (RbLcy - RbOy)) + Abs(RbGeoR - RbLR) > 0.01)
		{
		cx := RbLcx - RbOx, cy := RbLcy - RbOy, R := RbLR
		ok := RbRing(cx, cy, R) and R >= 0.6 * RbR0 and R <= 1.6 * RbR0 and RbIsDiskAt(cx, cy, R)
		}
	if (!ok)
		{
		RbStT := ""
		return false
		}
	if (Abs(cx - RbGeoX) > 1 or Abs(cy - RbGeoY) > 1 or Abs(R - RbGeoR) > 1)
		{
		RbSetGeo(cx, cy, R)
		RbStT := t
		RbStA := ""
		return false
		}
	if (RbStT = "")
		{
		RbStT := t
		RbStA := ""
		}
	a := RbNeedle("")
	if (a < 0)
		return false
	if (RbStA = "")
		{
		RbStA := a
		return false
		}
	return t - RbStT >= 0.08 and Abs(RodWrap(a - RbStA)) > 1.5
}

RbRim() {
	global pNoteBits, NoteW, NoteFullH, RbSin, RbCos, RbGeoX, RbGeoY, RbGeoR
	out := []
	for i, k in [0, 45, 90, 135, 585, 630, 675]
		{
		s := RbSin[k + 1], c := RbCos[k + 1]
		r := Floor(0.85 * RbGeoR)
		re := Ceil(1.2 * RbGeoR)
		hit := -1
		while (r <= re)
			{
			ok := true
			Loop, 2
				{
				x := Round(RbGeoX + (r + A_Index - 1) * s), y := Round(RbGeoY - (r + A_Index - 1) * c)
				if (x < 0 or y < 0 or x > NoteW - 1 or y > NoteFullH - 1)
					{
					ok := false
					break
					}
				v := NumGet(pNoteBits + (y * NoteW + x) * 4, 0, "UInt")
				if (!((v & 255) <= 18 and ((v >> 8) & 255) <= 18 and ((v >> 16) & 255) <= 18))
					{
					ok := false
					break
					}
				}
			if (ok)
				{
				hit := r
				break
				}
			r++
			}
		out.Push(hit)
		}
	return out
}

RbHeld() {
	global RbRim0
	if (!IsObject(RbRim0))
		return false
	n := 0
	for i, h in RbRim()
		{
		b := RbRim0[i]
		if (h < 0 or b < 0)
			continue
		if (Abs(h - b) > 1)
			return false
		n++
		}
	return n >= 5
}

RbTaken(t, a) {
	global RbPrevA, RbPrevAT, RbStillT, RbDone, RbFd
	pa := RbPrevA, pt := RbPrevAT
	RbPrevA := a, RbPrevAT := t
	if (pa = "" or Abs(RodWrap(a - pa)) > 1.5)
		{
		RbStillT := ""
		return false
		}
	if (RbStillT = "")
		RbStillT := pt
	if (t - RbStillT >= (2.5 * RbFd > 0.15 ? 2.5 * RbFd : 0.15))
		{
		RbDone := 2
		return true
		}
	return false
}

RbObserve(t, a) {
	global RbTs, RbUs, RbW, RbFd, RbGap
	n := RbTs.Length()
	if (n)
		{
		t1 := RbTs[n], u1 := RbUs[n]
		if (Abs(RodWrap(a - u1)) < 0.3)
			return
		if (RbW != "" and n >= 5)
			{
			pr := u1 + RbW * (t - t1)
			u := a + 360.0 * Round((pr - a) / 360.0)
			if (Abs(u - pr) > (360 * RbFd > 25 ? 360 * RbFd : 25))
				return
			}
		else
			{
			d := Mod(a - u1, 360.0)
			d := d < 0 ? d + 360.0 : d
			u := u1 + d
			if (d > 1500 * (t - t1) + 15)
				return
			}
		}
	else
		u := a
	RbTs.Push(t)
	RbUs.Push(u)
	if (RbTs.Length() > 20)
		RbTs.RemoveAt(1), RbUs.RemoveAt(1)
	RbFd := RodFrame(RbTs, RbGap)
	RbFit()
}

RbFit() {
	global RbTs, RbUs, RbW, RbS0, RbFd
	n := RbTs.Length()
	if (n < 5 or RbTs[n] - RbTs[1] < 0.08)
		return
	t0 := RbTs[1]
	st := 0, su := 0, stt := 0, stu := 0
	Loop, %n%
		{
		a := RbTs[A_Index] - t0, b := RbUs[A_Index]
		st += a, su += b, stt += a * a, stu += a * b
		}
	den := n * stt - st * st
	if (den <= 0)
		return
	k := (n * stu - st * su) / den
	c := (su - k * st) / n
	worst := 0, wi := 0
	Loop, %n%
		{
		e := Abs(RbUs[A_Index] - (c + k * (RbTs[A_Index] - t0)))
		if (e > worst)
			worst := e, wi := A_Index
		}
	if (worst > 6 and worst > 216 * RbFd)
		{
		RbTs.RemoveAt(wi), RbUs.RemoveAt(wi)
		return
		}
	nom := k > 254.6 ? 360.0 : 180.0
	tol := 0.15 + 1.5 * RbFd / (RbTs[n] - RbTs[1])
	tol := tol > 0.3 ? 0.3 : tol
	if (Abs(k - nom) <= tol * nom)
		k := nom
	if (k < 60 or k > 1500)
		return
	ss := 0
	Loop, %n%
		ss += RbTs[A_Index] - RbUs[A_Index] / k
	if (RbW = "")
		RbLog("fit w=" . Round(k, 1) . " n=" . n . " fd=" . Round(RbFd * 1000, 1))
	RbW := k
	RbS0 := ss / n
}

RbFire(t) {
	global RbDone, RbW, RbS0, RbTgt, RbArcOk, RbLap, RbAppT, RbGap, RbFd, RecordKeyMs, RbPlanT, RbReadT, RbPressT
	global RbLearnOn, RbLearnA, RbLearnT0, RbPressS0, RbPressW, RecordKey, RbLearnR, RbXtra, RbXtra0, RbRim0, RbLags, PfCap
	if (RbDone or RbW = "" or !RbArcOk)
		return
	now := RodNow()
	lead := RbLeadNow()
	base := RbS0 + RbTgt / RbW
	per := 360.0 / RbW
	if (RbLap = "" or base + RbLap * per - lead < now - (3.0 / RbW > 0.006 ? 3.0 / RbW : 0.006))
		{
		if (RbLap != "")
			RbLog("relap q=" . Round(now, 4) . " late=" . Round((now - (base + RbLap * per - lead)) * 1000, 1))
		e := (now > RbAppT + 0.2 ? now : RbAppT + 0.2) + lead
		RbLap := Ceil((e - base) / per)
		}
	T := base + RbLap * per - lead
	RbPlanT := T
	if (T - now > RbGap)
		return
	if (RbReadT = "" or now - RbReadT > (RbGap * 2.5 > 0.05 ? RbGap * 2.5 : 0.05))
		return
	if (T > now)
		PreciseSleep((T - now) * 1000.0)
	RodKeyPress(RodKeySend(RecordKey))
	RbPressT := RodNow()
	RbDone := 1
	RbPressS0 := RbS0
	RbPressW := RbW
	RbLearnA := ""
	RbLearnT0 := ""
	RbLearnR := RbReadT
	a0 := RbNeedle(RbTgt, 70)
	RbXtra0 := RbXtra
	RbRim0 := RbRim()
	RbLearnOn := Abs(RodWrap(RbTgt - 179)) > 62 and a0 >= 0 and RbIsDisk()
	RbLog("press q=" . Round(RbPressT, 4) . " late=" . Round((RbPressT - T) * 1000, 1) . " lead=" . Round(lead * 1000, 1) . " w=" . Round(RbW, 1) . " tgt=" . Round(RbTgt, 1) . " lap=" . RbLap . " gap=" . Round(RbGap * 1000, 1) . " fd=" . Round(RbFd * 1000, 1) . " read=" . Round((now - RbReadT) * 1000, 1) . " a0=" . Round(a0, 1) . " learn=" . (RbLearnOn ? 1 : 0) . " lags=" . (IsObject(RbLags) ? RbLags.Length() : 0) . " cap=" . PfCap)
}

RbLeadNow() {
	global RecordKeyMs, RbGap, RbFd, RbLags
	p := RodKeyLead(0, RbGap, RbFd)
	km := RodKeyLead(RecordKeyMs, RbGap, RbFd) - p
	if (!IsObject(RbLags) or !RbLags.Length())
		return p + km
	s := []
	for i, v in RbLags
		s.Push(v)
	while (s.Length() < 3)
		s.Push(p)
	return RbMed(s) + km
}

RbLearn(t, pres) {
	global RbPressT, RbPressS0, RbPressW, RbLastA, RbLearnOn, RbLearnA, RbLearnT0, RbFd, RbGap, RbAppT, RbLearnR, RbXtra, RbXtra0, RbTgt
	if (!RbLearnOn)
		return
	if (RbPressW = "" or RbPressS0 = "" or t - RbPressT > 0.25 or t - RbAppT >= 2.1)
		{
		RbLearnOn := false
		return
		}
	a := RbNeedle(RbTgt, 70)
	if (a < 0)
		return
	lag := RodWrap(RbPressW * (t - RbPressS0) - a)
	if (lag < -8 or (RbLearnR != "" and lag > RbPressW * (t - RbLearnR) + 8))
		return
	if (!RbHeld())
		{
		RbLearnOn := false
		return
		}
	RbLastA := a
	if (RbXtra - RbXtra0 >= 6 or !pres)
		{
		RbLearnOn := false
		RbLagAdd(a)
		return
		}
	gp := RbFd > 1.3 * RbGap ? RbFd : 0.0167
	if (lag >= RbPressW * gp + 3)
		{
		RbLearnOn := false
		RbLagAdd(a)
		return
		}
	if (RbLearnA != "")
		{
		d := RodWrap(a - RbLearnA)
		m := 0.4 * RbPressW * (t - RbLearnT0)
		if (Abs(d) <= (m < 1.2 ? m : 1.2))
			{
			if (t - RbLearnT0 < gp)
				return
			RbLearnOn := false
			RbLagAdd(a)
			return
			}
		if (d < -1.2 or d > RbPressW * (t - RbLearnT0) + 8)
			{
			RbLearnOn := false
			return
			}
		}
	RbLearnA := a
	RbLearnT0 := t
}

RbLagAdd(a) {
	global RbPressT, RbPressS0, RbPressW, RbLags
	k := Round(((RbPressT + 0.03 - RbPressS0) * RbPressW - a) / 360.0)
	lam := RbPressS0 + (a + 360.0 * k) / RbPressW - RbPressT
	RbLog("lag " . Round(lam * 1000, 1) . " a=" . Round(a, 1))
	if (lam < -0.01 or lam > 0.15)
		return
	if (!IsObject(RbLags))
		RbLags := []
	RbLags.Push(lam)
	if (RbLags.Length() > 9)
		RbLags.RemoveAt(1)
}

RbCursorCheck() {
	global RbParkN, RbGeoX, RbGeoY, RbGeoR, RbOx, RbOy
	if (RbParkN >= 3)
		return
	MouseGetPos, mx, my
	if (mx = "" or my = "")
		return
	dx := mx - (RbGeoX + RbOx), dy := my - (RbGeoY + RbOy)
	RbLog("cursor " . mx . "," . my)
	if (dx * dx + dy * dy <= (1.75 * RbGeoR) ** 2)
		{
		RbParkN++
		RbCursorPark()
		RbLog("park n=" . RbParkN)
		}
}

RbCursorPark() {
	global WindowWidth, WindowHeight, RbLcx, RbLcy, RbLR, RbGeoW, RbGeoH
	W := WindowWidth, H := WindowHeight
	if (W < 200 or H < 150)
		return
	if (RbLcx != "" and RbGeoW = W and RbGeoH = H)
		cx := RbLcx, cy := RbLcy, R := RbLR
	else
		cx := 0.5 * W, cy := 0.3855 * H, R := 0.1306 * H
	x := Round(cx + 2.1 * R), y := Round(cy)
	x := x > W - 3 ? W - 3 : (x < 2 ? 2 : x)
	y := y > H - 2 ? H - 2 : (y < 1 ? 1 : y)
	MouseMove, x, y, 0
	PreciseSleep(20)
	MouseMove, x + 1, y, 0
	PreciseSleep(20)
	MouseMove, x, y, 0
}

RbBox(o, tol) {
	b := [999, -999, 999, -999, 999, -999]
	Loop, % o.n
		{
		b[1] := Min(b[1], o.r[A_Index] - tol), b[2] := Max(b[2], o.r[A_Index] + tol)
		b[3] := Min(b[3], o.g[A_Index] - tol), b[4] := Max(b[4], o.g[A_Index] + tol)
		b[5] := Min(b[5], o.b[A_Index] - tol), b[6] := Max(b[6], o.b[A_Index] + tol)
		}
	return b
}

RbStop(v) {
	r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
	return (r <= 30 and g <= 30 and b <= 30 and Abs(r - g) <= 5 and Abs(r - b) <= 5 and Abs(g - b) <= 5)
}

RbEdge(o, tol, bx, y, x0, dir, gm, cw, ByRef cap) {
	global pCaptureBits, CaptureW
	p := pCaptureBits + y * CaptureW * 4
	last := -1, gap := 0, x := x0
	cap := false
	while (x >= 0 and x < CaptureW)
		{
		v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
		if ((r >= 40 and r - g >= 22 and r - b >= 22) or (o.n and r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			last := x, gap := 0
		else
			{
			if (last >= 0 and r <= 30 and g <= 30 and b <= 30 and Abs(r - g) <= 5 and Abs(r - b) <= 5 and Abs(g - b) <= 5)
				break
			gap += 2
			if (gap > gm)
				break
			}
		x += 2 * dir
		}
	if (last < 0)
		return -1
	x := last + dir
	if (x >= 0 and x < CaptureW)
		{
		v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
		if ((r >= 40 and r - g >= 22 and r - b >= 22) or (o.n and r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			last := x
		}
	k := 1
	while (k <= cw)
		{
		x := last + k * dir
		if (x < 0 or x >= CaptureW or RbStop(NumGet(p + x * 4, 0, "UInt")))
			{
			cap := true
			break
			}
		k++
		}
	return last
}

RbLongest(o, tol, bx, y, gm, ByRef rl, ByRef rr) {
	global pCaptureBits, CaptureW
	p := pCaptureBits + y * CaptureW * 4
	bl := -1, bn := 0, rs := -1, re := -1, st := false, x := 0
	while (x < CaptureW)
		{
		v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
		if ((r >= 40 and r - g >= 22 and r - b >= 22) or (o.n and r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			{
			if (rs < 0 or st or x - re > gm)
				{
				if (rs >= 0 and re - rs + 1 > bn)
					bn := re - rs + 1, bl := rs
				rs := x
				}
			re := x
			st := false
			}
		else if (rs >= 0 and r <= 30 and g <= 30 and b <= 30 and Abs(r - g) <= 5 and Abs(r - b) <= 5 and Abs(g - b) <= 5)
			st := true
		x += 2
		}
	if (rs >= 0 and re - rs + 1 > bn)
		bn := re - rs + 1, bl := rs
	if (bl < 0)
		return false
	rl := bl
	rr := bl + bn - 1
	return true
}

RbTrack(y) {
	global pCaptureBits, CaptureW
	p := pCaptureBits + y * CaptureW * 4
	need := Round(CaptureW * 0.005)
	need := need < 3 ? 3 : need
	n := 0, x := 0
	while (x < CaptureW)
		{
		if (RbStop(NumGet(p + x * 4, 0, "UInt")))
			{
			n++
			if (n >= need)
				return true
			}
		x += 8
		}
	return false
}

RbReelRows(ByRef ya, ByRef yb, ByRef yc) {
	global WindowWidth, WindowHeight, FishBarTop, CaptureH
	tb := 0.88251 * WindowHeight - 15.39 - Round(FishBarTop)
	tt := tb - (0.01548 * WindowWidth + 0.24) + 1
	ya := Round(tt + 0.5 * (tb - tt)), yb := Round(tt + 0.3 * (tb - tt)), yc := Round(tt + 0.65 * (tb - tt))
	ya := ya < 0 ? 0 : (ya > CaptureH - 1 ? CaptureH - 1 : ya)
	yb := yb < 0 ? 0 : (yb > CaptureH - 1 ? CaptureH - 1 : yb)
	yc := yc < 0 ? 0 : (yc > CaptureH - 1 ? CaptureH - 1 : yc)
}

RbScanAt(o, tol, bx, ya, yb, yc, cx, gm, cw, minW, ByRef l, ByRef r, ByRef cl, ByRef cr) {
	la := [], lc := [], ra := [], rc := []
	for i, yy in [ya, yb, yc]
		{
		l2 := RbEdge(o, tol, bx, yy, cx, -1, gm, cw, c1)
		r2 := RbEdge(o, tol, bx, yy, cx, 1, gm, cw, c2)
		if (l2 >= 0)
			{
			if (c1)
				lc.Push(l2)
			else
				la.Push(l2)
			}
		if (r2 >= 0)
			{
			if (c2)
				rc.Push(r2)
			else
				ra.Push(r2)
			}
		}
	if (lc.Length() + la.Length() < 2 or rc.Length() + ra.Length() < 2)
		return false
	cl := (lc.Length() > 0)
	cr := (rc.Length() > 0)
	l := RbMed(cl ? lc : la)
	r := RbMed(cr ? rc : ra)
	return (r - l + 1 >= minW)
}

RbReelScan() {
	global RbReelScanned, RbReelOk, RbBarL, RbBarW, RbBarC, RbBarWs, RbBarWR
	global CaptureW, CaptureH, FishBarLeft, BarLeftColor, BarRightColor, BarColorTolerance
	global RbFishX, RbFishC
	static bKey := "", bBox := "", bList := ""
	if (RbReelScanned)
		return RbReelOk
	RbReelScanned := true
	RbReelOk := false
	RbReelRows(ya, yb, yc)
	if (CaptureW < 40 or CaptureH < 4)
		{
		RbFishScan(ya, yb, yc)
		return false
		}
	if (RbTrack(ya) + RbTrack(yb) + RbTrack(yc) < 2)
		{
		RbBarC := ""
		RbFishX := -1
		RbFishC := ""
		return false
		}
	s := (BarRightColor = "" or BarRightColor = BarLeftColor) ? BarLeftColor : BarLeftColor . "," . BarRightColor
	tol := BarColorTolerance
	if tol is not number
		tol := 0
	if (bKey != s . "|" . tol)
		{
		bKey := s . "|" . tol
		bList := ColorListParse(s)
		bBox := RbBox(bList, tol)
		}
	gm := Round(CaptureW * 0.06)
	gm := gm < 14 ? 14 : gm
	cw := Round(CaptureW * 0.004)
	cw := cw < 3 ? 3 : cw
	minW := CaptureW * 0.12
	ok := false
	if (RbBarC != "")
		ok := RbScanAt(bList, tol, bBox, ya, yb, yc, Round(RbBarC - FishBarLeft), gm, cw, minW, l, r, cl, cr)
	if (!ok and RbLongest(bList, tol, bBox, ya, gm, l0, r0) and r0 - l0 + 1 >= minW)
		ok := RbScanAt(bList, tol, bBox, ya, yb, yc, (l0 + r0) // 2, gm, cw, minW, l, r, cl, cr)
	if (!ok and RbLongest(bList, tol, bBox, yc, gm, l0, r0) and r0 - l0 + 1 >= minW)
		ok := RbScanAt(bList, tol, bBox, ya, yb, yc, (l0 + r0) // 2, gm, cw, minW, l, r, cl, cr)
	w := ok ? r - l + 1 : 0
	if (ok and (w > CaptureW * 0.92 or !(cl or cr or (RbBarWR > 0 and Abs(w - RbBarWR) <= 0.06 * RbBarWR))))
		ok := false
	if (!ok)
		{
		RbBarC := ""
		RbFishScan(ya, yb, yc)
		return false
		}
	if (cl and cr and l > 1 and r < CaptureW - 2)
		{
		if (!IsObject(RbBarWs))
			RbBarWs := []
		RbBarWs.Push(w)
		if (RbBarWs.Length() > 9)
			RbBarWs.RemoveAt(1)
		if (RbBarWs.Length() >= 3)
			RbBarWR := RbMed(RbBarWs)
		}
	if (RbBarWR > 0 and w < 0.94 * RbBarWR)
		{
		if (cl and !cr)
			r := l + Round(RbBarWR) - 1, r := r > CaptureW - 1 ? CaptureW - 1 : r
		else if (cr and !cl)
			l := r - Round(RbBarWR) + 1, l := l < 0 ? 0 : l
		}
	RbBarL := FishBarLeft + l
	RbBarW := r - l + 1
	RbBarC := FishBarLeft + (l + r) / 2.0
	RbReelOk := true
	RbFishScan(ya, yb, yc)
	return true
}

RbMed(a) {
	s := []
	for i, v in a
		{
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		}
	n := s.Length()
	return (n & 1) ? s[(n + 1) // 2] : (s[n // 2] + s[n // 2 + 1]) / 2.0
}

RbMid(a) {
	n := a.Length()
	if (n = 2)
		return (a[1] + a[2]) / 2.0
	x := a[1], y := a[2], z := a[3]
	return x > y ? (y > z ? y : (x > z ? z : x)) : (x > z ? x : (y > z ? z : y))
}

RbFishScan(ya, yb, yc) {
	global CaptureW, FishBarLeft, FishColor, FishBarColorTolerance, RbFishX, RbFishT, RbFishC
	static fKey := "", fBox := "", fList := ""
	now := RodNow()
	s := FishColor
	tol := FishBarColorTolerance
	if tol is not number
		tol := 0
	if (fKey != s . "|" . tol)
		{
		fKey := s . "|" . tol
		fList := ColorListParse(s)
		fBox := RbBox(fList, tol)
		}
	x0 := 0, x1 := CaptureW - 1
	if (RbFishC != "" and RbFishC >= 0)
		{
		w := Round(CaptureW * 0.07)
		x0 := Round(RbFishC - FishBarLeft) - w, x1 := Round(RbFishC - FishBarLeft) + w
		x0 := x0 < 0 ? 0 : x0
		x1 := x1 > CaptureW - 1 ? CaptureW - 1 : x1
		}
	found := RbFishRow(fList, tol, fBox, ya, yb, x0, x1)
	if (found < 0)
		found := RbFishRow(fList, tol, fBox, yc, yb, x0, x1)
	if (found < 0 and (x0 > 0 or x1 < CaptureW - 1))
		found := RbFishRow(fList, tol, fBox, ya, yb, 0, CaptureW - 1)
	if (found >= 0)
		{
		RbFishC := FishBarLeft + found
		RbFishX := RbFishC
		RbFishT := now
		return
		}
	if (RbFishT != "" and now - RbFishT <= 0.25 and RbFishC != "")
		RbFishX := RbFishC
	else
		{
		RbFishX := -1
		RbFishC := ""
		}
}

RbFishRow(o, tol, bx, ya, yb, x0, x1) {
	global pCaptureBits, CaptureW, RbFishC, FishBarLeft
	p := pCaptureBits + ya * CaptureW * 4
	q := pCaptureBits + yb * CaptureW * 4
	best := -1, bd := "", rs := -1, re := -1, x := x0
	while (x <= x1 + 1)
		{
		hit := false
		if (x <= x1)
			{
			v := NumGet(p + x * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
			hit := ((b >= r + 10 and b >= g + 4 and b >= 50 and b <= 170 and Abs(r - g) <= 16) or (r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
			}
		if (hit)
			{
			if (rs < 0 or x - re > 2)
				rs := x
			re := x
			}
		else if (rs >= 0 and x - re > 2)
			{
			if (re - rs >= 1)
				{
				c := (rs + re) // 2
				ok := false
				k := c - 3
				while (k <= c + 3 and !ok)
					{
					if (k >= 0 and k < CaptureW)
						{
						v := NumGet(q + k * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
						ok := ((b >= r + 10 and b >= g + 4 and b >= 50 and b <= 170 and Abs(r - g) <= 16) or (r >= bx[1] and r <= bx[2] and g >= bx[3] and g <= bx[4] and b >= bx[5] and b <= bx[6] and ColorListHitPx(o, v, tol)))
						}
					k++
					}
				if (ok)
					{
					d := (RbFishC != "" and RbFishC >= 0) ? Abs(FishBarLeft + c - RbFishC) : -(re - rs)
					if (bd = "" or d < bd)
						best := (rs + re) / 2.0, bd := d
					}
				}
			rs := -1
			}
		x++
		}
	return best
}

FairyLwPush(w) {
	global FairyLws, FairyLw, FairyLwKeep
	if (!IsObject(FairyLws))
		FairyLws := []
	FairyLws.Push(w)
	if (FairyLws.Length() > 9)
		FairyLws.RemoveAt(1)
	n := FairyLws.Length()
	if (n < 3)
		return
	s := []
	for i, v in FairyLws
		{
		j := s.Length()
		while (j >= 1 and s[j] > v)
			j--
		s.InsertAt(j + 1, v)
		}
	FairyLw := s[(n + 1) // 2]
	FairyLwKeep := FairyLw
}

FairyCrossAt(c, sc) {
	global pCaptureBits, CaptureW, CaptureH
	hw := Round(32 * sc)
	st := Round(2 * sc) < 1 ? 1 : Round(2 * sc)
	x0 := Round(c) - hw, x1 := Round(c) + hw
	x0 := x0 < 0 ? 0 : x0
	x1 := x1 > CaptureW - 1 ? CaptureW - 1 : x1
	if (x1 - x0 < 4)
		return false
	ys := []
	for i, f in [0.35, 0.5, 0.65, 0.8]
		{
		y := Round(f * CaptureH)
		ys.Push(y > CaptureH - 1 ? CaptureH - 1 : y)
		}
	n := 0, sx := 0
	x := x0
	while (x <= x1)
		{
		k := 0
		for i, y in ys
			{
			v := NumGet(pCaptureBits + (y * CaptureW + x) * 4, 0, "UInt"), r := (v >> 16) & 255, g := (v >> 8) & 255, b := v & 255
			if (g - b >= 6 and r - b >= 6 and Abs(r - g) <= 10 and r <= 64 and g <= 64 and b * 10 <= r * 6 and b * 10 <= g * 7)
				k++
			}
		if (k >= 3)
			n += st, sx += x * st
		x += st
		}
	return (n >= 12 * sc and Abs(sx / n - c) <= 14 * sc)
}

FairyPick(e, sw, pc, sc, ByRef lo, ByRef hi) {
	global CaptureW
	lo := -1, hi := -1
	m := e.Length()
	if (m < 2 or sw <= 0)
		return 0
	cs := []
	a := 1
	while (a < m)
		{
		b := a + 1
		while (b <= m)
			{
			w := e[b] - e[a]
			if (w >= CaptureW * 0.25 and w <= CaptureW * 0.88)
				{
				d := Abs(w - sw)
				s := (d <= sw * 0.04 + 3 ? 0 : 1000) + d + (pc >= 0 ? Abs((e[a] + e[b]) / 2.0 - pc) : 0)
				j := cs.Length()
				while (j >= 1 and cs[j][1] > s)
					j--
				cs.InsertAt(j + 1, [s, e[a], e[b], d])
				}
			b++
			}
		a++
		}
	fl := -1, fh := -1
	for i, cd in cs
		{
		if (i > 12)
			break
		if (cd[4] > sw * 0.35 + 3)
			continue
		if (fl < 0 and cd[1] < 1000)
			fl := cd[2], fh := cd[3]
		if (FairyCrossAt((cd[2] + cd[3]) / 2.0 + 13 * sc, sc))
			{
			lo := cd[2], hi := cd[3]
			return 3
			}
		}
	if (fl >= 0)
		{
		lo := fl, hi := fh
		return 2
		}
	if (pc >= 0)
		return 0
	for i, x in e
		{
		if (x + sw > CaptureW - 3 and FairyCrossAt(x + sw / 2.0 + 13 * sc, sc))
			{
			lo := x, hi := x + Round(sw)
			return 1
			}
		if (x - sw < 2 and FairyCrossAt(x - sw / 2.0 + 13 * sc, sc))
			{
			lo := x - Round(sw), hi := x
			return 1
			}
		}
	return 0
}

FairyLines() {
	global LineList, LineFishX, LineFishSeen, LineBarL, LineBarW, LineBarAge, CaptureW, FishBarLeft, WindowWidth
	global FairyLw, FairyLws, FairyLfx, MgFightMode, MgInPlay
	n := LineList.Length()
	sc := CaptureW / 1016.0
	nr := 14 * sc < 8 ? 8 : 14 * sc
	sw := FairyLw > 0 ? FairyLw : 0.2098 * WindowWidth
	learn := (MgFightMode and MgInPlay)
	if LineBarAge is not number
		LineBarAge := 99
	if LineBarW is not number
		LineBarW := -1
	pL := -1, pR := -1, pc := -1
	if (LineBarW >= 40 and LineBarAge <= 6)
		pL := LineBarL - FishBarLeft, pR := pL + LineBarW - 1, pc := (pL + pR) / 2.0
	e := []
	for j, x in LineList
		{
		if (x >= 2 and x <= CaptureW - 3)
			e.Push(x)
		}
	md := FairyPick(e, sw, pc, sc, lo, hi)
	found := (md >= 1)
	if (found)
		{
		if (learn and md = 3)
			FairyLwPush(hi - lo)
		}
	else if (e.Length() >= 1 and pL >= 0)
		{
		bd := "", sd := "", ed := -1
		for j, x in e
			{
			if (bd = "" or Abs(x - pL) < bd)
				bd := Abs(x - pL), sd := "L", ed := x
			if (Abs(x - pR) < bd)
				bd := Abs(x - pR), sd := "R", ed := x
			}
		if (bd <= CaptureW * 0.12)
			{
			if (sd = "L")
				lo := ed, hi := ed + Round(sw)
			else
				hi := ed, lo := ed - Round(sw)
			found := true
			}
		}
	if (found)
		{
		lo := lo < 0 ? 0 : lo
		hi := hi > CaptureW - 1 ? CaptureW - 1 : hi
		LineBarL := FishBarLeft + lo
		LineBarW := hi - lo + 1
		LineBarAge := 0
		}
	else
		LineBarAge := LineBarAge + 1
	bOk := (LineBarW >= 1 and LineBarAge <= 12)
	bl := -1, br := -1, bc := CaptureW / 2
	if (bOk)
		bl := LineBarL - FishBarLeft, br := bl + LineBarW - 1, bc := (bl + br) / 2.0
	cs := []
	for j, x in LineList
		{
		cs.Push([x, 15 * sc, 1])
		if (j < n and LineList[j + 1] - x >= 4 and LineList[j + 1] - x <= 20)
			cs.Push([(x + LineList[j + 1]) / 2.0, 0, 0])
		}
	best := "", bs := "", alt := "", bs2 := ""
	for k, cd in cs
		{
		c := cd[1]
		trk := (FairyLfx != "" and Abs(c - FairyLfx) <= 12 * sc + 2)
		ed := (bOk and (Abs(c - bl) <= nr or Abs(c - br) <= nr))
		if (ed and !trk)
			continue
		s := cd[2] + (FairyLfx != "" ? Abs(c - FairyLfx) : Abs(c - bc)) + (ed ? 150 * sc : 0)
		if (bOk and (c < bl or c > br))
			s += 30 * sc
		if (bOk and cd[3] and Abs(c - (bc - 8 * sc)) <= 5 * sc + 1)
			{
			if (trk and (bs2 = "" or s < bs2))
				bs2 := s, alt := c
			continue
			}
		if (bs = "" or s < bs)
			bs := s, best := c
		}
	if (best = "")
		best := alt
	if (best != "")
		{
		FairyLfx := best
		LineFishX := FishBarLeft + best
		LineFishSeen := true
		}
	return bOk
}

HalibutBarScan() {
	global CaptureH, FishBarTop, WindowWidth, WindowHeight, HaliBarScanned, HaliBarFound
	if (HaliBarScanned)
		return HaliBarFound
	HaliBarScanned := true
	hRows := [Floor(CaptureH * 0.28), Floor(CaptureH * 0.38), Floor(CaptureH * 0.78), Floor(CaptureH * 0.88)]
	if (HalibutBarRows(hRows))
		return true
	hB := 0.88251 * WindowHeight - 15.39 - Round(FishBarTop)
	hT := hB - 0.01548 * WindowWidth + 0.76
	hAlt := [], hNew := false
	for hI, hF in [0.20, 0.28, 0.72, 0.80]
		{
		hY := Min(Max(Round(hT + (hB - hT) * hF), -18), CaptureH + 19)
		hAlt.Push(hY)
		if (hY != hRows[hI])
			hNew := true
		}
	return hNew ? HalibutBarRows(hAlt) : false
}

HalibutBarRows(hRows) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global HaliBarFound, HaliBarL, HaliBarW, HaliFishX
	HaliBarFound := false
	HaliFishX := -1
	if (CaptureW < 40 or CaptureH < 8)
		return false
	VarSetCapacity(hBar, CaptureW, 0)
	VarSetCapacity(hDark, CaptureW, 0)
	hTrk := 0
	for hI, hY in hRows
		{
		p := pCaptureBits + (hY * CaptureW * 4)
		x := 0
		while (x < CaptureW)
			{
			px := NumGet(p + 0, x * 4, "UInt"), b := px & 0xFF, g := (px >> 8) & 0xFF, r := (px >> 16) & 0xFF
			if (Abs(r - 0x53) <= 12 and Abs(g - 0x48) <= 12 and Abs(b - 0xA0) <= 14)
				NumPut(NumGet(hBar, x, "UChar") + 1, hBar, x, "UChar")
			else if (Abs(r - 0x2A) <= 12 and Abs(g - 0x26) <= 12 and Abs(b - 0x75) <= 14)
				hTrk++
			else
				{
				mx := (r > g) ? r : g
				mx := (b > mx) ? b : mx
				mn := (r < g) ? r : g
				mn := (b < mn) ? b : mn
				if (mx < 60 and mx - mn <= 10)
					NumPut(NumGet(hDark, x, "UChar") + 1, hDark, x, "UChar")
				}
			x++
			}
		}
	if (hTrk < CaptureW * 0.6)
		return false

	hGap := Round(CaptureW * 0.03)
	if (hGap < 12)
		hGap := 12
	hBestL := -1, hBestLen := 0, hRunS := -1, hLast := -1
	x := 0
	while (x <= CaptureW)
		{
		if (x < CaptureW and NumGet(hBar, x, "UChar") >= 2)
			{
			if (hRunS < 0)
				hRunS := x
			hLast := x
			}
		else if (hRunS >= 0 and ((x - hLast) > hGap or x = CaptureW))
			{
			if ((hLast - hRunS + 1) > hBestLen)
				{
				hBestLen := hLast - hRunS + 1
				hBestL := hRunS
				}
			hRunS := -1
			}
		x++
		}

	hMaxFW := Round(CaptureW * 0.02)
	if (hMaxFW < 12)
		hMaxFW := 12
	hBestHits := 0, hRunS := -1, hHits := 0
	x := 0
	while (x <= CaptureW)
		{
		hd := (x < CaptureW) ? NumGet(hDark, x, "UChar") : 0
		if (hd >= 2)
			{
			if (hRunS < 0)
				hRunS := x, hHits := 0
			hHits += hd
			}
		else if (hRunS >= 0)
			{
			if ((x - hRunS) <= hMaxFW and hHits > hBestHits)
				{
				hBestHits := hHits
				HaliFishX := FishBarLeft + ((hRunS + x - 1) / 2)
				}
			hRunS := -1
			}
		x++
		}

	if (hBestL < 0 or hBestLen < CaptureW * 0.08 or hBestLen > CaptureW * 0.85)
		return false
	HaliBarL := FishBarLeft + hBestL
	HaliBarW := hBestLen
	HaliBarFound := true
	return true
}

TryRowRuns(p, ByRef prm, ByRef prmI, gap, rr) {
	global CaptureW
	x := 0
	n := 0
	s0 := -1
	e0 := -1
	while (x < CaptureW and n < 40)
		{
		s := PcFind(p + x * 4, CaptureW - x, 4, prm)
		if (s < 0)
			break
		s += x
		e := PcFind(p + (s + 1) * 4, CaptureW - s - 1, 4, prmI)
		e := (e < 0) ? CaptureW - 1 : s + e
		n++
		if (s0 >= 0 and s - e0 - 1 <= gap)
			e0 := e
		else
			{
			if (s0 >= 0)
				rr.Push([s0, e0])
			s0 := s
			e0 := e
			}
		x := e + 1
		}
	if (s0 >= 0)
		rr.Push([s0, e0])
}

TryTrackAt(x) {
	global pCaptureBits, CaptureW, CaptureH
	if (x < 0 or x >= CaptureW)
		return false
	tkN := 0
	for tkI, tkY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		tkPx := NumGet(pCaptureBits + (tkY * CaptureW + x) * 4, 0, "UInt")
		tkB := tkPx & 0xFF
		tkG := (tkPx >> 8) & 0xFF
		tkR := (tkPx >> 16) & 0xFF
		if (tkR + 16 >= tkB and tkR < 70 and tkB < 70 and (tkG < 40 or (tkG < 48 and tkR >= tkG)))
			tkN++
		}
	return (tkN >= 2)
}

TryTrackPx(px) {
	tpB := px & 0xFF
	tpG := (px >> 8) & 0xFF
	tpR := (px >> 16) & 0xFF
	return (tpR + 16 >= tpB and tpR < 70 and tpB < 70 and tpG >= 18 and (tpG < 40 or (tpG < 48 and tpR >= tpG)))
}

TryGapBright(p, a, b) {
	global CaptureW
	if (a > b or b - a + 1 > CaptureW * 0.06)
		return false
	gbN := b - a + 1
	gbHi := 0
	while (a <= b)
		{
		if (((NumGet(p + a * 4, 0, "UInt") >> 16) & 0xFF) >= 140)
			gbHi++
		a++
		}
	return (gbHi = gbN or (gbN <= CaptureW * 0.03 and gbHi >= 2 and gbHi * 5 >= gbN))
}

TryhardScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, WindowHeight, LastFishX
	global TryScanned, TryFound, TryFishX, TryBarL, TryBarW, TryPrmReady
	global TryPrm1, TryPrm1I, TryPrm2, TryPrm2I, TryPrm3, TryPrm3I, TryPrmF, TryPrmFI, TryPrmT, TryPrmTI
	global TryhardBarColors, TryhardFishColors, TryhardTrackColors
	if ((TryhardBarColors != "" or TryhardFishColors != "" or TryhardTrackColors != "")
		and ColCount(TryhardBarColors) + ColCount(TryhardFishColors) + ColCount(TryhardTrackColors) > 0)
		return TryhardScanX()
	if (TryScanned)
		return TryFound
	TryScanned := true
	TryFound := false
	TryFishX := -1
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 6)
		return false
	if (!TryPrmReady)
		{
		PcSetPrm(TryPrm1, "0x33030B", 14, 0, 0)
		PcSetPrm(TryPrm1I, "0x33030B", 14, 0, 1)
		PcSetPrm(TryPrm2, "0x5F020A", 30, 0, 0)
		PcSetPrm(TryPrm2I, "0x5F020A", 30, 0, 1)
		PcSetPrm(TryPrm3, "0xBE0C0E", 66, 0, 0)
		PcSetPrm(TryPrm3I, "0xBE0C0E", 66, 0, 1)
		PcSetPrm(TryPrmF, "0x2F020C", 14, 0, 0)
		PcSetPrm(TryPrmFI, "0x2F020C", 14, 0, 1)
		PcSetPrm(TryPrmT, "0x3A0608", 14, 0, 0)
		PcSetPrm(TryPrmTI, "0x3A0608", 14, 0, 1)
		TryPrmReady := true
		}
	tfMaxW := Round(CaptureW * 0.02)
	tfNear := Round(CaptureW * 0.003) + 1
	tfC := []
	for tfI, tfO in [Round(WindowHeight * 0.0028), Round(WindowHeight * 0.0049), Round(WindowHeight * 0.0069)]
		{
		if (tfO < 1 or tfO > 17)
			continue
		tfR := []
		TryRowRuns(pCaptureBits - tfO * CaptureW * 4, TryPrmF, TryPrmFI, 1, tfR)
		for tfK, tfV in tfR
			{
			if (tfV[2] - tfV[1] + 1 >= 3 and tfV[2] - tfV[1] + 1 <= tfMaxW)
				tfC.Push([(tfV[1] + tfV[2]) / 2, tfI])
			}
		}
	tfBest := -1
	tfBestD := 999999
	for tfK, tfV in tfC
		{
		tfSeen := 1 << tfV[2]
		for tfK2, tfV2 in tfC
			{
			if (Abs(tfV2[1] - tfV[1]) <= tfNear)
				tfSeen := tfSeen | (1 << tfV2[2])
			}
		if (((tfSeen >> 1) & 1) + ((tfSeen >> 2) & 1) + ((tfSeen >> 3) & 1) >= 2)
			{
			tfD := (LastFishX >= 0) ? Abs(FishBarLeft + tfV[1] - LastFishX) : Abs(tfV[1] - CaptureW / 2)
			if (tfD < tfBestD)
				{
				tfBestD := tfD
				tfBest := tfV[1]
				}
			}
		}
	if (tfBest >= 0)
		{
		TryFishX := FishBarLeft + tfBest
		LastFishX := TryFishX
		}
	tbGap := Round(CaptureW * 0.006)
	tbMinW := Round(CaptureW * 0.02)
	if (tbMinW < 12)
		tbMinW := 12
	tbLs := []
	tbRs := []
	for tbI, tbY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		tbP := pCaptureBits + tbY * CaptureW * 4
		tbR := []
		TryRowRuns(tbP, TryPrm1, TryPrm1I, 0, tbR)
		TryRowRuns(tbP, TryPrm2, TryPrm2I, 0, tbR)
		TryRowRuns(tbP, TryPrm3, TryPrm3I, 0, tbR)
		tbJ := 2
		while (tbJ <= tbR.Length())
			{
			tbV := tbR[tbJ]
			tbK := tbJ - 1
			while (tbK >= 1 and tbR[tbK][1] > tbV[1])
				{
				tbR[tbK + 1] := tbR[tbK]
				tbK--
				}
			tbR[tbK + 1] := tbV
			tbJ++
			}
		tbA := -1
		tbB := -1
		tbS := -1
		tbE := -1
		for tbK, tbV in tbR
			{
			if (tbS >= 0 and (tbV[1] - tbE - 1 <= tbGap or TryGapBright(tbP, tbE + 1, tbV[1] - 1)))
				{
				if (tbV[2] > tbE)
					tbE := tbV[2]
				}
			else
				{
				if (tbS >= 0 and tbE - tbS > tbB - tbA)
					{
					tbA := tbS
					tbB := tbE
					}
				tbS := tbV[1]
				tbE := tbV[2]
				}
			}
		if (tbS >= 0 and tbE - tbS > tbB - tbA)
			{
			tbA := tbS
			tbB := tbE
			}
		if (tbA >= 0 and tbB - tbA + 1 >= tbMinW and tbB - tbA + 1 <= CaptureW * 0.6)
			{
			tbLs.Push(tbA)
			tbRs.Push(tbB)
			}
		}
	if (tbLs.Length() < 2)
		return false
	tbA := (tbLs.Length() = 3) ? MedianOf(tbLs) : ((tbLs[1] > tbLs[2]) ? tbLs[1] : tbLs[2])
	tbB := (tbRs.Length() = 3) ? MedianOf(tbRs) : ((tbRs[1] < tbRs[2]) ? tbRs[1] : tbRs[2])
	tbO := Round(CaptureW * 0.006) + 2
	tbTL := TryTrackAt(tbA - tbO)
	tbTR := TryTrackAt(tbB + tbO)
	if (!(tbTL or tbA - tbO < 0) or !(tbTR or tbB + tbO >= CaptureW) or !(tbTL or tbTR))
		return false
	if (tfBest >= 0)
		{
		tbP := pCaptureBits + Floor(CaptureH * 0.50) * CaptureW * 4
		tbSum := 0
		Loop, 8
			tbSum += (NumGet(tbP + Round(tbA + (tbB - tbA) * (A_Index + 1) / 10) * 4, 0, "UInt") >> 16) & 0xFF
		if (tbSum <= 8 * 90)
			{
			tbPh := Round(CaptureW * 0.006)
			if (tfBest >= tbA - tbPh and tfBest <= tbA + tbPh + 2)
				tbA := Round(tfBest + tbPh + 1)
			else if (tfBest >= tbB - tbPh - 2 and tfBest <= tbB + tbPh)
				tbB := Round(tfBest - tbPh - 1)
			}
		}
	if (tbB - tbA + 1 < tbMinW)
		return false
	if (tfBest < 0)
		{
		tqC := []
		for tqI, tqY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
			{
			tqP := pCaptureBits + tqY * CaptureW * 4
			tqSum := 0
			tqN := 0
			tqX := tbA + 2
			while (tqX <= tbB - 2)
				{
				tqPx := NumGet(tqP + tqX * 4, 0, "UInt")
				tqR := (tqPx >> 16) & 0xFF
				if (tqR > ((tqPx >> 8) & 0xFF) + 60 and tqR > (tqPx & 0xFF) + 60)
					{
					tqSum += tqR
					tqN++
					}
				tqX++
				}
			if (tqN < 8)
				continue
			tqRef := tqSum / tqN
			if (tqRef < 110)
				continue
			tqS := -1
			tqX := tbA + 2
			while (tqX <= tbB - 1)
				{
				tqPx := (tqX <= tbB - 2) ? NumGet(tqP + tqX * 4, 0, "UInt") : 0xFFFFFF
				tqR := (tqPx >> 16) & 0xFF
				tqD := (tqR < tqRef * 0.72 and ((tqPx >> 8) & 0xFF) < 40 and (tqPx & 0xFF) < 40)
				if (tqD and tqS < 0)
					tqS := tqX
				else if (!tqD and tqS >= 0)
					{
					if (tqX - tqS >= 3 and tqX - tqS <= tfMaxW)
						tqC.Push([(tqS + tqX - 1) / 2, tqI, (tqS <= tbA + 2 or tqX >= tbB - 1) ? 100000 : 0])
					tqS := -1
					}
				tqX++
				}
			}
		tqBestD := 999999
		for tqK, tqV in tqC
			{
			tqSeen := 1 << tqV[2]
			for tqK2, tqV2 in tqC
				{
				if (Abs(tqV2[1] - tqV[1]) <= tfNear)
					tqSeen := tqSeen | (1 << tqV2[2])
				}
			if (((tqSeen >> 1) & 1) + ((tqSeen >> 2) & 1) + ((tqSeen >> 3) & 1) >= 2)
				{
				tqD := (LastFishX >= 0) ? Abs(FishBarLeft + tqV[1] - LastFishX) + tqV[3] : Abs(tqV[1] - (tbA + tbB) / 2) + tqV[3]
				if (tqD < tqBestD)
					{
					tqBestD := tqD
					tfBest := tqV[1]
					}
				}
			}
		if (tfBest >= 0)
			{
			TryFishX := FishBarLeft + tfBest
			LastFishX := TryFishX
			}
		}
	if (tfBest < 0)
		{
		ttC := []
		ttK := Round(CaptureW * 0.003) + 2
		for ttI, ttY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
			{
			ttP := pCaptureBits + ttY * CaptureW * 4
			ttR := []
			TryRowRuns(ttP, TryPrmT, TryPrmTI, 1, ttR)
			for ttJ, ttV in ttR
				{
				if (ttV[2] - ttV[1] + 1 < 2 or ttV[2] - ttV[1] + 1 > tfMaxW)
					continue
				if (ttV[2] >= tbA - tbO and ttV[1] <= tbB + tbO)
					continue
				if (ttV[1] - ttK < 0 or ttV[2] + ttK >= CaptureW)
					continue
				if (TryTrackPx(NumGet(ttP + (ttV[1] - ttK) * 4, 0, "UInt")) and TryTrackPx(NumGet(ttP + (ttV[2] + ttK) * 4, 0, "UInt")))
					ttC.Push([(ttV[1] + ttV[2]) / 2, ttI])
				}
			}
		ttBestD := 999999
		for ttJ, ttV in ttC
			{
			ttSeen := 1 << ttV[2]
			for ttJ2, ttV2 in ttC
				{
				if (Abs(ttV2[1] - ttV[1]) <= tfNear)
					ttSeen := ttSeen | (1 << ttV2[2])
				}
			if (((ttSeen >> 1) & 1) + ((ttSeen >> 2) & 1) + ((ttSeen >> 3) & 1) >= 2)
				{
				ttD := (LastFishX >= 0) ? Abs(FishBarLeft + ttV[1] - LastFishX) : Abs(ttV[1] - (tbA + tbB) / 2)
				if (ttD < ttBestD)
					{
					ttBestD := ttD
					tfBest := ttV[1]
					}
				}
			}
		if (tfBest >= 0)
			{
			TryFishX := FishBarLeft + tfBest
			LastFishX := TryFishX
			}
		}
	TryBarL := FishBarLeft + tbA
	TryBarW := tbB - tbA + 1
	TryFound := true
	return true
}

TryhardScanX() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, WindowHeight, LastFishX
	global TryScanned, TryFound, TryFishX, TryBarL, TryBarW, TryPrmReady
	global TryPrm1, TryPrm1I, TryPrm2, TryPrm2I, TryPrm3, TryPrm3I, TryPrmF, TryPrmFI, TryPrmT, TryPrmTI
	global TryhardBarColors, TryhardBarTol, TryhardFishColors, TryhardFishTol, TryhardTrackColors, TryXKey, TryXBuf, TryXNB, TryXNF
	if (TryScanned)
		return TryFound
	TryScanned := true
	TryFound := false
	TryFishX := -1
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 6)
		return false
	if (!TryPrmReady)
		{
		PcSetPrm(TryPrm1, "0x33030B", 14, 0, 0)
		PcSetPrm(TryPrm1I, "0x33030B", 14, 0, 1)
		PcSetPrm(TryPrm2, "0x5F020A", 30, 0, 0)
		PcSetPrm(TryPrm2I, "0x5F020A", 30, 0, 1)
		PcSetPrm(TryPrm3, "0xBE0C0E", 66, 0, 0)
		PcSetPrm(TryPrm3I, "0xBE0C0E", 66, 0, 1)
		PcSetPrm(TryPrmF, "0x2F020C", 14, 0, 0)
		PcSetPrm(TryPrmFI, "0x2F020C", 14, 0, 1)
		PcSetPrm(TryPrmT, "0x3A0608", 14, 0, 0)
		PcSetPrm(TryPrmTI, "0x3A0608", 14, 0, 1)
		TryPrmReady := true
		}
	txKey := TryhardBarColors . "|" . TryhardBarTol . "|" . TryhardFishColors . "|" . TryhardFishTol . "|" . TryhardTrackColors
	if (txKey != TryXKey)
		{
		TryXKey := txKey
		txB := ColorListParse(TryhardBarColors)
		txF := ColorListParse(TryhardFishColors)
		txT := ColorListParse(TryhardTrackColors)
		TryXNB := (txB.n > 9) ? 9 : txB.n
		TryXNF := (txF.n > 9) ? 9 : txF.n
		VarSetCapacity(TryXBuf, 48 * (TryXNB + TryXNF + 1), 0)
		Loop, % TryXNB
			PcPrmAt(&TryXBuf + 48 * (A_Index - 1), txB.r[A_Index], txB.g[A_Index], txB.b[A_Index], RodCap(txB, A_Index, txT, RodTol(TryhardBarTol)), 0)
		Loop, % TryXNF
			PcPrmAt(&TryXBuf + 48 * (TryXNB + A_Index - 1), txF.r[A_Index], txF.g[A_Index], txF.b[A_Index], RodTol(TryhardFishTol), 0)
		}
	tfMaxW := Round(CaptureW * 0.02)
	tfNear := Round(CaptureW * 0.003) + 1
	tfC := []
	for tfI, tfO in [Round(WindowHeight * 0.0028), Round(WindowHeight * 0.0049), Round(WindowHeight * 0.0069)]
		{
		if (tfO < 1 or tfO > 17)
			continue
		tfR := []
		TryRowRuns(pCaptureBits - tfO * CaptureW * 4, TryPrmF, TryPrmFI, 1, tfR)
		Loop, % TryXNF
			TryRowRunsAt(pCaptureBits - tfO * CaptureW * 4, &TryXBuf + 48 * (TryXNB + A_Index - 1), 1, tfR)
		if (TryXNF)
			TryRunsMerge(tfR, 1)
		for tfK, tfV in tfR
			{
			if (tfV[2] - tfV[1] + 1 >= 3 and tfV[2] - tfV[1] + 1 <= tfMaxW)
				tfC.Push([(tfV[1] + tfV[2]) / 2, tfI])
			}
		}
	if (TryXNF)
		{
		tvK := Round(CaptureW * 0.012) + 2
		tvC := []
		for tfK, tfV in tfC
			{
			if (TryFishLineAt(Round(tfV[1]), tvK))
				tvC.Push(tfV)
			}
		tfC := tvC
		}
	tfBest := -1
	tfBestD := 999999
	for tfK, tfV in tfC
		{
		tfSeen := 1 << tfV[2]
		for tfK2, tfV2 in tfC
			{
			if (Abs(tfV2[1] - tfV[1]) <= tfNear)
				tfSeen := tfSeen | (1 << tfV2[2])
			}
		if (((tfSeen >> 1) & 1) + ((tfSeen >> 2) & 1) + ((tfSeen >> 3) & 1) >= 2)
			{
			tfD := (LastFishX >= 0) ? Abs(FishBarLeft + tfV[1] - LastFishX) : Abs(tfV[1] - CaptureW / 2)
			if (tfD < tfBestD)
				{
				tfBestD := tfD
				tfBest := tfV[1]
				}
			}
		}
	if (tfBest >= 0)
		{
		TryFishX := FishBarLeft + tfBest
		LastFishX := TryFishX
		}
	tbGap := Round(CaptureW * 0.006)
	tbMinW := Round(CaptureW * 0.02)
	if (tbMinW < 12)
		tbMinW := 12
	tbLs := []
	tbRs := []
	for tbI, tbY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		tbP := pCaptureBits + tbY * CaptureW * 4
		tbR := []
		TryRowRuns(tbP, TryPrm1, TryPrm1I, 0, tbR)
		TryRowRuns(tbP, TryPrm2, TryPrm2I, 0, tbR)
		TryRowRuns(tbP, TryPrm3, TryPrm3I, 0, tbR)
		Loop, % TryXNB
			TryRowRunsAt(tbP, &TryXBuf + 48 * (A_Index - 1), 0, tbR)
		tbJ := 2
		while (tbJ <= tbR.Length())
			{
			tbV := tbR[tbJ]
			tbK := tbJ - 1
			while (tbK >= 1 and tbR[tbK][1] > tbV[1])
				{
				tbR[tbK + 1] := tbR[tbK]
				tbK--
				}
			tbR[tbK + 1] := tbV
			tbJ++
			}
		tbA := -1
		tbB := -1
		tbS := -1
		tbE := -1
		for tbK, tbV in tbR
			{
			if (tbS >= 0 and (tbV[1] - tbE - 1 <= tbGap or TryGapBright(tbP, tbE + 1, tbV[1] - 1)))
				{
				if (tbV[2] > tbE)
					tbE := tbV[2]
				}
			else
				{
				if (tbS >= 0 and tbE - tbS > tbB - tbA)
					{
					tbA := tbS
					tbB := tbE
					}
				tbS := tbV[1]
				tbE := tbV[2]
				}
			}
		if (tbS >= 0 and tbE - tbS > tbB - tbA)
			{
			tbA := tbS
			tbB := tbE
			}
		if (tbA >= 0 and tbB - tbA + 1 >= tbMinW and tbB - tbA + 1 <= CaptureW * 0.6)
			{
			tbLs.Push(tbA)
			tbRs.Push(tbB)
			}
		}
	if (tbLs.Length() < 2)
		return false
	tbA := (tbLs.Length() = 3) ? MedianOf(tbLs) : ((tbLs[1] > tbLs[2]) ? tbLs[1] : tbLs[2])
	tbB := (tbRs.Length() = 3) ? MedianOf(tbRs) : ((tbRs[1] < tbRs[2]) ? tbRs[1] : tbRs[2])
	tbO := Round(CaptureW * 0.006) + 2
	tbTL := TryTrackAtX(tbA - tbO)
	tbTR := TryTrackAtX(tbB + tbO)
	if (!(tbTL or tbA - tbO < 0) or !(tbTR or tbB + tbO >= CaptureW) or !(tbTL or tbTR))
		return false
	if (tfBest >= 0)
		{
		tbP := pCaptureBits + Floor(CaptureH * 0.50) * CaptureW * 4
		tbSum := 0
		Loop, 8
			tbSum += (NumGet(tbP + Round(tbA + (tbB - tbA) * (A_Index + 1) / 10) * 4, 0, "UInt") >> 16) & 0xFF
		if (tbSum <= 8 * 90)
			{
			tbPh := Round(CaptureW * 0.006)
			if (tfBest >= tbA - tbPh and tfBest <= tbA + tbPh + 2)
				tbA := Round(tfBest + tbPh + 1)
			else if (tfBest >= tbB - tbPh - 2 and tfBest <= tbB + tbPh)
				tbB := Round(tfBest - tbPh - 1)
			}
		}
	if (tbB - tbA + 1 < tbMinW)
		return false
	if (tfBest < 0)
		{
		tqC := []
		for tqI, tqY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
			{
			tqP := pCaptureBits + tqY * CaptureW * 4
			tqSum := 0
			tqN := 0
			tqX := tbA + 2
			while (tqX <= tbB - 2)
				{
				tqPx := NumGet(tqP + tqX * 4, 0, "UInt")
				tqR := (tqPx >> 16) & 0xFF
				if (tqR > ((tqPx >> 8) & 0xFF) + 60 and tqR > (tqPx & 0xFF) + 60)
					{
					tqSum += tqR
					tqN++
					}
				tqX++
				}
			if (tqN < 8)
				continue
			tqRef := tqSum / tqN
			if (tqRef < 110)
				continue
			tqS := -1
			tqX := tbA + 2
			while (tqX <= tbB - 1)
				{
				tqPx := (tqX <= tbB - 2) ? NumGet(tqP + tqX * 4, 0, "UInt") : 0xFFFFFF
				tqR := (tqPx >> 16) & 0xFF
				tqD := (tqR < tqRef * 0.72 and ((tqPx >> 8) & 0xFF) < 40 and (tqPx & 0xFF) < 40)
				if (tqD and tqS < 0)
					tqS := tqX
				else if (!tqD and tqS >= 0)
					{
					if (tqX - tqS >= 3 and tqX - tqS <= tfMaxW)
						tqC.Push([(tqS + tqX - 1) / 2, tqI, (tqS <= tbA + 2 or tqX >= tbB - 1) ? 100000 : 0])
					tqS := -1
					}
				tqX++
				}
			}
		tqBestD := 999999
		for tqK, tqV in tqC
			{
			tqSeen := 1 << tqV[2]
			for tqK2, tqV2 in tqC
				{
				if (Abs(tqV2[1] - tqV[1]) <= tfNear)
					tqSeen := tqSeen | (1 << tqV2[2])
				}
			if (((tqSeen >> 1) & 1) + ((tqSeen >> 2) & 1) + ((tqSeen >> 3) & 1) >= 2)
				{
				tqD := (LastFishX >= 0) ? Abs(FishBarLeft + tqV[1] - LastFishX) + tqV[3] : Abs(tqV[1] - (tbA + tbB) / 2) + tqV[3]
				if (tqD < tqBestD)
					{
					tqBestD := tqD
					tfBest := tqV[1]
					}
				}
			}
		if (tfBest >= 0)
			{
			TryFishX := FishBarLeft + tfBest
			LastFishX := TryFishX
			}
		}
	if (tfBest < 0)
		{
		ttC := []
		ttK := Round(CaptureW * 0.003) + 2
		for ttI, ttY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
			{
			ttP := pCaptureBits + ttY * CaptureW * 4
			ttR := []
			TryRowRuns(ttP, TryPrmT, TryPrmTI, 1, ttR)
			for ttJ, ttV in ttR
				{
				if (ttV[2] - ttV[1] + 1 < 2 or ttV[2] - ttV[1] + 1 > tfMaxW)
					continue
				if (ttV[2] >= tbA - tbO and ttV[1] <= tbB + tbO)
					continue
				if (ttV[1] - ttK < 0 or ttV[2] + ttK >= CaptureW)
					continue
				if (TryTrackPx(NumGet(ttP + (ttV[1] - ttK) * 4, 0, "UInt")) and TryTrackPx(NumGet(ttP + (ttV[2] + ttK) * 4, 0, "UInt")))
					ttC.Push([(ttV[1] + ttV[2]) / 2, ttI])
				}
			}
		ttBestD := 999999
		for ttJ, ttV in ttC
			{
			ttSeen := 1 << ttV[2]
			for ttJ2, ttV2 in ttC
				{
				if (Abs(ttV2[1] - ttV[1]) <= tfNear)
					ttSeen := ttSeen | (1 << ttV2[2])
				}
			if (((ttSeen >> 1) & 1) + ((ttSeen >> 2) & 1) + ((ttSeen >> 3) & 1) >= 2)
				{
				ttD := (LastFishX >= 0) ? Abs(FishBarLeft + ttV[1] - LastFishX) : Abs(ttV[1] - (tbA + tbB) / 2)
				if (ttD < ttBestD)
					{
					ttBestD := ttD
					tfBest := ttV[1]
					}
				}
			}
		if (tfBest >= 0)
			{
			TryFishX := FishBarLeft + tfBest
			LastFishX := TryFishX
			}
		}
	TryBarL := FishBarLeft + tbA
	TryBarW := tbB - tbA + 1
	TryFound := true
	return true
}

; -------------------------------------------------- Stellarwave Melody

SwLog(m) {
}

SwSetup() {
	global SwReady, SwPrmFr, SwPrmFrI, SwPrmBk, SwPrmBkI, SwPrmCap, SwPrmCapI, SwPrmWh, SwPrmWhI, SwPrmCore, SwPrmCoreI, SwPrmStU, SwPrmStUI
	global SwPrmHd, SwPrmHdI, SwFrTol, SwColKey, SwXBarN, SwXCapN, SwXHdN, SwTplF, SwTplFBuf
	global SwZ, SwFrR, SwFrG, SwFrB, SwTpl, SwGradDef, SwWSign, SwStarV, SwStarT, SwLockFail, SwLockN, SwPitchRef, SwPitchRefH, SwStarYRef, SwStarYRefH
	global SwCacheW, SwCacheH, SwCacheSB, SwCacheFrH, SwCacheFrT
	SwTplHex := ""
	SwTplHex .= "E9E3E2EDECBB6C0F0000051497EBE3D6C6BAB9B7C9F0CD8315000EB1EDC3B8C0C3ECF3E5C0BBEEC5762F91E9BAC5EFFDDFE0AABAEEC2C0F6B3ACEDC0C0F0C1B7E9BA63177BEFBAD3F6F2D6BBF3B77020E2BC4B0008AFD9B9F8F7B9D9D3870900CCCF54000031EBB8D8DBB9F4A1380B3AC6D54C000001C0CCBDBDCCE28D455C5CD1800D00000073E0B7B7E4C166455C5C09020000000036EDB7B7F1A62E01174500000000000016EFB8BAF59C1D06030000000000000005E9BAC4E993020B070400000000000000DDC4CDDE87060F0D0A00000403000000C9C8D4D6720A12100D00000505020000C5C4D5D07207131412000407070703009AD0E0C65F09141212"
	SwTplHex .= "007F4642720300000000000DA361265900595B169E33010000000444C5414534001A8F18569C47140C195BD667287606000064693257B2BEB5D5D7823C563600000008AA883C3148665945436A740200000006AAA448314E615E514064A0130000002D933A48ADB2949FB588365B76010005742540A853120B0D2D78622A822F002068159F4E06000000032D6F4C3079004A3E389C1900000000001051651F9500533F5591060000000000084B661F9F004F413AA01800000000000B50682095002D6211A1480200000001276D4E387B0006711F4CA54F0A0506287F602D802F00002C7E3B4EB1A78FA6BC8E3C55750300000155A74A33507A695543657C0F00"
	SwTplHex .= "C9B07E5F43493B3F4144648BB3D2C4378AC3BFB7B5B8B1B0C7C5C1BFC090763A04246BC6CFA3A7B9A5B5CA7A344A321B01020E85E03C4245438CEE40351F090600010773DE2A3B0E0363EE40330D05040001066FDD2835030050EE41320B040300010672DE2A3004014FEE41320B040400010580DD282F05024FEF42320A050500010584DD292D040253F04B320A050600010580DD2A2F040255F159300A060600010575DE2A2F050259F05A2E08060600010576DE2A36090367F15B2F09050600020586DF2F3C342D93EF5B300E0605020835BADC85949C96A8D866342B0F0957A9BBC3B8B7B9BBBDBDC1B387624326D8BBB49B858A7178818FB5C3D3C8B449"
	SwTplHex .= "083084B4977155504D4B4B4B5069767C60B58E554A7091A8ABACAFA7926D2D86B2644F4DB2B77D3A322C2E4669A7A55B5A514F494CA84F0A0100000513717B3A6497BCAF613B8A0F0100002F939C8E838D392F76C9447725020034C67554494A68130A11D0705844060ECA6D4C93BCC061160C24D46C59430852BD32914D1F479A543D9FCB407C24078187407D08040860A4C2B05D3A750D017F8D3B8F14040E68534E444B8519040045C2398571386D8498988D5C140601000BC1794F87B4AE0D2029130C0A0301000164DD8E644B47096096754C3721182055A5D6D07E44440CC2646F87A2C0C4C8BF9E7C564471980796856C544D4C4C4A4744627C8E541C"
	SwTplHex .= "0000000007489A75899883494F0E010000000000249670ACC8C6CDAD3454010001010008637C8A7D260B43DC63550C000101000B8E73813C0401029E8C4E280001020202AD6B872102010089895C2C0002020209C46E782B020103B26B6921000202075CBE795355080028C05F7702000116829E7C7641712F1CAE797042000002689579B9C7953D87B2AB60790800000AA6689C989FD95A89C7648B2300000014B950878594D35DB48971610000000000A6705C94A7B456B65D8521010000000041BE7E7E8E6497A54B620D04010100000153AAA099A1C98C5658100870312F0000010F2E2F33A39F3E77435EC738480000000203020339C6596BA1AA7A5631"
	SwTplHex .= "9E93A8B07E6864857B625D757595624485AD9A967B8C7567648C7A5D86C19A385B95AB8FB39E955C94B49C51BAD2AE26587DB396A3919655A48C9B66A1C0B33A567BB39E807BA14F8B5793788DBBB654557AB39D6E6EA75A875098798CBCB8545679B4986C6EA660854BA0798CC5B02E557DB4966570A2597E48AC788FC8AE2E567EB4965F6E9B567A49AF7891CDA734567FB5965E6B9D57774AB17899CB983D5682B4975A77A15A694BB0789BC079425783B4905668A1586451B07987A55340587FB48B514AA458614BAF7F6E9C3D2D577BA691422790846032B38C6E72541E29444818100F1F271666A4906F876A2603030201030104071FA47957789B962F"
	SwTplHex .= "0000000C70A69C917B74666F4808000000001EAD987A6C7F83937E604C680C00000EB1854B606B473F54A0B06B3D670201709A3C6D3301000102095EC14F5B3503BD584D45000000000000029996315E20B5416E0F000000000000004BB8286720B4406B100000000000000041B92A6A05C252533900000000000001819B2F6A31BE8B2F7503000000000012BD5D5677869CAA6240320000000003898F4C7C837A7B7B7B24410000000003B57C7C7B7B7678787753150000000100528186888A0101010100000000000200000414181C010101000100000001020101000000006769686767666563625550504E4C4C4E7D7B7C7D7D7D7D7D7D7D7D7C7C7E7D7C"
	SwTplHex .= "A59EB4A09F9DB79D9934450F00000000D5A362A1E0A77081E47E343300000000B6B62798DDBC326FD3C71C5200000000A2A32688D3C52468BCDE1F5007000000A19C2A6DBCC523659CE8314F0E000000A29B3568BBC5236591E9394D0E000000A39B3763C1C5246496E8394E0E000000A49B365FBFC72463A6E1264E0E000000A49C365CBDD324639DDA1F4E0C000000A49C365ABBD424629ED9215009000000A39C3956B3D4255FACD921560B010000959D39478DD525569CD8214E32715A395C875827339D523F4DE56C596FE19E1B03121302020C150408C3C1949DA5A2530101010101010000001A9EB3B2AB967101010101000000000000022BA6DC8A2E"
	SwTplHex .= "0202010001010C1CB0B1B19C9C9C9E9E020201000101081179E7F0D5F2CCA79E02020101010002040E3A9FCCD6A6A2AE02020101010000000C1190D6B29CE8BB02020101010002070F5EECB59EBADABD030302010102090F57E7C6A2B793C7BD2C202A1C070D1359E7C2B3B68F78B6BF47C8DFA0784E84EAC1B1D4896E486CB972C7BFEABCC8EDBCAED8A56A231F356250DDBABFF2F3BBA9D8A67D1600010B1F3B95E8B9BBB8ACD8A8811E00000101023A5CECE2ACAAD8C98E5C0200000001023C8FECBCB4B2BCD4976E08010000010277E1BAB9EDEAB4BCC48C310101000101DDB9B9F0C7D8E6B3BBA5570301010101BBB8E8B08B76A3D4C48E2D0302010001"
	SwTplHex .= "8873535A6393ABA98F61371302000001B88E9889AEA592ADB37B681A0A000001BDBD9FC0AB8779558FA5642B1001000162B6BFBC8583372767B16339140201025684C0B28954221F5DAC663E160302035670C1A19422171B69A95E39150402035667B4A29214131A66AD603C160A06065660B49D7C12131B6EA36C471B2C261C565CAC9765100F1C6D97757682A49A714C4C67681C060E1C6CA789AC9E9CBAB80602010102010D1A66AEA2927F6A8FD70101010002010E1949B8A47876275AD2010101010204161B54AD976D6D4471D00101010B1E25254395A9A59F839CB5B400012353516578A2A26990A0A9A89F5D00005076A9ACB0996F6825243D4D432A"
	SwTplHex .= "000000000000010000000000000000004938110200040A090A080300010002059BA1903F1B202761543C1208043C8169C3C09D9B3D46A8ACA85C4F0F1DC3C3C49CC4C68E81ABA561B79F473E9FA58BC99486C6A1A3C86B5954C45D84C654438B706F9ACDB4955D2B1B7FB6A68C35191B6663678E704F371D15174E62441A090A9897917137282E4C5341160E0D387354C5C090913B46B6B3A650460F21B9C6C3A4CBC48867A7AD67B4944A3091B296D2958FC9A09BCF685A6CC44E84C6703F99736DA5C8B19E522B1AA4ADA49539182C1A4D64968356310F0F1663784F1D08050007274623100701010507090905010000000000000001000000000001000201"
	SwTplHex .= "28C35257470300000000000162B544810CB38934741F010000000029C46C51780324D2712E6A0501000003A48F448A2903036EB7376D1E0301003DC251735309030217DB663C520401029C92408B2007040420C6982584240826DD625D85250A1E6082C6AE3082968CA2DD566396835F9C9677786F686C75797B746B6E664C6B90A686897D5C718384898866688479871A4E7EBEB92A969B8D9DE55278A78446050413B79A2C8323072DDC615277150804030AD46F3858040003AC9036791305040342CC4C632B0200005EB943752C060505AE8F2C770A02000113CD7240640E0549C2524F3F03010001037FA942693414C376337409020302010119C879356F"
	SwGradHex := "EDDEACEADBADE8D7B1E6D2B3E3CBB7E3C8BBE1C3BDDFBEC0DDBAC3DBB4C5D8B0C8D6ACC9D1A5C9CFA0CBCB9BCBC997CCC693CEC18CCEBF89D0BC84D0B87DD2B77AD1B779CEB778CCB776C9B875C6B773C2B672C0B671BCB570B8B56FB5B46DB2B46CAFB36BACB36AA8B369A6B165A0AF639CAE6298AE6095AB5E90AB5D8DA95C8AA95A86A75982A6577EA55579A35377A25476A15375A054759F54759E55739C54729C54729B547099547097546E93536A9153698D52668A5265875262855360"
	SwZ := ["Aries", "Taurus", "Gemini", "Cancer", "Leo", "Virgo", "Libra", "Scorpio", "Sagittarius", "Capricorn", "Aquarius", "Pisces"]
	SwFrR := 85
	SwFrG := 68
	SwFrB := 109
	SwFrTol := 26
	SwSetFrame(SwFrR, SwFrG, SwFrB)
	PcSetPrm(SwPrmBk, "0x000000", 45, 0, 0)
	PcSetPrm(SwPrmBkI, "0x000000", 45, 0, 1)
	PcSetPrm(SwPrmCap, "0xAFDAE8", 22, 0, 0)
	PcSetPrm(SwPrmCapI, "0xAFDAE8", 22, 0, 1)
	PcSetPrm(SwPrmWh, "0xFFFFFF", 30, 0, 0)
	PcSetPrm(SwPrmWhI, "0xFFFFFF", 30, 0, 1)
	PcSetPrm(SwPrmHd, "0xFFFFFF", 30, 0, 0)
	PcSetPrm(SwPrmHdI, "0xFFFFFF", 30, 0, 1)
	PcSetPrm(SwPrmCore, "0x7E5CA6", 22, 0, 0)
	PcSetPrm(SwPrmCoreI, "0x7E5CA6", 22, 0, 1)
	PcSetPrm(SwPrmStU, "0x3C1C60", 30, 0, 0)
	PcSetPrm(SwPrmStUI, "0x3C1C60", 30, 0, 1)
	VarSetCapacity(SwTpl, 3072, 0)
	Loop 3072
		NumPut("0x" . SubStr(SwTplHex, 2 * A_Index - 1, 2), SwTpl, A_Index - 1, "UChar")
	SwTplF := []
	Loop 3072
		SwTplF.Push(NumGet(SwTpl, A_Index - 1, "UChar") / 255.0)
	VarSetCapacity(SwTplFBuf, 3072 * 8, 0)
	Loop 3072
		NumPut(SwTplF[A_Index], SwTplFBuf, (A_Index - 1) * 8, "Double")
	VarSetCapacity(SwGradDef, 192, 0)
	Loop 192
		NumPut("0x" . SubStr(SwGradHex, 2 * A_Index - 1, 2), SwGradDef, A_Index - 1, "UChar")
	SwWSign := 0
	SwStarV := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwStarT := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwLockFail := false
	SwLockN := 0
	SwColKey := ""
	SwXBarN := 0
	SwXCapN := 0
	SwXHdN := 0
	SwPitchRef := -1
	SwPitchRefH := -1
	SwStarYRef := -1
	SwStarYRefH := -1
	SwCacheW := -1
	SwCacheH := -1
	SwCacheSB := 0
	SwCacheFrH := -1
	SwCacheFrT := -1
	SwReady := true
}

SwSetFrame(r, g, b) {
	global SwPrmFr, SwPrmFrI, SwFrTol
	hex := Format("0x{:02X}{:02X}{:02X}", r, g, b)
	PcSetPrm(SwPrmFr, hex, SwFrTol, 0, 0)
	PcSetPrm(SwPrmFrI, hex, SwFrTol, 0, 1)
}

SwTolOf(v, d) {
	if v is not number
		return d
	v := Round(v)
	if (v < 0)
		return 0
	if (v > 255)
		return 255
	return v
}

SwXFill(ByRef buf, o, tol) {
	n := o.n - 1
	if (n > 8)
		n := 8
	VarSetCapacity(buf, 48 * 8, 0)
	Loop % n
		PcPrmAt(&buf + (A_Index - 1) * 48, o.r[A_Index + 1], o.g[A_Index + 1], o.b[A_Index + 1], tol, 0)
	return (n > 0) ? n : 0
}

SwApplyColours() {
	global StellarBarColors, StellarBarTol, StellarFishColors, StellarFishTol, StellarHeadColors, StellarHeadTol
	global SwColKey, SwFrR, SwFrG, SwFrB, SwFrTol, SwFrLearned, SwPrmCap, SwPrmCapI, SwPrmHd, SwPrmHdI
	global SwXBar, SwXBarN, SwXCap, SwXCapN, SwXHd, SwXHdN
	key := StellarBarColors . "|" . StellarBarTol . "|" . StellarFishColors . "|" . StellarFishTol . "|" . StellarHeadColors . "|" . StellarHeadTol
	if (key == SwColKey)
		return
	SwColKey := key
	bt := SwTolOf(StellarBarTol, 26)
	ft := SwTolOf(StellarFishTol, 22)
	ht := SwTolOf(StellarHeadTol, 30)
	o := ColorListParse(ColCount(StellarBarColors) ? StellarBarColors : "0x55446D")
	SwFrR := o.r[1]
	SwFrG := o.g[1]
	SwFrB := o.b[1]
	SwFrTol := bt
	SwSetFrame(SwFrR, SwFrG, SwFrB)
	SwFrLearned := false
	SwXBarN := SwXFill(SwXBar, o, bt)
	o := ColorListParse(ColCount(StellarFishColors) ? StellarFishColors : "0xAFDAE8")
	hex := Format("0x{:02X}{:02X}{:02X}", o.r[1], o.g[1], o.b[1])
	PcSetPrm(SwPrmCap, hex, ft, 0, 0)
	PcSetPrm(SwPrmCapI, hex, ft, 0, 1)
	SwXCapN := SwXFill(SwXCap, o, ft)
	o := ColorListParse(ColCount(StellarHeadColors) ? StellarHeadColors : "0xFFFFFF")
	hex := Format("0x{:02X}{:02X}{:02X}", o.r[1], o.g[1], o.b[1])
	PcSetPrm(SwPrmHd, hex, ht, 0, 0)
	PcSetPrm(SwPrmHdI, hex, ht, 0, 1)
	SwXHdN := SwXFill(SwXHd, o, ht)
	SwLog("colours bar " . SwFrR . "," . SwFrG . "," . SwFrB . "+" . SwXBarN . " tol " . bt . "  fish +" . SwXCapN . " tol " . ft . "  head +" . SwXHdN . " tol " . ht)
}

SwRunsAt(p, x0, x1, a, gap, rr) {
	x := x0
	s0 := -1
	e0 := -1
	n := 0
	while (x <= x1 and n < 60)
		{
		i := PcFindAt(p + x * 4, x1 - x + 1, 4, a)
		if (i < 0)
			break
		s := x + i
		j := PcFindAt(p + (s + 1) * 4, x1 - s, 4, a + 24)
		e := (j < 0) ? x1 : s + j
		n++
		if (s0 >= 0 and s - e0 - 1 <= gap)
			e0 := e
		else
			{
			if (s0 >= 0)
				rr.Push([s0, e0])
			s0 := s
			e0 := e
			}
		x := e + 1
		}
	if (s0 >= 0)
		rr.Push([s0, e0])
}

SwRunsX(p, x0, x1, a, n, gap, rr) {
	Loop % n
		SwRunsAt(p, x0, x1, a + (A_Index - 1) * 48, gap, rr)
	TryRunsMerge(rr, gap)
}

SwColScan(x, y0, y1, need, span, aN, aI) {
	global pCaptureBits, CaptureW
	y := y0
	while (y <= y1 - need)
		{
		i2 := PcFindAt(pCaptureBits + (y * CaptureW + x) * 4, y1 - y + 1, CaptureW * 4, aN)
		if (i2 < 0)
			break
		y := y + i2
		j := PcFindAt(pCaptureBits + ((y + 1) * CaptureW + x) * 4, y1 - y, CaptureW * 4, aI)
		ln := (j < 0) ? (y1 - y + 1) : (j + 1)
		if (ln >= need)
			{
			yb := y + ln
			k2 := 0
			while (k2 < span and yb + k2 <= y1)
				{
				if (SwLum(pCaptureBits + ((yb + k2) * CaptureW + x) * 4) >= 240)
					return y
				k2++
				}
			}
		y := y + ln
		}
	return -1
}

SwNow() {
	global QpcFreq
	DllCall("QueryPerformanceCounter", "Int64*", t)
	return t / QpcFreq
}

SwLum(p) {
	px := NumGet(p + 0, 0, "UInt")
	return ((px >> 16) & 0xFF) + 2 * ((px >> 8) & 0xFF) + (px & 0xFF)
}

SwMedian(arr) {
	n := arr.Length()
	if (n < 1)
		return 0
	a := []
	for i, v in arr
		a.Push(v)
	j := 2
	while (j <= n)
		{
		v := a[j]
		k := j - 1
		while (k >= 1 and a[k] > v)
			{
			a[k + 1] := a[k]
			k--
			}
		a[k + 1] := v
		j++
		}
	return (Mod(n, 2) = 1) ? a[(n + 1) // 2] : (a[n // 2] + a[n // 2 + 1]) / 2
}

SwRuns(p, x0, x1, ByRef prm, ByRef prmI, gap, rr) {
	x := x0
	s0 := -1
	e0 := -1
	n := 0
	while (x <= x1 and n < 60)
		{
		i := PcFind(p + x * 4, x1 - x + 1, 4, prm)
		if (i < 0)
			break
		s := x + i
		j := PcFind(p + (s + 1) * 4, x1 - s, 4, prmI)
		e := (j < 0) ? x1 : s + j
		n++
		if (s0 >= 0 and s - e0 - 1 <= gap)
			e0 := e
		else
			{
			if (s0 >= 0)
				rr.Push([s0, e0])
			s0 := s
			e0 := e
			}
		x := e + 1
		}
	if (s0 >= 0)
		rr.Push([s0, e0])
}

SwCover(rr, a, b) {
	t := 0
	for i, v in rr
		{
		lo := (v[1] > a) ? v[1] : a
		hi := (v[2] < b) ? v[2] : b
		if (hi >= lo)
			t += hi - lo + 1
		}
	return t
}

SwGlowAdd(x, now) {
	global SwGlowX, SwGlowT
	if (!IsObject(SwGlowX))
		{
		SwGlowX := []
		SwGlowT := []
		}
	SwGlowX.Push(x)
	SwGlowT.Push(now)
	while (SwGlowX.Length() > 8)
		{
		SwGlowX.RemoveAt(1)
		SwGlowT.RemoveAt(1)
		}
}

SwGlowZones(now) {
	global SwGlowX, SwGlowT, SwZL, SwZH, SwPitch
	SwZL := []
	SwZH := []
	if (!IsObject(SwGlowX))
		return 0
	lo := []
	hi := []
	Loop % SwGlowX.Length()
		{
		a := now - SwGlowT[A_Index]
		h := (a < 0.55) ? 1.4 : ((a < 0.7) ? 1.0 : ((a < 0.85) ? 0.5 : 0))
		if (a < 0 or h <= 0)
			continue
		r := Round(h * SwPitch)
		l := SwGlowX[A_Index] - r
		j := lo.Length() + 1
		while (j > 1 and lo[j - 1] > l)
			j--
		lo.InsertAt(j, l)
		hi.InsertAt(j, SwGlowX[A_Index] + r)
		}
	Loop % lo.Length()
		{
		n := SwZL.Length()
		if (n and lo[A_Index] <= SwZH[n] + 1)
			{
			if (hi[A_Index] > SwZH[n])
				SwZH[n] := hi[A_Index]
			}
		else
			{
			SwZL.Push(lo[A_Index])
			SwZH.Push(hi[A_Index])
			}
		}
	return SwZL.Length()
}

SwGlowNear(x, h, amax, now) {
	global SwGlowX, SwGlowT, SwPitch
	if (!IsObject(SwGlowX))
		return false
	Loop % SwGlowX.Length()
		{
		a := now - SwGlowT[A_Index]
		if (a >= 0 and a < amax and Abs(SwGlowX[A_Index] - x) <= h * SwPitch)
			return true
		}
	return false
}

SwCoverX(rr, a, b) {
	global SwZL, SwZH
	c := SwCover(rr, a, b)
	Loop % SwZL.Length()
		{
		l := (SwZL[A_Index] > a) ? SwZL[A_Index] : a
		h := (SwZH[A_Index] < b) ? SwZH[A_Index] : b
		if (h >= l)
			c := c - SwCover(rr, l, h)
		}
	return c
}

SwZoneLen(a, b) {
	global SwZL, SwZH
	n := 0
	Loop % SwZL.Length()
		{
		l := (SwZL[A_Index] > a) ? SwZL[A_Index] : a
		h := (SwZH[A_Index] < b) ? SwZH[A_Index] : b
		if (h >= l)
			n := n + h - l + 1
		}
	return n
}

SwInZone(x, m) {
	global SwZL, SwZH
	Loop % SwZL.Length()
		{
		if (x >= SwZL[A_Index] - m and x <= SwZH[A_Index] + m)
			return true
		}
	return false
}

SwFightReset() {
	global SwPreK, SwParkAt, SwFrStillRef, SwFrStillT, SwFrameT, SwReactEst, SwFoundT, SwBarHold, SwGlowX, SwGlowT, SwZL, SwZH, SwFishHeld
	global SwPressK, SwPressQ, SwPressMs, SwPressDecT, SwPressNom, SwPressCx, SwPressCy, SwPressPre, SwPressSx, SwPressSy, SwWantK, SwWantT, SwWantNom, SwWantPre, SwWantSx, SwWantSy, SwWantCx, SwWantCy
	global SwLitFastT, SwLitFastV, SwHov1, SwHov2, SwMoveOn, SwHyb, SwWantStrk, SwPressLit, SwLitRawN
	global SwReady, SwS, SwSB, SwSX, SwPitch, SwSlotC0, SwFrTop, SwFrMiss, SwLastC, SwLastL, SwW, SwWSign, SwWRing, SwFound, SwBarL, SwBarW, SwFishX, SwFrRef, SwFrRefT, SwFrMoveT
	global SwFishAt, SwFishLast, SwPhase, SwPhaseT, SwInvalidT, SwUndarkT, SwStarsValid, SwLit, SwLitPrev, SwLitRaw, SwLitRawT, SwStarFound, SwStarY, SwStarX0, SwStarPitch, SwStarRetryT, SwStarOkT
	global SwGradOk, SwGrad, SwDarkR, SwDarkG, SwDarkB, SwFrLearned, SwLastStep, SwPiano, SwPianoDis, SwTipT, SwScanned, SwStarStableT, SwStarPitch, SwStarX0, SwLockFail, SwLockN
	global WindowWidth, WindowHeight, FishBarTop, FishBarLeft, RobloxHwnd, MacroRunning, LookDownX, LookDownY, SwWMeas, SwMeasN, SwMeasT, SwPostT
	global SwSM, SwSB, SwFrH, SwFrHC, SwFrT, SwFrTC, SwFrHT, SwFrBad, SwFrOk, SwStarFullT, SwCacheW, SwCacheH, SwCacheSB, SwCacheFrH, SwCacheFrT
	if (!SwReady)
		SwSetup()
	SwApplyColours()
	SwWMeas := false
	SwMeasN := 0
	SwMeasT := 0
	SwPostT := 0
	SwS := WindowHeight / 1440.0
	SwSX := WindowWidth / 2560.0
	SwSM := (SwS < SwSX) ? SwS : SwSX
	SwSB := SwSM
	SwFrH := -1
	SwFrHC := -1
	SwFrT := -1
	SwFrTC := -1
	SwFrHT := 0
	SwFrBad := 0
	SwFrOk := false
	SwStarFullT := 0
	if (SwCacheH = WindowHeight and SwCacheW = WindowWidth)
		{
		SwSB := SwCacheSB
		SwFrH := SwCacheFrH
		SwFrT := SwCacheFrT
		SwFrOk := true
		}
	SwPitch := 115.5 * SwSX
	SwSlotC0 := WindowWidth / 2 - 5.5 * SwPitch
	SwFrTop := Round(1208 * SwS) - Round(FishBarTop)
	SwFrMiss := 0
	SwFrRef := -1
	SwFrRefT := 0
	SwFrMoveT := 0
	SwFrStillRef := -1
	SwFrStillT := 0
	SwLastC := -1
	SwLastL := -1
	SwW := Round(WindowHeight * 0.625)
	SwWRing := []
	SwFound := false
	SwBarL := -1
	SwBarW := 0
	SwFishX := -1
	SwFishAt := 0
	SwFishLast := -1
	SwPhase := 0
	SwPhaseT := 0
	SwInvalidT := 0
	SwUndarkT := 0
	SwStarsValid := false
	SwLit := 0
	SwLitPrev := 0
	SwLitRaw := -1
	SwLitRawT := 0
	SwStarFound := false
	SwStarRetryT := 0
	SwStarOkT := 0
	SwStarStableT := 0
	SwStarPitch := 0
	SwStarX0 := 0
	SwGradOk := false
	VarSetCapacity(SwGrad, 192, 0)
	SwDarkR := 22
	SwDarkG := 8
	SwDarkB := 22
	SwFrLearned := false
	SwLastStep := 0
	SwPiano := -1
	SwPianoDis := 0
	SwTipT := 0
	SwScanned := false
	SwLockFail := (SwLockN >= 3)
	SwFrameT := 0
	SwReactEst := 0.12
	SwFoundT := 0
	SwBarHold := false
	SwGlowX := []
	SwGlowT := []
	SwZL := []
	SwZH := []
	SwFishHeld := false
	SwPreK := 0
	SwParkAt := 0
	SwPressK := 0
	SwPressQ := 0
	SwPressMs := 90
	SwPressDecT := 0
	SwPressNom := 0
	SwPressCx := 0
	SwPressCy := 0
	SwPressPre := false
	SwPressSx := 0
	SwPressSy := 0
	SwWantK := 0
	SwWantT := 0
	SwWantNom := 0
	SwWantPre := false
	SwWantSx := 0
	SwWantSy := 0
	SwWantCx := 0
	SwWantCy := 0
	SwLitFastT := 0
	SwLitFastV := 0
	SwWantStrk := 0
	SwPressLit := 0
	SwLitRawN := 0
	SwHov1 := 0.025
	SwHov2 := 0.03
	SwMoveOn := 0.06
	SwHyb := 0.012
	SwPhaseReset()
	if (MacroRunning and RobloxHwnd and WinActive("ahk_id " . RobloxHwnd))
		MouseMove, %LookDownX%, %LookDownY%, 0
}

SwPhaseReset() {
	global SwVetoM, SwVetoZ, SwRecZ, SwDwell, SwDwellPN, SwPressN, SwClickStall, SwPress0At, SwUnsureK, SwUnsureT, SwUnsureR
	global SwSlotSt, SwSlotFirst, SwSlotHits, SwSlotLvl, SwSlotGone, SwOrder, SwK0, SwClicks, SwClickAt, SwClickLit, SwClickSlot, SwRetry, SwSlotBlind
	global SwStop, SwStopWhy, SwLastClick, SwTie, SwLastOnset, SwGradOk, SwPurpleN, SwClickTook, SwTieWas, SwWantK, SwWantStrk
	global SwOverK, SwOverT, SwOverL, SwOverR, SwOverS, SwTryAt
	SwPreEnd("reset")
	SwDwell := false
	SwWantK := 0
	SwWantStrk := 0
	SwSlotSt := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotFirst := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotHits := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotLvl := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotGone := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwSlotBlind := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwTie := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwTieWas := [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	SwVetoM := 0
	SwVetoZ := -1
	SwRecZ := -1
	SwOrder := []
	SwK0 := -1
	SwClicks := 0
	SwClickAt := 0
	SwClickLit := 0
	SwClickSlot := 0
	SwRetry := 0
	SwPurpleN := 0
	SwClickTook := 0
	SwDwellPN := 0
	SwPressN := 0
	SwClickStall := 0
	SwPress0At := 0
	SwUnsureK := 0
	SwUnsureT := 0
	SwUnsureR := 0
	SwOverK := 0
	SwOverT := 0
	SwOverL := 0
	SwOverR := -1
	SwOverS := 0
	SwTryAt := 0
	SwStop := false
	SwStopWhy := ""
	SwLastClick := 0
	SwLastOnset := 0
	SwGradOk := false
}

SwSlotX(k) {
	global SwSlotC0, SwPitch
	return SwSlotC0 + (k - 1) * SwPitch
}

SwScan() {
	global SwScanned, SwReady, pCaptureBits, CaptureW, CaptureH, pNoteBits, NoteFresh, SwFrameT
	global SwFound, SwBarL, SwBarW, SwFishX, SwPhase, SwPhaseT, SwInvalidT, SwUndarkT, SwStarsValid, SwLit, SwLitPrev, SwLastStep, SwK0, SwClicks, SwStop, SwStopWhy, SwGradOk, SwWRing, SwStarStableT, SwLastClick
	global SwW, SwWMeas, SwMeasN, SwPostT, SwBarHold, SwCleanL, SwCleanW
	if (SwScanned)
		return true
	SwScanned := true
	if (!SwReady)
		SwSetup()
	if (!pCaptureBits or CaptureW < 40 or CaptureH < 40)
		return false
	now := SwNow()
	SwFrameT := now
	SwStarsRead(now)
	SwBarScan(now)
	SwFishScan(now)
	dark := SwDarkTest()
	if (SwPhase = 0)
		{
		if (SwStarsValid and dark and SwFound)
			{
			SwPhase := 1
			SwPhaseT := now
			SwInvalidT := 0
			SwUndarkT := 0
			SwPhaseReset()
			SwWMeas := false
			SwMeasN := 0
			SwLitPrev := SwLit
			SwLog("phase start lit=" . SwLit)
			}
		}
	else
		{
		if (SwStarsValid)
			SwInvalidT := 0
		else if (!SwInvalidT)
			SwInvalidT := now
		if (dark)
			SwUndarkT := 0
		else if (!SwUndarkT and now - SwLastClick >= 1.0 and now - SwPhaseT >= 1.0)
			SwUndarkT := now
		if ((SwInvalidT and now - SwInvalidT > 0.2) or (SwUndarkT and now - SwUndarkT > 1.0))
			{
			SwPhase := 0
			SwWRing := []
			SwPostT := now
			if (SwWMeas)
				SwWRing := [SwW]
			SwWMeas := false
			SwMeasN := 0
			SwLog("phase end" . (SwInvalidT ? " stars" : "") . (SwUndarkT ? " undark" : ""))
			SwPreEnd("phase end")
			}
		if (SwPhase and SwStarsValid and SwLit < SwLitPrev)
			{
			if (SwLit = 0)
				{
				SwLog("lit reset " . SwLitPrev . "->0")
				SwPhaseReset()
				SwWMeas := false
				SwMeasN := 0
				SwPhaseT := now
				}
			else
				SwLog("lit dropped " . SwLitPrev . "->" . SwLit . " ignored")
			}
		if (SwStarsValid)
			SwLitPrev := SwLit
		}
	if (SwPhase and SwFound)
		{
		if (!SwGradOk and !SwZoneLen(SwCleanL, SwCleanL + Round(SwCleanW) - 1))
			SwGradLearn()
		SwSlotsScan(now)
		}
	else if (SwPhase and SwBarHold and SwGradOk)
		SwSlotsScan(now, true)
	if (SwPhase and SwLastStep and now - SwLastStep > 1.0 and !SwStop and SwOrderCount() > 0)
		{
		SwStop := true
		SwStopWhy := "gap " . Round((now - SwLastStep) * 1000)
		SwLog("stop: " . SwStopWhy)
		}
	SwLastStep := now
	SwTip(now)
	return true
}

SwOrderCount() {
	global SwOrder
	return SwOrder.Length()
}

SwStarsRead(now) {
	global pNoteBits, NoteW, NoteH, NoteOriginX, NoteOriginY, SwS, SwSB, SwSX, WindowWidth, SwPrmWh, SwPrmWhI, SwPrmStU, SwPrmStUI
	global SwStarFound, SwStarY, SwStarX0, SwStarPitch, SwStarRetryT, SwStarV, SwStarT, SwStarsValid, SwLit, SwPitch, SwSlotC0, SwPhase, SwStarOkT, SwLitRaw, SwLitRawT, SwFastClicks
	global SwClickAt, SwClickLit, SwLitFastT, SwLitFastV, SwLitRawN, SwClickSlot, FishBarLeft
	global SwPitchRef, SwPitchRefH, SwStarStableT, WindowHeight, SwStarYRef, SwStarYRefH
	if (!pNoteBits or NoteW < 40 or NoteH < 8)
		{
		SwStarsValid := false
		return
		}
	if (SwStarFound)
		{
		if (SwStarRow(SwStarY, cs, tot))
			SwStarSet(cs)
		else if (!SwPhase)
			{
			SwStarFound := false
			SwStarRetryT := now
			}
		}
	if (!SwStarFound)
		{
		if (SwStarRetryT and now - SwStarRetryT < 0.2)
			{
			SwStarsValid := false
			return
			}
		SwStarRetryT := now
		if (!SwStarFind())
			{
			SwStarsValid := false
			return
			}
		}
	nom := 0.0625 * WindowHeight
	if (SwPitchRef > 0 and SwPitchRefH = WindowHeight and (SwStarPitch < 0.95 * SwPitchRef or SwStarPitch > 1.05 * SwPitchRef) and SwStarStableT and now - SwStarStableT >= 0.3 and SwStarPitch >= 0.90 * nom and SwStarPitch <= 1.05 * nom)
		{
		SwPitchRef := -1
		SwLog("star pitch unlearned " . Round(SwStarPitch, 2))
		}
	learned := (SwPitchRef > 0 and SwPitchRefH = WindowHeight)
	pref := learned ? SwPitchRef : nom
	if (SwStarPitch < 0.95 * pref or SwStarPitch > 1.05 * pref)
		{
		if (learned or SwStarPitch < 0.90 * pref or SwStarPitch > 1.05 * pref or !SwStarStableT or now - SwStarStableT < 0.1)
			{
			SwStarsValid := false
			return
			}
		}
	Loop 12
		{
		x := Round(SwStarX0 + (A_Index - 1) * SwStarPitch) - NoteOriginX
		if (x < 1 or x >= NoteW - 1)
			continue
		p := pNoteBits + (SwStarY * NoteW + x) * 4
		r := 0
		g := 0
		b := 0
		Loop 3
			{
			px := NumGet(p + (A_Index - 2) * 4, 0, "UInt")
			b += px & 0xFF
			g += (px >> 8) & 0xFF
			r += (px >> 16) & 0xFF
			}
		r := r // 3
		g := g // 3
		b := b // 3
		mn := (r < g) ? ((r < b) ? r : b) : ((g < b) ? g : b)
		v := 0
		if (mn >= 200)
			v := 2
		else if (Abs(r - 60) <= 30 and Abs(g - 28) <= 30 and Abs(b - 96) <= 30)
			v := 1
		if (v)
			{
			SwStarV[A_Index] := v
			SwStarT[A_Index] := now
			}
		}
	valid := true
	lit := 0
	pre := true
	Loop 12
		{
		if (now - SwStarT[A_Index] > 0.15)
			valid := false
		if (SwStarV[A_Index] = 2 and pre)
			lit++
		else
			pre := false
		}
	SwStarsValid := valid
	if (valid and !(SwPitchRef > 0 and SwPitchRefH = WindowHeight) and SwStarStableT and now - SwStarStableT >= 0.3 and Abs(SwStarPitch / nom - 1) > 0.01 and SwStarPitch >= 0.95 * nom)
		{
		SwPitchRef := SwStarPitch
		SwPitchRefH := WindowHeight
		SwLog("star pitch learned " . Round(SwStarPitch, 2))
		}
	if (valid)
		{
		SwStarYRef := SwStarY
		SwStarYRefH := WindowHeight
		}
	if (valid)
		{
		if (lit != SwLitRaw)
			{
			if (SwClickAt and SwClickSlot and (lit = SwClickLit + 1 or (SwClickLit = 11 and lit = 0)))
				SwGlowAdd(Round(SwSlotX(SwClickSlot)) - Round(FishBarLeft), now)
			SwLitRaw := lit
			SwLitRawT := now
			SwLitRawN := 1
			}
		else
			SwLitRawN := SwLitRawN + 1
		if (SwLitFastT and now - SwLitFastT < 0.1 and SwLitRaw = SwLitFastV - 1)
			{
			SwLog("star revert " . SwLitFastV . "->" . SwLitRaw)
			SwLitFastT := 0
			}
		if (now - SwLitRawT >= (SwFastClicks ? 0.03 : 0.1))
			SwLit := SwLitRaw
		else if (SwClickAt and SwLitRaw = SwClickLit + 1 and SwLit != SwLitRaw and SwLitRawN >= 2)
			{
			SwLit := SwLitRaw
			SwLitFastT := now
			SwLitFastV := SwLitRaw
			}
		SwStarOkT := now
		}
	else if (SwPhase and SwStarOkT and now - SwStarOkT > 0.5)
		{
		SwStarFound := false
		SwStarRetryT := 0
		}
}

SwStarRow(y, ByRef cs, ByRef tot) {
	global pNoteBits, NoteW, NoteH, SwS, SwSB, SwSX, SwPrmWh, SwPrmWhI, SwPrmStU, SwPrmStUI
	cs := []
	tot := 0
	if (y < 0 or y >= NoteH)
		return false
	rr := []
	p := pNoteBits + y * NoteW * 4
	SwRuns(p, 0, NoteW - 1, SwPrmWh, SwPrmWhI, 2, rr)
	SwRuns(p, 0, NoteW - 1, SwPrmStU, SwPrmStUI, 2, rr)
	TryRunsMerge(rr, 2)
	wlo := Round(10 * SwS)
	whi := Round(60 * SwS)
	for i, v in rr
		{
		w := v[2] - v[1] + 1
		if (w >= wlo and w <= whi)
			{
			cs.Push((v[1] + v[2]) / 2)
			tot += w
			}
		}
	if (cs.Length() != 12)
		return false
	pitch := (cs[12] - cs[1]) / 11
	pmin := ((SwS < SwSX) ? SwS : SwSX) * 60
	pmax := ((SwS > SwSX) ? SwS : SwSX) * 120
	if (pitch < pmin or pitch > pmax)
		return false
	Loop 11
		{
		if (Abs(cs[A_Index + 1] - cs[A_Index] - pitch) > 0.08 * pitch)
			return false
		}
	return true
}

SwStarFind() {
	global NoteOriginX, NoteOriginY, NoteH, SwS, SwSB, SwStarFound, SwStarY, SwStarX0, SwStarPitch, SwPitch, SwSlotC0, SwStarYRef, SwStarYRefH, SwStarFullT, WindowHeight
	yn := Round(1060 * SwS) - NoteOriginY
	half := Round(10 * SwS)
	best := 0
	bcs := ""
	Loop % 2 * half + 1
		{
		y := yn - half + A_Index - 1
		if (!SwStarRow(y, cs, tot))
			continue
		if (tot > best)
			{
			best := tot
			SwStarY := y
			bcs := cs
			}
		}
	if (best <= 0)
		{
		by := -1
		if (SwStarYRef >= 0 and SwStarYRefH = WindowHeight)
			best := SwStarRows(SwStarYRef - half, SwStarYRef + half, 1, yn, half, by)
		if (by < 0 and (!SwStarFullT or SwNow() - SwStarFullT >= 1.0 or SwDarkTest()))
			{
			SwStarFullT := SwNow()
			st := Round(2 * SwS)
			if (st < 1)
				st := 1
			best := SwStarRows(0, NoteH - 1, st, yn, half, by)
			}
		if (by >= 0)
			{
			SwStarRow(by, bcs, tot)
			SwStarY := by
			}
		}
	if (best <= 0 or !IsObject(bcs))
		return false
	SwStarFound := true
	SwStarSet(bcs)
	SwLog("stars y=" . (NoteOriginY + SwStarY) . " x0=" . Round(SwStarX0) . " pitch=" . Round(SwStarPitch, 2))
	return true
}

SwPitchOk(p) {
	global SwPitchRef, SwPitchRefH, WindowHeight
	nom := 0.0625 * WindowHeight
	if (p >= 0.90 * nom and p <= 1.05 * nom)
		return true
	return (SwPitchRef > 0 and SwPitchRefH = WindowHeight and p >= 0.95 * SwPitchRef and p <= 1.05 * SwPitchRef)
}

SwStarRows(y0, y1, st, yn, half, ByRef by) {
	best := 0
	by := -1
	y := y0
	while (y <= y1)
		{
		if ((y < yn - half or y > yn + half) and SwStarRow(y, cs, tot) and tot > best and SwPitchOk((cs[12] - cs[1]) / 11))
			{
			best := tot
			by := y
			}
		y += st
		}
	if (by >= 0 and st > 1)
		{
		yc := by
		Loop % 2 * st - 1
			{
			y := yc - st + A_Index
			if (SwStarRow(y, cs, tot) and tot >= best and SwPitchOk((cs[12] - cs[1]) / 11))
				{
				best := tot
				by := y
				}
			}
		}
	return best
}

SwStarSet(cs) {
	global NoteOriginX, SwStarX0, SwStarPitch, SwPitch, SwSlotC0, SwStarStableT, SwSX
	np := (cs[12] - cs[1]) / 11
	if (Abs(np - SwStarPitch) > 0.4 or Abs(NoteOriginX + cs[1] - SwStarX0) > 1.5)
		SwStarStableT := SwNow()
	SwStarX0 := NoteOriginX + cs[1]
	SwStarPitch := np
	SwPitch := SwStarPitch * 1.28333
	if (Abs(SwPitch - 115.5 * SwSX) > 0.01 * 115.5 * SwSX)
		SwPitch := 115.5 * SwSX
	SwSlotC0 := SwStarX0 + 5.5 * SwStarPitch - 5.5 * SwPitch
}

SwFrameTop() {
	global pCaptureBits, CaptureW, CaptureH, SwPrmFr, SwPrmFrI, SwS, SwSB, SwLastC, FishBarLeft, FishBarTop, WindowWidth, WindowHeight, SwXBar, SwXBarN
	y0 := Round(WindowHeight * 0.83) - Round(FishBarTop)
	y1 := Round(WindowHeight * 0.89) - Round(FishBarTop)
	if (y0 < 0)
		y0 := 0
	if (y1 > CaptureH - 12)
		y1 := CaptureH - 12
	need := Round(3 * SwSB)
	if (need < 2)
		need := 2
	span := Round(8 * SwSB)
	cx := (SwLastC >= 0) ? SwLastC : WindowWidth / 2
	found := []
	for i, k in [-3, -2, -1, 1, 2, 3]
		{
		x := Round(cx + k * 0.05 * WindowWidth) - Round(FishBarLeft)
		if (x < 0 or x >= CaptureW)
			continue
		y := SwColScan(x, y0, y1, need, span, &SwPrmFr, &SwPrmFrI)
		Loop % SwXBarN
			{
			yy := SwColScan(x, y0, y1, need, span, &SwXBar + (A_Index - 1) * 48, &SwXBar + (A_Index - 1) * 48 + 24)
			if (yy >= 0 and (y < 0 or yy < y))
				y := yy
			}
		if (y >= 0)
			found.Push(y)
		}
	if (!found.Length())
		return -1
	return Round(SwMedian(found))
}

SwBarScan(now) {
	global SwFrStillRef, SwFrStillT, SwFoundT, SwBarHold, SwLitRawT
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwPrmFr, SwPrmFrI, SwFrTop, SwFrMiss, SwLastC, SwLastL, SwW, SwWSign, SwWRing, SwFound, SwBarL, SwBarW
	global SwPhase, FishBarLeft, FishBarTop, WindowWidth, WindowHeight, SwFrLearned, SwPiano, SwPianoDis, SwCleanL, SwCleanW, SwFrRef, SwFrRefT, SwFrMoveT
	global SwXBar, SwXBarN, SwWMeas, SwMeasN, SwMeasT, SwSM, SwSB, SwFrH, SwFrHC, SwFrT, SwFrTC, SwFrHT, SwFrBad, SwFrOk
	global SwCacheW, SwCacheH, SwCacheSB, SwCacheFrH, SwCacheFrT
	SwGlowZones(now)
	ft := SwFrameTop()
	nom := Round(1208 * SwS) - Round(FishBarTop)
	if (ft >= 0 and ft >= nom - Round(0.01 * WindowHeight) and ft <= nom + Round(0.06 * WindowHeight))
		{
		if (now - SwFrRefT >= 0.2)
			{
			if (SwFrRef >= 0 and Abs(ft - SwFrRef) > 5 * SwSB)
				{
				SwFrMoveT := now
				SwLog("frame top moved " . SwFrRef . "->" . ft)
				}
			SwFrRef := ft
			SwFrRefT := now
			}
		SwFrTop := ft
		SwFrMiss := 0
		if (SwFrStillRef < 0 or Abs(ft - SwFrStillRef) > 3 * SwSB)
			{
			SwFrStillRef := ft
			SwFrStillT := now
			}
		}
	else
		SwFrMiss++
	SwFound := false
	SwBarHold := false
	SwCleanL := -1
	SwCleanW := 0
	if (SwFrMiss > 6)
		{
		SwLastL := -1
		SwLastC := -1
		return
		}
	if (SwFrBad >= 3 and SwFrH > 0)
		{
		SwFrH := -1
		SwFrHC := -1
		SwFrBad := 0
		if (!SwFrOk)
			{
			SwSB := SwSM
			SwFrHT := now + 0.9
			}
		}
	if (SwFrH < 0 and SwFrMiss = 0 and now - SwFrMoveT >= 0.2 and Abs(SwFrTop - SwFrRef) <= 1 and now - SwFrHT >= 0.1)
		{
		SwFrHT := now
		SwFrameBot(SwFrTop, t0, t1, b0, b1)
		h2 := b0 + b1
		tcn := (t0 + t1) // 2
		if (b0 > 0 and SwFrHC > 0 and Abs(h2 - SwFrHC) <= 2 and Abs(tcn - SwFrTC) <= 1)
			{
			SwSB := (Abs(h2 / (168.0 * SwSM) - 1) > 0.03) ? h2 / 168.0 : SwSM
			ob := Round(84 * SwSB)
			SwFrH := (b0 <= ob and ob <= b1) ? ob : (h2 + 1) // 2
			ot := Round(2 * SwSB)
			SwFrT := (t0 <= ot and ot <= t1) ? ot : (t0 + t1 + 1) // 2
			SwFrOk := false
			SwLog("bar rows " . b0 . "-" . b1 . " top " . t0 . "-" . t1 . " sb " . Round(SwSB, 3))
			}
		SwFrHC := (b0 > 0) ? h2 : -1
		SwFrTC := (b0 > 0) ? tcn : -1
		}
	yt := SwFrTop + ((SwFrH > 0) ? SwFrT : Round(2 * SwSB))
	yb := SwFrTop + ((SwFrH > 0) ? SwFrH : Round(84 * SwSB))
	if (yt < 0 or yb >= CaptureH)
		return
	ra := []
	rb := []
	xa := Round(WindowWidth * 0.225) - Round(FishBarLeft)
	xb := Round(WindowWidth * 0.775) - Round(FishBarLeft)
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	SwRuns(pCaptureBits + yt * CaptureW * 4, xa, xb, SwPrmFr, SwPrmFrI, 3, ra)
	SwRuns(pCaptureBits + yb * CaptureW * 4, xa, xb, SwPrmFr, SwPrmFrI, 3, rb)
	if (SwXBarN)
		{
		SwRunsX(pCaptureBits + yt * CaptureW * 4, xa, xb, &SwXBar, SwXBarN, 3, ra)
		SwRunsX(pCaptureBits + yb * CaptureW * 4, xa, xb, &SwXBar, SwXBarN, 3, rb)
		}
	L := -1
	w := 0
	Wp := Round(WindowHeight * 0.625)
	if (SwPhase and !SwWMeas)
		SwW := Wp
	if (SwCleanFrame(ra, rb, yt, yb, cl, cw, now))
		{
		SwCleanL := cl
		SwCleanW := cw
		if (SwPhase)
			{
			if (!SwWMeas)
				{
				if (cw < 0.95 * Wp)
					{
					if (SwMeasN > 0 and now - SwMeasT > 0.3)
						SwMeasN := 0
					SwMeasN++
					SwMeasT := now
					one := false
					pc := SwPianoFind(cl, Round(cl + cw) - 1)
					if (pc >= 0)
						{
						if (Abs(pc - (cl + cw / 2.0)) <= 0.01 * WindowWidth)
							one := true
						else
							SwMeasN--
						}
					if (one or SwMeasN >= 2)
						{
						SwWMeas := true
						SwLog("bar measured " . Round(cw))
						}
					}
				else
					SwMeasN := 0
				}
			else if (cw >= 0.97 * Wp)
				{
				SwWMeas := false
				SwMeasN := 0
				SwW := Wp
				}
			if (SwWMeas)
				{
				SwW := cw
				L := cl
				w := Round(cw)
				}
			else if (Abs(cw - SwW) <= 0.03 * SwW)
				{
				L := cl
				w := Round(cw)
				}
			}
		else
			{
		SwWRing.Push(cw)
		if (SwWRing.Length() > 7)
			SwWRing.RemoveAt(1)
		n := SwWRing.Length()
		if (n >= 3)
			{
			l3 := [SwWRing[n - 2], SwWRing[n - 1], SwWRing[n]]
			m3 := SwMedian(l3)
			mx := l3[1]
			mn := l3[1]
			for i, v in l3
				{
				if (v > mx)
					mx := v
				if (v < mn)
					mn := v
				}
			if (mx - mn <= 0.01 * mx and Abs(m3 - SwW) > 0.03 * SwW)
				{
				SwW := m3
				SwWRing := l3
				}
			else
				SwW := SwMedian(SwWRing)
			}
		else
			SwW := cw
		if (Abs(cw - SwW) <= 0.03 * SwW or (SwLastL >= 0 and Abs(cw - SwBarW) <= 0.06 * SwW))
			{
			L := cl
			w := Round(cw)
			}
			}
		if (!SwFrLearned)
			SwFrameLearn(yt, cl, cw)
		}
	if (L < 0 and SwW > 0)
		{
		wi := Round(SwW)
		if (SwFit(ra, rb, yt, yb, wi, fl))
			{
			L := fl
			w := wi
			}
		}
	if (L < 0)
		{
		if (SwFrMiss = 0 and now - SwFrMoveT >= 0.2 and Abs(SwFrTop - SwFrRef) <= 1 and now - SwLitRawT >= 0.8 and SwDarkTest())
			SwFrBad++
		SwBarHold := (SwFoundT and now - SwFoundT < 0.5 and now - SwLitRawT < 0.6 and SwFrMiss = 0)
		return
		}
	SwFrBad := 0
	if (SwFrH > 0)
		{
		SwFrOk := true
		SwCacheW := WindowWidth
		SwCacheH := WindowHeight
		SwCacheSB := SwSB
		SwCacheFrH := SwFrH
		SwCacheFrT := SwFrT
		}
	SwFound := true
	SwFoundT := now
	SwBarL := Round(FishBarLeft) + L
	SwBarW := w
	SwLastL := L
	SwLastC := SwBarL + w / 2.0
	SwPianoCheck()
}

SwFrameCov(y, xa, xb) {
	global pCaptureBits, CaptureW, CaptureH, SwPrmFr, SwPrmFrI, SwXBar, SwXBarN
	if (y < 0 or y >= CaptureH)
		return 0
	rr := []
	SwRuns(pCaptureBits + y * CaptureW * 4, xa, xb, SwPrmFr, SwPrmFrI, 3, rr)
	if (SwXBarN)
		SwRunsX(pCaptureBits + y * CaptureW * 4, xa, xb, &SwXBar, SwXBarN, 3, rr)
	c := 0
	for i, v in rr
		c += v[2] - v[1] + 1
	return c
}

SwFrameBot(ft, ByRef t0, ByRef t1, ByRef r0, ByRef r1) {
	global CaptureW, CaptureH, SwS, SwSX, SwSB, FishBarLeft, WindowWidth
	t0 := -1
	t1 := -1
	r0 := -1
	r1 := -1
	xa := Round(WindowWidth * 0.225) - Round(FishBarLeft)
	xb := Round(WindowWidth * 0.775) - Round(FishBarLeft)
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	thin := Round(8 * ((SwSB > SwSX) ? SwSB : SwSX))
	if (thin < 3)
		thin := 3
	tc := []
	ct := 0
	Loop % thin + 1
		{
		c := SwFrameCov(ft + A_Index - 1, xa, xb)
		tc.Push(c)
		if (c > ct)
			ct := c
		}
	if (ct < 0.08 * WindowWidth)
		return
	u0 := 0
	while (u0 <= thin and tc[u0 + 1] < 0.6 * ct)
		u0++
	u1 := u0
	while (u1 + 1 <= thin and tc[u1 + 2] >= 0.6 * ct)
		u1++
	ya := ft + Round(60 * ((SwS < SwSX) ? SwS : SwSX))
	yz := ft + Round(110 * ((SwS > SwSX) ? SwS : SwSX))
	if (ya < 0)
		ya := 0
	if (yz > CaptureH - 1)
		yz := CaptureH - 1
	best := 0
	q0 := -1
	q1 := -1
	s0 := -1
	pk := 0
	y := ya
	while (y <= yz + 1)
		{
		c := (y <= yz) ? SwFrameCov(y, xa, xb) : 0
		if (y <= yz and c >= 0.6 * ct)
			{
			if (s0 < 0)
				{
				s0 := y
				pk := 0
				}
			if (c > pk)
				pk := c
			}
		else if (s0 >= 0)
			{
			if (y <= yz and y - s0 <= thin and pk > best)
				{
				best := pk
				q0 := s0 - ft
				q1 := y - 1 - ft
				}
			s0 := -1
			}
		y++
		}
	if (q0 < 0)
		return
	t0 := u0
	t1 := u1
	r0 := q0
	r1 := q1
}

SwCleanFrame(ra, rb, yt, yb, ByRef cl, ByRef cw, now) {
	global pCaptureBits, CaptureW, SwS, SwSB, SwPhase, WindowWidth, SwPrmFr, SwWMeas, SwPostT, SwPitch
	cl := -1
	cw := 0
	if (!ra.Length() or !rb.Length())
		return false
	mn := 6 * SwSB
	a1 := -1
	b1 := -1
	for i, v in ra
		{
		if (v[2] - v[1] + 1 >= mn)
			{
			if (a1 < 0)
				a1 := v[1]
			b1 := v[2]
			}
		}
	a2 := -1
	b2 := -1
	for i, v in rb
		{
		if (v[2] - v[1] + 1 >= mn)
			{
			if (a2 < 0)
				a2 := v[1]
			b2 := v[2]
			}
		}
	if (a1 < 0 or a2 < 0)
		return false
	agree := 6 * SwSB
	if (SwWMeas or (SwPostT and now - SwPostT < 1.0))
		agree := 10 * SwSB
	if (Abs(a1 - a2) > agree or Abs(b1 - b2) > agree)
		return false
	w1 := b1 - a1 + 1
	if (w1 < 0.08 * WindowWidth or w1 > 0.5 * WindowWidth)
		return false
	m := Round(0.2 * SwPitch)
	if (SwInZone(a1, m) or SwInZone(b1, m) or SwInZone(a2, m) or SwInZone(b2, m))
		return false
	e1 := SwZoneLen(a1, b1)
	e2 := SwZoneLen(a2, b2)
	c1 := SwCover(ra, a1, b1)
	c2 := SwCover(rb, a2, b2)
	w2 := b2 - a2 + 1
	if ((c1 < 0.85 * w1 or c2 < 0.85 * w2) and (e1 > 0.7 * w1 or 0.15 * c1 + 0.85 * SwCoverX(ra, a1, b1) < 0.85 * (w1 - e1) or 0.15 * c2 + 0.85 * SwCoverX(rb, a2, b2) < 0.85 * (w2 - e2)))
		return false
	if (SwPhase and SwDarkTest())
		{
		g3 := Round(3 * SwSB)
		g9 := Round(9 * SwSB)
		for i, y in [yt, yb]
			{
			p := pCaptureBits + y * CaptureW * 4
			x := a1 - g9
			while (x <= a1 - g3)
				{
				if (x < 0 or SwLum(p + x * 4) >= 240)
					return false
				x++
				}
			x := b1 + g3
			while (x <= b1 + g9)
				{
				if (x >= CaptureW or SwLum(p + x * 4) >= 240)
					return false
				x++
				}
			}
		}
	cl := (a1 + a2) // 2
	cw := ((b1 - a1 + 1) + (b2 - a2 + 1)) / 2.0
	return true
}

SwFrameLearn(yt, cl, cw) {
	global pCaptureBits, CaptureW, SwFrLearned, SwFrR, SwFrG, SwFrB, SwPrmFr
	p := pCaptureBits + yt * CaptureW * 4
	n := 0
	r := 0
	g := 0
	b := 0
	Loop 32
		{
		x := Round(cl + cw * (A_Index - 0.5) / 32)
		if (x < 0 or x >= CaptureW)
			continue
		if (PcFind(p + x * 4, 1, 4, SwPrmFr) != 0)
			continue
		px := NumGet(p + x * 4, 0, "UInt")
		b += px & 0xFF
		g += (px >> 8) & 0xFF
		r += (px >> 16) & 0xFF
		n++
		}
	if (n < 12)
		return
	SwFrR := r // n
	SwFrG := g // n
	SwFrB := b // n
	SwSetFrame(SwFrR, SwFrG, SwFrB)
	SwFrLearned := true
	SwLog("frame " . SwFrR . "," . SwFrG . "," . SwFrB . " n=" . n)
}

SwFit(ra, rb, yt, yb, w, ByRef L) {
	global pCaptureBits, CaptureW, SwS, SwSB, SwLastL, WindowWidth, SwPrmBk, SwPrmBkI
	L := -1
	cands := []
	for i, rr in [ra, rb]
		{
		for j, v in rr
			{
			if (v[2] - v[1] + 1 < 6 * SwSB)
				continue
			cands.Push(v[1])
			cands.Push(v[2] - w + 1)
			}
		}
	if (!cands.Length())
		return false
	ka := []
	kb := []
	xa := 0
	xb := CaptureW - 1
	SwRuns(pCaptureBits + yt * CaptureW * 4, xa, xb, SwPrmBk, SwPrmBkI, 0, ka)
	SwRuns(pCaptureBits + yb * CaptureW * 4, xa, xb, SwPrmBk, SwPrmBkI, 0, kb)
	d := Round(0.04 * w)
	if (d < 4)
		d := 4
	lim := Round(0.1 * WindowWidth)
	best := -999999
	bestIn := 0
	bestEx := 0
	for i, c in cands
		{
		if (SwLastL >= 0 and Abs(c - SwLastL) > lim)
			continue
		inside := SwCoverX(ra, c, c + w - 1) + SwCoverX(rb, c, c + w - 1)
		ex := SwZoneLen(c, c + w - 1)
		outside := SwCoverX(ra, c - d, c - 1) + SwCoverX(ra, c + w, c + w + d - 1) + SwCoverX(rb, c - d, c - 1) + SwCoverX(rb, c + w, c + w + d - 1)
		dark := SwCover(ka, c, c + w - 1) + SwCover(kb, c, c + w - 1)
		sc := inside - outside - 5 * dark
		if (SwLastL >= 0)
			sc -= Abs(c - SwLastL) * 0.25
		if (sc > best)
			{
			best := sc
			L := c
			bestIn := inside
			bestEx := ex
			}
		}
	pl := (L < 0) ? 0 : SwCover(ra, L, L + w - 1) + SwCover(rb, L, L + w - 1)
	if (L < 0 or ((bestEx > 0.7 * w or 0.3 * pl + 0.7 * bestIn < 1.4 * (w - bestEx)) and pl < 1.4 * w))
		{
		L := -1
		return false
		}
	return true
}

SwPianoFind(xa, xb) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwPrmBk, SwPrmBkI
	yb := SwFrTop + Round(21 * SwSB)
	yu := SwFrTop + Round(13 * SwSB)
	if (yb >= CaptureH or yu < 0)
		return -1
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	rr := []
	SwRuns(pCaptureBits + yb * CaptureW * 4, xa, xb, SwPrmBk, SwPrmBkI, 0, rr)
	pu := pCaptureBits + yu * CaptureW * 4
	for i, v in rr
		{
		ln := v[2] - v[1] + 1
		if (ln < 40 * SwSB or ln > 62 * SwSB)
			continue
		bright := 0
		x := v[1]
		while (x <= v[2])
			{
			if (SwLum(pu + x * 4) >= 320)
				bright++
			x++
			}
		if (bright < 0.6 * ln)
			continue
		return (v[1] + v[2]) / 2.0
		}
	return -1
}

SwPianoCheck() {
	global SwBarL, SwBarW, SwPiano, SwPianoDis, SwWRing, SwW, FishBarLeft, WindowWidth, SwLastL, SwLastC
	SwPiano := -1
	xa := SwBarL - Round(FishBarLeft)
	pc := SwPianoFind(xa, xa + SwBarW - 1)
	if (pc < 0)
		return
	SwPiano := Round(FishBarLeft) + pc
	c := SwBarL + SwBarW / 2.0
	if (Abs(c - SwPiano) > 0.015 * WindowWidth)
		{
		SwPianoDis++
		if (SwPianoDis >= 3)
			{
			SwLog("piano disagrees " . Round(c) . " vs " . Round(SwPiano) . " w=" . Round(SwW))
			SwWRing := []
			SwBarL := Round(SwPiano - SwBarW / 2.0)
			SwLastL := SwBarL - Round(FishBarLeft)
			SwLastC := SwBarL + SwBarW / 2.0
			SwPianoDis := 0
			}
		}
	else
		SwPianoDis := 0
}

SwFishScan(now) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwFishX, SwFishAt, SwFishLast, FishBarLeft, WindowWidth, SwPrmCap, SwPrmCapI, SwPrmHd, SwPrmHdI, SwFishHeld
	global SwFrMiss, SwFound, SwBarL, SwBarW
	global SwXCap, SwXCapN, SwXHd, SwXHdN
	SwFishX := -1
	yc := SwFrTop - Round(5 * SwSB)
	yh := SwFrTop - Round(41 * SwSB)
	if (yh < 0 or yc >= CaptureH)
		return
	xa := Round(WindowWidth * 0.225) - Round(FishBarLeft)
	xb := Round(WindowWidth * 0.775) - Round(FishBarLeft)
	if (xa < 0)
		xa := 0
	if (xb > CaptureW - 1)
		xb := CaptureW - 1
	rc := []
	rh := []
	SwRuns(pCaptureBits + yc * CaptureW * 4, xa, xb, SwPrmCap, SwPrmCapI, 0, rc)
	if (SwXCapN)
		SwRunsX(pCaptureBits + yc * CaptureW * 4, xa, xb, &SwXCap, SwXCapN, 0, rc)
	SwRuns(pCaptureBits + yh * CaptureW * 4, xa, xb, SwPrmHd, SwPrmHdI, 0, rh)
	if (SwXHdN)
		SwRunsX(pCaptureBits + yh * CaptureW * 4, xa, xb, &SwXHd, SwXHdN, 0, rh)
	caps := []
	for i, v in rc
		{
		ln := v[2] - v[1] + 1
		if (ln >= Floor(6 * SwSB) and ln <= Round(20 * SwSB))
			caps.Push((v[1] + v[2]) / 2.0)
		}
	heads := []
	for i, v in rh
		{
		ln := v[2] - v[1] + 1
		if (ln >= Floor(16 * SwSB) and ln <= Round(38 * SwSB))
			heads.Push((v[1] + v[2]) / 2.0)
		}
	fx := -1
	for i, c in caps
		{
		for j, h in heads
			{
			if (c - h >= -3 * SwSB and c - h <= 16 * SwSB)
				{
				fx := c
				break
				}
			}
		if (fx >= 0)
			break
		}
	if (fx < 0 and caps.Length() = 1)
		fx := caps[1]
	if (fx < 0 and heads.Length() = 1 and SwFishLast >= 0 and now - SwFishAt < 0.2)
		{
		h := heads[1] + 7.5 * SwSB
		if (Abs(Round(FishBarLeft) + h - SwFishLast) <= 0.05 * WindowWidth)
			fx := h
		}
	if (fx < 0)
		{
		held := (SwFishLast >= 0 and now - SwFishAt < 0.6 and SwFrMiss = 0 and SwFound and SwFishLast >= SwBarL + 0.15 * SwBarW
			and SwFishLast <= SwBarL + 0.85 * SwBarW and SwGlowNear(SwFishLast - Round(FishBarLeft), 1.1, 0.7, now))
		if (held)
			{
			SwFishX := SwFishLast
			if (!SwFishHeld)
				SwLog("fish held at " . Round(SwFishLast))
			}
		SwFishHeld := held
		return
		}
	SwFishHeld := false
	SwFishX := Round(FishBarLeft) + fx
	SwFishLast := SwFishX
	SwFishAt := now
}

SwDarkTest() {
	global pCaptureBits, CaptureW, SwS, SwSB, SwFrTop, FishBarLeft, WindowWidth, SwZL
	y := SwFrTop - Round(12 * SwSB)
	if (y < 0)
		return false
	n := 0
	d := 0
	p := pCaptureBits + y * CaptureW * 4
	Loop 24
		{
		x := Round(WindowWidth * (0.225 + 0.55 * (A_Index - 0.5) / 24)) - Round(FishBarLeft)
		if (x < 0 or x >= CaptureW or SwInZone(x, 0))
			continue
		px := NumGet(p + x * 4, 0, "UInt")
		b := px & 0xFF
		g := (px >> 8) & 0xFF
		r := (px >> 16) & 0xFF
		mx := (r > g) ? ((r > b) ? r : b) : ((g > b) ? g : b)
		n++
		if (mx < 50)
			d++
		}
	return (n >= (SwZL.Length() ? 8 : 12) and d >= 0.85 * n)
}

SwGradLearn() {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwCleanL, SwCleanW, SwGrad, SwGradOk, SwDarkR, SwDarkG, SwDarkB
	if (SwCleanL < 0 or SwCleanW < 20)
		return
	y := SwFrTop + Round(44 * SwSB)
	if (y >= CaptureH)
		return
	p := pCaptureBits + y * CaptureW * 4
	c := SwCleanL + SwCleanW / 2.0
	last := -1
	Loop 64
		{
		x := Round(SwCleanL + SwCleanW * (A_Index - 0.5) / 64)
		if (x < 0 or x >= CaptureW)
			continue
		if (Abs(x - c) <= 32 * SwSB)
			{
			if (last >= 0)
				{
				NumPut(NumGet(SwGrad, last * 3, "UChar"), SwGrad, (A_Index - 1) * 3, "UChar")
				NumPut(NumGet(SwGrad, last * 3 + 1, "UChar"), SwGrad, (A_Index - 1) * 3 + 1, "UChar")
				NumPut(NumGet(SwGrad, last * 3 + 2, "UChar"), SwGrad, (A_Index - 1) * 3 + 2, "UChar")
				}
			continue
			}
		px := NumGet(p + x * 4, 0, "UInt")
		NumPut(px & 0xFF, SwGrad, (A_Index - 1) * 3, "UChar")
		NumPut((px >> 8) & 0xFF, SwGrad, (A_Index - 1) * 3 + 1, "UChar")
		NumPut((px >> 16) & 0xFF, SwGrad, (A_Index - 1) * 3 + 2, "UChar")
		last := A_Index - 1
		}
	n := 0
	r := 0
	g := 0
	b := 0
	for i, x in [SwCleanL - Round(9 * SwSB), SwCleanL - Round(6 * SwSB), SwCleanL - Round(3 * SwSB), SwCleanL + Round(SwCleanW) + Round(3 * SwSB), SwCleanL + Round(SwCleanW) + Round(6 * SwSB), SwCleanL + Round(SwCleanW) + Round(9 * SwSB)]
		{
		if (x < 0 or x >= CaptureW)
			continue
		px := NumGet(p + x * 4, 0, "UInt")
		if ((px & 0xFF) >= 60 or ((px >> 8) & 0xFF) >= 60 or ((px >> 16) & 0xFF) >= 60)
			continue
		b += px & 0xFF
		g += (px >> 8) & 0xFF
		r += (px >> 16) & 0xFF
		n++
		}
	if (n >= 3)
		{
		SwDarkR := r // n
		SwDarkG := g // n
		SwDarkB := b // n
		}
	SwGradOk := true
	SwLog("gradient learned L=" . SwCleanL . " w=" . Round(SwCleanW) . " dark=" . SwDarkR . "," . SwDarkG . "," . SwDarkB)
}

SwSlotStrokes(k) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwPitch, FishBarLeft, SwPrmCore, SwPrmCoreI
	cx := Round(SwSlotX(k)) - Round(FishBarLeft)
	half := Round(0.45 * SwPitch)
	a := cx - half
	b := cx + half
	if (a < 0)
		a := 0
	if (b > CaptureW - 1)
		b := CaptureW - 1
	if (b - a < 8)
		return 0
	lo := Round(4 * SwSB)
	if (lo < 3)
		lo := 3
	hi := Round(20 * SwSB)
	gap := Round(2 * SwSB)
	if (gap < 2)
		gap := 2
	cnt := 0
	marg := (SwSB < 0.8) ? 80 : 120
	for i, dy in [20, 32, 44, 56, 68]
		{
		y := SwFrTop + Round(dy * SwSB)
		if (y < 0 or y >= CaptureH)
			continue
		p := pCaptureBits + y * CaptureW * 4
		rr := []
		SwRuns(p, a, b, SwPrmCore, SwPrmCoreI, 0, rr)
		for j, v in rr
			{
			ln := v[2] - v[1] + 1
			if (ln < lo or ln > hi)
				continue
			cl := 0
			x := v[1]
			while (x <= v[2])
				{
				cl += SwLum(p + x * 4)
				x++
				}
			cl := cl // ln
			thr := cl + marg
			if (thr > 640)
				thr := 640
			okl := false
			x := v[1] - gap
			while (x < v[1])
				{
				if (x >= a and SwLum(p + x * 4) >= thr)
					okl := true
				x++
				}
			okr := false
			x := v[2] + 1
			while (x <= v[2] + gap)
				{
				if (x <= b and SwLum(p + x * 4) >= thr)
					okr := true
				x++
				}
			if (okl and okr)
				cnt++
			}
		}
	return cnt
}

SwSlotWhite(k) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwPitch, FishBarLeft, SwPrmWh, SwPrmWhI
	cx := Round(SwSlotX(k)) - Round(FishBarLeft)
	half := Round(0.45 * SwPitch)
	a := cx - half
	b := cx + half
	if (a < 0)
		a := 0
	if (b > CaptureW - 1)
		b := CaptureW - 1
	cnt := 0
	for i, dy in [24, 44, 64]
		{
		y := SwFrTop + Round(dy * SwSB)
		if (y < 0 or y >= CaptureH)
			continue
		rr := []
		SwRuns(pCaptureBits + y * CaptureW * 4, a, b, SwPrmWh, SwPrmWhI, 0, rr)
		for j, v in rr
			{
			ln := v[2] - v[1] + 1
			if (ln >= 3 * SwSB and ln <= 40 * SwSB)
				cnt++
			}
		}
	return (cnt >= 2)
}

SwSlotsScan(now, held := false) {
	global SwSlotSt, SwSlotFirst, SwSlotHits, SwSlotLvl, SwSlotGone, SwOrder, SwK0, SwLit, SwClicks, SwStop, SwStopWhy, SwTie, SwLastOnset, SwZ
	global SwSlotBlind, SwFishX, SwSB
	Loop 12
		{
		k := A_Index
		st := SwSlotSt[k]
		if (st >= 2)
			continue
		c := SwSlotStrokes(k)
		if (c >= 1)
			{
			SwSlotGone[k] := 0
			if (st = 0)
				{
				SwSlotSt[k] := 1
				SwSlotFirst[k] := now
				SwSlotLvl[k] := c
				SwSlotHits[k] := (c >= 2) ? 1 : 0
				}
			else
				SwSlotHits[k] := (c >= 2) ? SwSlotHits[k] + 1 : SwSlotHits[k]
			if (SwSlotSt[k] = 1 and (SwSlotHits[k] >= 2 or c >= 4))
				SwAssign(k, now)
			}
		else if (st = 1 and !held)
			{
			if (!SwSlotGone[k])
				SwSlotGone[k] := now
			else if (now - SwSlotGone[k] > 0.3)
				{
				SwSlotSt[k] := 0
				SwSlotHits[k] := 0
				SwSlotGone[k] := 0
				}
			}
		else if (st = 0 and !held and (SwFishX < 0 or Abs(SwFishX - SwSlotX(k)) >= 40 * SwSB))
			SwSlotBlind[k] := now
		}
}

SwAssign(k, now) {
	global SwSlotSt, SwSlotFirst, SwSlotLvl, SwOrder, SwK0, SwLit, SwClicks, SwStop, SwStopWhy, SwTie, SwLastOnset, SwZ, SwPhaseT, SwStarStableT, SwLitRaw, SwLitRawT, SwTieWas, SwSlotBlind
	SwSlotSt[k] := 2
	if (SwK0 < 0 and now - SwStarStableT >= 0.1 and SwLit = SwLitRaw and now - SwLitRawT >= 0.3)
		SwK0 := SwLit
	pos := SwOrder.Length() + 1
	i := SwOrder.Length()
	while (i >= 1)
		{
		o := SwOrder[i]
		if (SwSlotFirst[o] > SwSlotFirst[k] or (SwSlotFirst[o] = SwSlotFirst[k] and SwSlotLvl[o] < SwSlotLvl[k]))
			pos := i
		else
			break
		i--
		}
	if (pos <= SwClicks and !SwStop)
		{
		SwStop := true
		SwStopWhy := "late onset"
		SwLog("stop: late onset slot " . k)
		}
	SwOrder.InsertAt(pos, k)
	if (pos > 1 and Abs(SwSlotFirst[SwOrder[pos - 1]] - SwSlotFirst[k]) < 0.15)
		{
		SwTie[k] := 1
		SwTie[SwOrder[pos - 1]] := 1
		}
	if (pos < SwOrder.Length() and Abs(SwSlotFirst[SwOrder[pos + 1]] - SwSlotFirst[k]) < 0.15)
		{
		SwTie[k] := 1
		SwTie[SwOrder[pos + 1]] := 1
		}
	b := SwSlotBlind[k]
	if (b < SwPhaseT)
		b := SwPhaseT
	Loop % pos - 1
		{
		o := SwOrder[A_Index]
		if (o != k and SwSlotFirst[o] >= b - 0.05)
			{
			SwTie[o] := 1
			SwTie[k] := 1
			}
		}
	Loop % SwOrder.Length() - pos
		{
		o := SwOrder[pos + A_Index]
		bo := SwSlotBlind[o]
		if (bo < SwPhaseT)
			bo := SwPhaseT
		if (SwSlotFirst[k] >= bo - 0.05)
			{
			SwTie[o] := 1
			SwTie[k] := 1
			}
		}
	Loop 12
		{
		if (SwTie[A_Index] = 1)
			SwTieWas[A_Index] := 1
		}
	SwLastOnset := now
	SwLog("onset slot " . k . " rank " . pos . " t+" . Round((now - SwPhaseT) * 1000) . " lvl " . SwSlotLvl[k] . (SwTie[k] ? " tie" : ""))
}

SwZodiac(i) {
	global SwZ
	return SwZ[Mod(i, 12) + 1]
}

SwClickStep() {
	global SwFrStillT, SwVetoM, SwVetoZ, SwDwell, SwDwellPN, SwPressN, SwClickStall, SwFrameT, SwReactEst, SwUnsureK, SwUnsureT, SwUnsureR, SwPressK, SwWantK, SwWantT, SwLitRaw
	global SwClickSigns, SwStop, SwStopWhy, SwPhase, SwStarsValid, SwFound, SwFishX, SwLit, SwK0, SwOrder, SwSlotSt, SwSlotFirst, SwClicks, SwClickAt, SwClickLit, SwClickSlot, SwFastClicks
	global SwRetry, SwLastClick, SwLastOnset, SwTie, SwLockFail, SwBarL, SwBarW, SwS, SwSB, SwFrMiss, WindowWidth, SwPhaseT, SwStarStableT, SwPurpleN, SwFrMoveT, SwLitRaw, SwClickTook, SwLitRawT
	global SwTieWas, SwSlotGone, PrecisionDown, PrecisionDownAt, QpcFreq, SwSlotBlind, SwBarHold, MacroRunning, SwRetryClicks, SwTryAt, SwOverS
	SwPressTick()
	if (SwPhase and SwClickSigns)
		SwCursorGuard()
	if (SwPressK)
		return
	if (SwWantK)
		{
		if (SwStop or SwLockFail or !SwPhase or !SwClickSigns or !MacroRunning)
			SwWantK := 0
		else if (SwSlotWhite(SwWantK) or (SwClickAt and SwWantK = SwClickSlot and (SwLitRaw = SwClickLit + 1 or (SwClickLit = 11 and SwLitRaw = 0))))
			{
			SwLog("want dropped slot " . SwWantK)
			SwWantK := 0
			}
		else if (SwNow() - SwWantT > 0.25)
			{
			SwLog("want expired slot " . SwWantK)
			SwWantK := 0
			}
		else if ((!SwFound and !SwBarHold) or SwFishX < 0)
			return
		else if ((SwFishX < SwBarL - 10 * SwSB or SwFishX > SwBarL + SwBarW + 10 * SwSB) and !(SwFastClicks and !PrecisionDown and SwFishX < SwBarL - 10 * SwSB))
			{
			SwLog("want dropped slot " . SwWantK . " (fish outside)")
			SwWantK := 0
			}
		else
			{
			SwDoClick(SwWantK, SwWantT)
			return
			}
		}
	if (!SwClickSigns or SwStop or SwLockFail or !SwPhase or !SwStarsValid)
		return
	now := SwNow()
	if (SwClickAt and (SwLit = SwClickLit + 1 or (SwClickLit = 11 and SwLit = 0)))
		{
		if (SwDwell)
			SwReactLearn()
		SwSlotSt[SwClickSlot] := 3
		SwClickAt := 0
		SwRetry := 0
		SwPurpleN := 0
		SwPressN := 0
		SwTryAt := 0
		SwOverS := 0
		SwLog("click ok slot " . SwClickSlot . " lit " . SwLit)
		if (SwDwell)
			SwDwellEnd()
		return
		}
	if ((!SwFound and !SwBarHold) or SwFishX < 0)
		return
	if (SwClickAt)
		{
		if (SwLit != SwClickLit)
			{
			SwStop := true
			SwStopWhy := "lit " . SwClickLit . "->" . SwLit
			SwLog("stop: " . SwStopWhy)
			return
			}
		ta := (SwRetryClicks and SwTryAt > SwClickAt) ? SwTryAt : SwClickAt
		fout := (SwFishX < SwBarL - 10 * SwSB or SwFishX > SwBarL + SwBarW + 10 * SwSB) and !(SwFastClicks and !PrecisionDown and SwFishX < SwBarL - 10 * SwSB)
		left := SwRetryClicks and SwPressN + SwRetry < 3 and SwClickSlot != SwOverS
		more := left and !fout
		if (SwDwell)
			{
			if (SwLitRaw != SwClickLit or SwSlotWhite(SwClickSlot) or SwFrameT - SwClickAt >= 0.5)
				{
				if (SwLitRaw = SwClickLit + 1 or (SwClickLit = 11 and SwLitRaw = 0))
					SwReactLearn()
				SwDwellEnd()
				}
			else
				{
				SwDwellPN := (SwSlotStrokes(SwClickSlot) >= 2) ? SwDwellPN + 1 : 0
				fl := Max(0.35, 1.5 * SwReactEst) + SwClickStall
				if (SwDwellPN >= 2 and (SwRetryClicks ? more : SwPressN < 1) and fl <= 0.45 and SwFrameT - ta >= fl and !(SwFrMoveT and now - SwFrMoveT < 0.4))
					{
					SwPressN := SwPressN + 1
					SwDwellPN := 0
					SwTryAt := now
					SwLog("repress " . SwPressN . " slot " . SwClickSlot)
					SwDoClick(SwClickSlot, now)
					return
					}
				}
			}
		if (now - ta < 1.0 + SwClickTook)
			return
		if (SwSlotWhite(SwClickSlot))
			{
			if (now - SwClickAt < 1.0 or (SwLitRaw != SwClickLit and now - SwClickAt < 1.5))
				return
			SwStop := true
			SwStopWhy := "white, star not lit"
			SwLog("stop: " . SwStopWhy)
			return
			}
		if (SwSlotStrokes(SwClickSlot) >= 2)
			SwPurpleN := SwPurpleN + 1
		else
			SwPurpleN := 0
		if (SwPurpleN >= 2 and (SwRetryClicks ? more : SwRetry < 1) and !(SwFrMoveT and now - SwFrMoveT < 0.4) and now - SwLitRawT >= 0.3)
			{
			SwRetry := SwRetry + 1
			SwPurpleN := 0
			SwTryAt := now
			SwLog("retry " . SwRetry . " slot " . SwClickSlot . " (still purple)")
			SwDoClick(SwClickSlot, now)
			return
			}
		if (now - ta < 1.5 or (left and fout))
			return
		SwStop := true
		SwStopWhy := "click failed"
		SwLog("stop: " . SwStopWhy)
		return
		}
	if (SwLit != SwLitRaw)
		return
	if (SwK0 < 0)
		{
		if (now - SwStarStableT < 0.1 or now - SwLitRawT < 0.3 or !SwOrder.Length())
			return
		SwK0 := SwLit
		SwLog("k0 " . SwK0)
		}
	if (SwLit >= 12 or now - SwLastClick < (SwFastClicks ? 0.05 : 0.2))
		return
	if (SwLit < SwK0)
		{
		SwStop := true
		SwStopWhy := "lit below k0"
		SwLog("stop: " . SwStopWhy)
		return
		}
	i := SwLit - SwK0 + 1
	if (i > SwOrder.Length())
		return
	k := SwOrder[i]
	if (SwSlotSt[k] = 3)
		{
		SwStop := true
		SwStopWhy := "target already clicked"
		SwLog("stop: " . SwStopWhy . " slot " . k)
		return
		}
	if (!SwFound and (SwTie[k] or SwTieWas[k]))
		return
	fast := (SwFastClicks and !SwTie[k] and !SwTieWas[k])
	if (now - SwSlotFirst[k] < (SwFastClicks ? (SwTie[k] ? 0.2 : 0.1) : 0.35) or SwSlotWhite(k))
		return
	settled := (SwOrder.Length() >= 12 - SwK0) or (SwOrder.Length() > i) or (now - SwLastOnset >= (SwFastClicks ? 0.15 : 0.35))
	if (!settled)
		return
	if (fast)
		{
		Loop 12
			{
			if (A_Index != k and SwSlotSt[A_Index] = 1 and !SwSlotGone[A_Index] and now - SwSlotFirst[A_Index] < 0.5 and (SwSlotFirst[A_Index] <= SwSlotFirst[k] + 0.15 or Max(SwSlotBlind[A_Index], SwPhaseT) <= SwSlotFirst[k] + 0.15))
				return
			}
		}
	if (SwFrMiss or (SwFrMoveT and now - SwFrMoveT < 0.4 and now - SwFrStillT < 0.15))
		return
	if ((SwFishX < SwBarL - 10 * SwSB or SwFishX > SwBarL + SwBarW + 10 * SwSB) and !(SwFastClicks and !PrecisionDown and SwFishX < SwBarL - 10 * SwSB))
		return
	z := Mod(SwK0 + i - 1, 12)
	if (SwTie[k])
		{
		j := i + 1
		while (j <= SwOrder.Length() and SwTie[SwOrder[j]])
			j++
		if (j - 1 > i)
			{
			best := k
			bestS := -9
			secondS := -9
			nleft := 0
			lone := 0
			firstLeft := 0
			Loop % j - i
				{
				kk := SwOrder[i + A_Index - 1]
				if (z = SwVetoZ and (SwVetoM >> (kk - 1)) & 1)
					continue
				tdZ := -1
				tdS := -9
				sc := SwTplBest2(kk, z, tdZ, tdS)
				if (tdS >= 0.5 and tdZ != z and tdS >= sc + 0.2)
					{
					SwLog("tie drop slot " . kk . " looks like " . SwZodiac(tdZ) . " (" . Round(tdS, 3) . ")")
					continue
					}
				if (nleft = 0)
					firstLeft := kk
				nleft++
				lone := kk
				if (sc > bestS)
					{
					secondS := bestS
					bestS := sc
					best := kk
					}
				else if (sc > secondS)
					secondS := sc
				}
			if (nleft = 1)
				best := lone
			else if (nleft > 1 and !(bestS >= 0.5 and bestS - secondS >= 0.08))
				{
				best := firstLeft
				SwLog("tie by order slot " . best . " for " . SwZodiac(z) . " (" . Round(bestS, 3) . " vs " . Round(secondS, 3) . ")")
				}
			if (nleft = 0)
				{
				if (SwRecover(i, z))
					return
				if (now - SwLastOnset > 1.0)
					{
					SwStop := true
					SwStopWhy := "tie unresolved " . SwZodiac(z)
					SwLog("stop: " . SwStopWhy . " (" . Round(bestS, 3) . " vs " . Round(secondS, 3) . ")")
					}
				return
				}
			if (best != k)
				{
				Loop % SwOrder.Length()
					{
					if (SwOrder[A_Index] = best)
						{
						SwOrder.RemoveAt(A_Index)
						break
						}
					}
				SwOrder.InsertAt(i, best)
				SwLog("tie pick slot " . best . " for " . SwZodiac(z) . " (" . Round(bestS, 3) . ")")
				k := best
				}
			}
		SwTie[k] := 0
		}
	if (SwFastClicks and PrecisionDown)
		{
		DllCall("QueryPerformanceCounter", "Int64*", qn)
		if ((qn - PrecisionDownAt) * 1000.0 / QpcFreq < 250)
			return
		}
	if (fast)
		{
		if (SwTplOk(k, z) = 0)
			{
			if (SwRecover(i, z))
				return
			if (SwRetryClicks)
				{
				SwOverride(i, k, z, now)
				return
				}
			SwStop := true
			SwStopWhy := "shape veto " . SwZodiac(z) . " slot " . k
			SwLog("stop: " . SwStopWhy)
			return
			}
		SwDoClick(k, now)
		return
		}
	res := SwTplOk(k, z)
	if (res = 1)
		{
		SwDoClick(k, now)
		return
		}
	rearm := (SwTieWas[k] and i < SwOrder.Length() and SwTie[SwOrder[i + 1]])
	if (res = 3)
		{
		if (SwUnsureK != k * 16 + z)
			{
			SwUnsureK := k * 16 + z
			SwUnsureT := now
			}
		if ((!SwFastClicks and !SwRetryClicks) or now - SwUnsureT < 0.2)
			return
		if (rearm and SwUnsureR != k * 16 + z)
			{
			SwUnsureR := k * 16 + z
			SwTie[k] := 1
			SwLog("unsure retie slot " . k . " for " . SwZodiac(z))
			return
			}
		SwLog("unsure click slot " . k . " for " . SwZodiac(z))
		SwDoClick(k, now)
		return
		}
	if (SwRecover(i, z))
		return
	if (rearm)
		{
		if (SwVetoZ != z)
			{
			SwVetoZ := z
			SwVetoM := 0
			}
		SwVetoM := SwVetoM | (1 << (k - 1))
		SwTie[k] := 1
		SwLog("tie retry slot " . k . " not " . SwZodiac(z))
		return
		}
	if (SwRetryClicks)
		{
		SwOverride(i, k, z, now)
		return
		}
	SwStop := true
	SwStopWhy := "shape veto " . SwZodiac(z) . " slot " . k
	SwLog("stop: " . SwStopWhy)
}

SwOverride(i, k, z, now) {
	global SwOverK, SwOverT, SwOverL, SwOverR, SwOverS, SwRecZ
	if (SwOverK != k * 16 + z or now - SwOverL > 0.1)
		{
		SwOverK := k * 16 + z
		SwOverT := now
		}
	SwOverL := now
	if (now - SwOverT < 0.2)
		return
	if (SwOverR != z)
		{
		SwOverR := z
		SwRecZ := -1
		if (SwRecover(i, z))
			return
		}
	SwOverS := k
	SwLog("veto override slot " . k . " for " . SwZodiac(z))
	SwDoClick(k, now)
}

SwCursorGuard() {
	global RobloxHwnd, MacroRunning, FishBarLeft, FishBarRight, FishBarTop, FishBarBottom, WindowHeight, LookDownX, LookDownY
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwPreNudgeAt, SwStop, SwDwell, SwClickSlot, SwClickAt, SwFastClicks
	global SwPressK, SwHov1, SwMoveOn, SwHyb, SwWantK, SwLockN, SwLockFail, SwStopWhy, SwWantStrk
	if (!MacroRunning or !RobloxHwnd or !WinActive("ahk_id " . RobloxHwnd))
		return false
	if (SwPressK)
		return false
	moved := false
	if (SwPreK)
		{
		CoordMode, Mouse, Screen
		MouseGetPos, mx, my
		el := SwNow() - SwPreAt
		if (Abs(mx - SwPreX - SwPreNudge) > 2 or Abs(my - SwPreY) > 2)
			{
			CoordMode, Mouse, Client
			SwPreK := 0
			SwDwell := false
			moved := true
			SwLog("prehover ended (cursor moved)")
			if (SwWantK and (Abs(mx - SwPreX - SwPreNudge) > 8 or Abs(my - SwPreY) > 8))
				{
				SwWantStrk := SwWantStrk + 1
				if (SwWantStrk >= 3)
					{
					SwWantK := 0
					SwLockN++
					SwLockFail := true
					SwStop := true
					SwStopWhy := "cursor locked"
					SwLog("stop: cursor locked (" . mx . "," . my . " vs " . SwPreX . "," . SwPreY . ")")
					}
				}
			}
		else if (SwStop or el >= 0.8)
			{
			CoordMode, Mouse, Client
			SwPreEnd(SwStop ? "stop" : "timeout")
			return true
			}
		else if (SwDwell and SwFastClicks and SwPreK = SwClickSlot and SwNow() - SwClickAt >= SwMoveOn - SwHyb)
			{
			rem := SwMoveOn - (SwNow() - SwClickAt)
			if (rem > 0)
				PreciseSleep(rem * 1000)
			CoordMode, Mouse, Client
			SwPreNext()
			return false
			}
		else
			{
			h1 := SwFastClicks ? SwHov1 : 0.075
			if (!SwPreNudge and el >= h1 - SwHyb)
				{
				rem := h1 - el
				if (rem > 0)
					PreciseSleep(rem * 1000)
				MouseMove, % SwPreX + 1, % SwPreY, 0
				SwPreNudge := 1
				SwPreNudgeAt := SwNow()
				}
			CoordMode, Mouse, Client
			return false
			}
		}
	MouseGetPos, mx, my
	if (my < FishBarTop - 0.03 * WindowHeight or my > FishBarBottom or mx < FishBarLeft or mx > FishBarRight)
		return false
	MouseMove, %LookDownX%, %LookDownY%, 0
	if (moved)
		SwParkSet()
	SwLog("cursor parked from " . mx . "," . my)
	return true
}

SwDoClick(k, now) {
	global RobloxHwnd, PrecisionDown, PrecisionUpAt, SwFishX, SwSB, SwFrTop, FishBarTop, SwClickLit, SwClickSlot, SwLit, SwLockFail, SwLockN, SwStop, SwStopWhy, SwLastStep, SwFastClicks
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwPreNudgeAt, ControlMode, MacroRunning
	global SwDwell, SwPressN, SwWantK, SwWantT, SwWantNom, SwWantPre, SwWantSx, SwWantSy, SwWantCx, SwWantCy, SwPressK, SwPressQ, SwPressMs, SwPressDecT, SwPressNom, SwPressCx, SwPressCy, SwPressPre, SwPressSx, SwPressSy, SwHov1, SwHov2, SwHyb
	global SwWantStrk, SwPressLit
	if (SwPressK)
		return false
	if (!RobloxHwnd or !WinActive("ahk_id " . RobloxHwnd))
		return false
	wasWant := SwWantK
	atomic := (ControlMode = "Manual" or !MacroRunning)
	nomA := 0
	if (PrecisionDown or GetKeyState("LButton"))
		{
		send {lbutton up}
		PrecisionDown := false
		DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
		}
	if (wasWant = k)
		{
		cx := SwWantCx
		cy := SwWantCy
		sx := SwWantSx
		sy := SwWantSy
		}
	else
		{
		cx := Round(SwSlotX(k))
		if (Abs(SwFishX - cx) < 20 * SwSB)
			cx := cx + ((SwFishX >= cx) ? -Round(22 * SwSB) : Round(22 * SwSB))
		cy := Round(FishBarTop) + SwFrTop + Round(44 * SwSB)
		VarSetCapacity(pt, 8, 0)
		NumPut(cx, pt, 0, "Int")
		NumPut(cy, pt, 4, "Int")
		DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &pt)
		sx := NumGet(pt, 0, "Int")
		sy := NumGet(pt, 4, "Int")
		}
	h1 := SwFastClicks ? SwHov1 : 0.075
	h2 := SwFastClicks ? SwHov2 : 0.075
	CoordMode, Mouse, Screen
	pre := false
	if (SwPreK = k and Abs(sx - SwPreX) <= 3 and Abs(sy - SwPreY) <= 3)
		{
		MouseGetPos, mx, my
		if (Abs(mx - SwPreX - SwPreNudge) <= 2 and Abs(my - SwPreY) <= 2)
			{
			pre := true
			sx := SwPreX
			sy := SwPreY
			}
		}
	if (!pre)
		{
		MouseMove, %sx%, %sy%, 0
		SwPreX := sx
		SwPreY := sy
		SwPreK := k
		SwPreNudge := 0
		SwPreNudgeAt := 0
		SwPreAt := SwNow()
		SwDwell := false
		if (!atomic)
			{
			CoordMode, Mouse, Client
			if (wasWant != k)
				{
				SwWantK := k
				SwWantT := now
				SwWantNom := (h1 + h2) * 1000
				SwWantPre := false
				SwWantSx := sx
				SwWantSy := sy
				SwWantCx := cx
				SwWantCy := cy
				SwWantStrk := 0
				}
			else
				{
				SwWantNom := SwWantNom + (h1 + h2) * 1000
				SwWantPre := false
				}
			return false
			}
		PreciseSleep(h1 * 1000)
		MouseMove, % sx + 1, % sy, 0
		SwPreNudge := 1
		SwPreNudgeAt := SwNow()
		PreciseSleep(h2 * 1000)
		nomA := (h1 + h2) * 1000
		}
	else
		{
		if (!SwPreNudge)
			{
			rem := SwPreAt + h1 - SwNow()
			if (rem > SwHyb and !atomic)
				{
				CoordMode, Mouse, Client
				if (!SwWantK)
					{
					SwWantK := k
					SwWantT := now
					SwWantNom := (rem + h2) * 1000
					SwWantPre := true
					SwWantSx := sx
					SwWantSy := sy
					SwWantCx := cx
					SwWantCy := cy
					SwWantStrk := 0
					}
				return false
				}
			if (rem > 0)
				{
				PreciseSleep(rem * 1000)
				nomA := nomA + rem * 1000
				}
			MouseMove, % sx + 1, % sy, 0
			SwPreNudge := 1
			SwPreNudgeAt := SwNow()
			}
		rem := SwPreNudgeAt + h2 - SwNow()
		if (rem > SwHyb and !atomic)
			{
			CoordMode, Mouse, Client
			if (!SwWantK)
				{
				SwWantK := k
				SwWantT := now
				SwWantNom := rem * 1000
				SwWantPre := true
				SwWantSx := sx
				SwWantSy := sy
				SwWantCx := cx
				SwWantCy := cy
				SwWantStrk := 0
				}
			return false
			}
		if (rem > 0)
			{
			PreciseSleep(rem * 1000)
			nomA := nomA + rem * 1000
			}
		}
	MouseGetPos, mx, my
	CoordMode, Mouse, Client
	if (Abs(mx - sx) > 8 or Abs(my - sy) > 8)
		{
		SwWantK := 0
		SwLockN++
		SwLockFail := true
		SwStop := true
		SwStopWhy := "cursor locked"
		SwLog("stop: cursor locked (" . mx . "," . my . " vs " . sx . "," . sy . ")")
		return false
		}
	pr := SwPressN ? 120 : 90
	SwPressNom := (wasWant ? SwWantNom : nomA) + pr
	SwPressDecT := wasWant ? SwWantT : now
	SwPressPre := wasWant ? SwWantPre : pre
	SwWantK := 0
	SwPreK := 0
	SwDwell := false
	SwPressLit := SwLit
	SwPressCx := cx
	SwPressCy := cy
	SwPressSx := sx
	SwPressSy := sy
	SwPressMs := pr
	SendInput {lbutton down}
	DllCall("QueryPerformanceCounter", "Int64*", SwPressQ)
	SwPressK := k
	SwLastStep := SwNow()
	if (atomic)
		{
		PreciseSleep(pr)
		SwPressEnd()
		}
	return true
}

SwPressTick() {
	global SwPressK, SwPressQ, SwPressMs, QpcFreq, SwHyb
	if (!SwPressK)
		return
	if (GetKeyState("LButton"))
		{
		DllCall("QueryPerformanceCounter", "Int64*", q)
		rem := SwPressMs - (q - SwPressQ) * 1000.0 / QpcFreq
		if (rem > 20)
			return
		if (rem > 0)
			PreciseSleep(rem)
		SendInput {lbutton up}
		}
	SwPressDone()
}

SwPressEnd() {
	global SwPressK
	if (!SwPressK)
		return
	if (GetKeyState("LButton"))
		SendInput {lbutton up}
	SwPressDone()
}

SwPressDone() {
	global SwPressK, SwPressDecT, SwPressNom, SwPressCx, SwPressCy, SwPressPre, SwPressSx, SwPressSy, SwPressN, SwRetry, SwClicks, SwClickAt, SwClickLit, SwClickTook, SwClickStall, SwPress0At, SwLastClick, SwLastStep
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwPreNudgeAt, SwDwell, SwDwellPN, PrecisionUpAt, MacroRunning, ControlMode, SwPressLit, SwClickSlot
	k := SwPressK
	SwPressK := 0
	SwClickLit := SwPressLit
	SwClickSlot := k
	SwPreX := SwPressSx
	SwPreY := SwPressSy
	SwPreNudge := 1
	SwPreNudgeAt := SwNow()
	SwPreAt := SwPreNudgeAt
	SwPreK := k
	SwDwell := true
	SwDwellPN := 0
	DllCall("QueryPerformanceCounter", "Int64*", PrecisionUpAt)
	SwClickAt := SwNow()
	if (!SwPressN)
		SwPress0At := SwClickAt
	SwClickTook := SwClickAt - SwPressDecT
	SwClickStall := SwClickTook - SwPressNom / 1000.0
	if (SwClickStall < 0)
		SwClickStall := 0
	if (!SwRetry and !SwPressN)
		SwClicks++
	SwLastClick := SwClickAt
	SwLastStep := SwClickAt
	SwLog("click slot " . k . " at " . SwPressCx . "," . SwPressCy . " lit " . SwClickLit . " took " . Round(SwClickTook * 1000) . (SwPressPre ? " pre" : "") . (SwPressN ? " repress" : ""))
	if (!MacroRunning or ControlMode = "Manual")
		SwPreEnd("park")
}

SwDwellEnd() {
	global SwDwell, SwPreK, SwClickSlot
	SwDwell := false
	if (!SwPreK or SwPreK != SwClickSlot)
		return
	if (!SwPreNext())
		SwPreEnd("done")
}

SwPreNext() {
	global SwPreK, SwPreX, SwPreY, SwPreAt, SwPreNudge, SwFastClicks, MacroRunning, ControlMode, SwStop, SwK0, SwClickLit, SwOrder, SwSlotSt, SwClickSlot
	global SwFishX, SwSB, SwFrTop, FishBarTop, RobloxHwnd
	nk := 0
	if (MacroRunning and SwFastClicks and ControlMode != "Manual" and !SwStop and SwK0 >= 0 and SwClickLit < 11 and RobloxHwnd and WinActive("ahk_id " . RobloxHwnd))
		{
		i := SwClickLit - SwK0 + 2
		if (i >= 1 and i <= SwOrder.Length())
			{
			nk := SwOrder[i]
			if (nk = SwClickSlot or SwSlotSt[nk] != 2)
				nk := 0
			}
		}
	if (!nk)
		return false
	cx := Round(SwSlotX(nk))
	if (Abs(SwFishX - cx) < 20 * SwSB)
		cx := cx + ((SwFishX >= cx) ? -Round(22 * SwSB) : Round(22 * SwSB))
	cy := Round(FishBarTop) + SwFrTop + Round(44 * SwSB)
	VarSetCapacity(pt, 8, 0)
	NumPut(cx, pt, 0, "Int")
	NumPut(cy, pt, 4, "Int")
	DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &pt)
	SwPreX := NumGet(pt, 0, "Int")
	SwPreY := NumGet(pt, 4, "Int")
	CoordMode, Mouse, Screen
	MouseMove, %SwPreX%, %SwPreY%, 0
	CoordMode, Mouse, Client
	SwPreK := nk
	SwPreNudge := 0
	SwPreAt := SwNow()
	SwLog("prehover slot " . nk)
	return true
}

SwReactLearn() {
	global SwFrameT, SwClickAt, SwPress0At, SwPressN, SwReactEst
	lat := SwFrameT - SwClickAt
	if (SwPressN and lat < 0.10)
		lat := SwFrameT - SwPress0At
	SwReactEst := Max(lat, 0.8 * SwReactEst)
}

SwPreEnd(why) {
	global SwPreK, RobloxHwnd, SwParkX, SwParkY, SwDwell, SwPressK
	if (SwPressK)
		SwPressEnd()
	if (!SwPreK)
		return
	SwPreK := 0
	SwDwell := false
	if (RobloxHwnd)
		{
		SwParkSet()
		CoordMode, Mouse, Screen
		MouseMove, %SwParkX%, %SwParkY%, 0
		CoordMode, Mouse, Client
		}
	SwLog("prehover ended (" . why . ")")
}

SwParkSet() {
	global RobloxHwnd, LookDownX, LookDownY, SwParkAt, SwParkX, SwParkY, SwParkNudge
	VarSetCapacity(pt, 8, 0)
	NumPut(Round(LookDownX), pt, 0, "Int")
	NumPut(Round(LookDownY), pt, 4, "Int")
	DllCall("ClientToScreen", "Ptr", RobloxHwnd, "Ptr", &pt)
	SwParkX := NumGet(pt, 0, "Int")
	SwParkY := NumGet(pt, 4, "Int")
	SwParkAt := SwNow()
	SwParkNudge := 0
}

SwParkWait() {
	global SwParkAt, SwParkX, SwParkY, SwParkNudge
	el := SwNow() - SwParkAt
	if (el >= 0.07)
		{
		SwParkAt := 0
		return false
		}
	if (!SwParkNudge and el >= 0.04)
		{
		CoordMode, Mouse, Screen
		MouseMove, % SwParkX + 1, % SwParkY, 0
		CoordMode, Mouse, Client
		SwParkNudge := 1
		}
	return true
}

SwTplOk(k, z) {
	global SwTie, SwLastOnset, SwSlotFirst
	SwTplMask(k, m, kn)
	if (!IsObject(m))
		return 3
	s0 := SwTplScore(m, kn, z)
	s1 := SwTplScore(m, kn, Mod(z + 11, 12))
	s2 := SwTplScore(m, kn, Mod(z + 1, 12))
	SwLog("shape slot " . k . " " . SwZodiac(z) . " " . Round(s0, 3) . " prev " . Round(s1, 3) . " next " . Round(s2, 3))
	if (z < 11 and s2 >= 0.5 and s2 >= s0 + 0.15)
		return 0
	if (s0 < 0.05)
		return 3
	return 1
}

SwRecover(i, z) {
	global SwSlotSt, SwOrder, SwRecZ
	if (!SwTplSumFn() or z = SwRecZ)
		return false
	SwRecZ := z
	n := 0
	fk := 0
	fs := 0
	fo := 0
	Loop 12
		{
		kk := A_Index
		if (SwSlotSt[kk] >= 2 or SwSlotWhite(kk))
			continue
		SwTplMask(kk, m, kn)
		if (!IsObject(m))
			continue
		sc := SwTplScore(m, kn, z)
		ot := -9
		zz := z + 1
		while (zz < 12)
			{
			s := SwTplScore(m, kn, zz)
			if (s > ot)
				ot := s
			zz++
			}
		if (sc >= 0.35 and sc >= ot + 0.10)
			{
			n++
			fk := kk
			fs := sc
			fo := ot
			}
		}
	if (n != 1)
		return false
	SwSlotSt[fk] := 2
	SwOrder.InsertAt(i, fk)
	SwLog("recover slot " . fk . " for " . SwZodiac(z) . " (" . Round(fs, 3) . " vs " . Round(fo, 3) . ")")
	return true
}

SwTplBest2(k, z, ByRef tdZ, ByRef tdS) {
	tdZ := -1
	tdS := -9
	SwTplMask(k, m, kn)
	if (!IsObject(m))
		return -9
	sc := -9
	Loop % 12 - z
		{
		zz := z + A_Index - 1
		s := SwTplScore(m, kn, zz)
		if (zz = z)
			sc := s
		if (s > tdS)
			{
			tdS := s
			tdZ := zz
			}
		}
	return sc
}

SwTplBest(k, z) {
	SwTplMask(k, m, kn)
	if (!IsObject(m))
		return -9
	return SwTplScore(m, kn, z)
}

SwTplMask(k, ByRef m, ByRef kn) {
	global pCaptureBits, CaptureW, CaptureH, SwS, SwSB, SwFrTop, SwBarL, SwBarW, SwFishX, FishBarLeft, SwGrad, SwGradOk, SwGradDef, SwDarkR, SwDarkG, SwDarkB
	m := ""
	kn := ""
	cx := Round(SwSlotX(k)) - Round(FishBarLeft)
	sz := 64 * SwSB
	x0 := cx - sz / 2
	y0 := SwFrTop + 11 * SwSB
	cell := sz / 16
	L := SwBarL - Round(FishBarLeft)
	w := SwBarW
	c := L + w / 2.0
	fx := (SwFishX >= 0) ? SwFishX - Round(FishBarLeft) : -9999
	pG := SwGradOk ? &SwGrad : &SwGradDef
	mm := []
	kk := []
	Loop 256
		{
		mm.Push(0)
		kk.Push(0)
		}
	total := 0
	Loop 16
		{
		j := A_Index - 1
		Loop 16
			{
			i := A_Index - 1
			hit := 0
			kc := 0
			for a, oy in [0.25, 0.75]
				{
				y := Round(y0 + cell * (j + oy))
				if (y < 0 or y >= CaptureH)
					continue
				p := pCaptureBits + y * CaptureW * 4
				for b, ox in [0.25, 0.75]
					{
					x := Round(x0 + cell * (i + ox))
					if (x < 0 or x >= CaptureW)
						continue
					u := (x - L) / (w - 1.0)
					if (Abs(x - c) <= 30 * SwSB or Abs(x - fx) <= 10 * SwSB)
						continue
					if ((u < 0.03 and x >= L - 8 * SwSB) or (u > 0.97 and x <= L + w - 1 + 8 * SwSB))
						continue
					if (u >= 0.03 and u <= 0.97)
						{
						bin := Floor(u * 64)
						if (bin > 63)
							bin := 63
						eb := NumGet(pG + 0, bin * 3, "UChar")
						eg := NumGet(pG + 0, bin * 3 + 1, "UChar")
						er := NumGet(pG + 0, bin * 3 + 2, "UChar")
						}
					else
						{
						er := SwDarkR
						eg := SwDarkG
						eb := SwDarkB
						}
					px := NumGet(p + x * 4, 0, "UInt")
					db := Abs((px & 0xFF) - eb)
					dg := Abs(((px >> 8) & 0xFF) - eg)
					dr := Abs(((px >> 16) & 0xFF) - er)
					d := (db > dg) ? ((db > dr) ? db : dr) : ((dg > dr) ? dg : dr)
					kc++
					if (d >= 40)
						hit++
					}
				}
			if (kc >= 2)
				{
				mm[j * 16 + i + 1] := hit / kc
				kk[j * 16 + i + 1] := 1
				total++
				}
			}
		}
	if (total < 96)
		return
	m := mm
	kn := kk
}

SwTplScore(m, kn, z) {
	global SwTplF, SwTplFBuf
	if (!kn.HasKey("TpCnt"))
		SwTplPrep(m, kn)
	n := kn.TpCnt
	if (n < 16)
		return -9
	sa := kn.TpSumA
	saa := kn.TpSumAA
	best := -9
	if (kn.HasKey("TpPV"))
		{
		VarSetCapacity(sums, 216, 0)
		DllCall(SwTplSumFn(), "Ptr", kn.TpPV, "Ptr", kn.TpPO, "Int", n, "Ptr", &SwTplFBuf + z * 2048, "Ptr", &sums)
		Loop 9
			{
			o := (A_Index - 1) * 24
			sb := NumGet(sums, o, "Double")
			sbb := NumGet(sums, o + 8, "Double")
			sab := NumGet(sums, o + 16, "Double")
			num := sab - sa * sb / n
			den := (saa - sa * sa / n) * (sbb - sb * sb / n)
			if (den <= 0.000001)
				continue
			sc := num / Sqrt(den)
			if (sc > best)
				best := sc
			}
		return best
		}
	cv := kn.TpVals
	base := z * 256 + 1
	Loop 9
		{
		of := kn.TpOffs[A_Index]
		sb := 0
		sbb := 0
		sab := 0
		Loop % n
			{
			vb := SwTplF[base + of[A_Index]]
			va := cv[A_Index]
			sb := sb + vb
			sbb := sbb + vb * vb
			sab := sab + va * vb
			}
		num := sab - sa * sb / n
		den := (saa - sa * sa / n) * (sbb - sb * sb / n)
		if (den <= 0.000001)
			continue
		sc := num / Sqrt(den)
		if (sc > best)
			best := sc
		}
	return best
}

SwTplPrep(m, kn) {
	cv := []
	cj := []
	ci := []
	n := 0
	sa := 0
	saa := 0
	Loop 16
		{
		j := A_Index - 1
		Loop 16
			{
			i := A_Index - 1
			if (!kn[j * 16 + i + 1])
				continue
			va := m[j * 16 + i + 1]
			n++
			sa := sa + va
			saa := saa + va * va
			cv.Push(va)
			cj.Push(j)
			ci.Push(i)
			}
		}
	kn.TpCnt := n
	kn.TpSumA := sa
	kn.TpSumAA := saa
	if (SwTplSumFn())
		{
		kn.SetCapacity("TpBV", n * 8 + 8)
		kn.SetCapacity("TpBO", 9 * n * 4 + 8)
		pv := kn.GetAddress("TpBV")
		po := kn.GetAddress("TpBO")
		Loop % n
			NumPut(cv[A_Index], pv + (A_Index - 1) * 8, 0, "Double")
		q := 0
		Loop 3
			{
			dx := A_Index - 2
			Loop 3
				{
				dy := A_Index - 2
				Loop % n
					{
					NumPut(Mod(cj[A_Index] - dy + 16, 16) * 16 + Mod(ci[A_Index] - dx + 16, 16), po + q * 4, 0, "Int")
					q++
					}
				}
			}
		kn.TpPV := pv
		kn.TpPO := po
		return
		}
	of := []
	Loop 3
		{
		dx := A_Index - 2
		Loop 3
			{
			dy := A_Index - 2
			o := []
			Loop % n
				o.Push(Mod(cj[A_Index] - dy + 16, 16) * 16 + Mod(ci[A_Index] - dx + 16, 16))
			of.Push(o)
			}
		}
	kn.TpVals := cv
	kn.TpOffs := of
}

SwTplSumFn() {
	static pFn := "", Hex := "534C8B5424304531DB4183FB097D5B660F57C0660F57C9660F57D231C04439C07D2E48631A4883C204F2410F101CD9F20F1024C1F20F58C3660F28EBF20F59EBF20F58CDF20F59E3F20F58D4FFC0EBCDF2410F1102F2410F114A08F2410F1152104983C21841FFC3EB9F5BC3"
	if (pFn != "")
		return pFn
	pFn := 0
	if (A_PtrSize != 8)
		return 0
	n := StrLen(Hex) // 2
	p := DllCall("VirtualAlloc", "Ptr", 0, "Ptr", n, "UInt", 0x3000, "UInt", 0x04, "Ptr")
	if (!p)
		return 0
	Loop, %n%
		NumPut("0x" . SubStr(Hex, 2 * A_Index - 1, 2), p + 0, A_Index - 1, "UChar")
	if (!DllCall("VirtualProtect", "Ptr", p, "Ptr", n, "UInt", 0x20, "UIntP", oldProt))
		{
		DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
		return 0
		}
	tn := 20
	VarSetCapacity(tv, tn * 8, 0)
	VarSetCapacity(tofs, 9 * tn * 4, 0)
	VarSetCapacity(ttpl, 256 * 8, 0)
	VarSetCapacity(tout, 216, 0)
	Loop 256
		NumPut(Mod((A_Index - 1) * 13, 255) / 255.0, ttpl, (A_Index - 1) * 8, "Double")
	Loop % tn
		NumPut(Mod((A_Index - 1) * 7, 5) / 4.0, tv, (A_Index - 1) * 8, "Double")
	Loop % 9 * tn
		NumPut(Mod((A_Index - 1) * 37 + 11, 256), tofs, (A_Index - 1) * 4, "Int")
	DllCall(p, "Ptr", &tv, "Ptr", &tofs, "Int", tn, "Ptr", &ttpl, "Ptr", &tout)
	Loop 9
		{
		s := A_Index - 1
		sb := 0
		sbb := 0
		sab := 0
		Loop % tn
			{
			c := A_Index - 1
			vb := NumGet(ttpl, NumGet(tofs, (s * tn + c) * 4, "Int") * 8, "Double")
			va := NumGet(tv, c * 8, "Double")
			sb := sb + vb
			sbb := sbb + vb * vb
			sab := sab + va * vb
			}
		if (NumGet(tout, s * 24, "Double") != sb or NumGet(tout, s * 24 + 8, "Double") != sbb or NumGet(tout, s * 24 + 16, "Double") != sab)
			{
			DllCall("VirtualFree", "Ptr", p, "Ptr", 0, "UInt", 0x8000)
			return 0
			}
		}
	pFn := p
	return pFn
}

SwTip(now) {
	global SwTipT, SwPhase, SwLit, SwK0, SwOrder, SwClicks, SwStop, SwStopWhy, SwStarsValid, SwStarFound, SwFound, TooltipX, Tooltip13, MgInPlay
	if (now - SwTipT < 0.25)
		return
	SwTipT := now
	if (!MgInPlay)
		return
	if (!SwStarFound)
		txt := "Stellarwave: stars not found"
	else if (!SwPhase)
		txt := "Stellarwave: tracking"
	else if (SwStop)
		txt := "Stellarwave: stopped (" . SwStopWhy . ")"
	else
		txt := "Stellarwave: " . SwLit . "/12 lit, " . SwOrder.Length() . " signs seen, " . SwClicks . " clicked" . ((SwLit < 12) ? ", next " . SwZodiac(SwLit) : "")
	tooltip, %txt%, %TooltipX%, %Tooltip13%, 13
}

RodTol(v) {
	if v is not number
		return 20
	v := Round(v)
	if (v < 0)
		return 0
	if (v > 255)
		return 255
	return v
}

RodCap(o, k, other, t) {
	i := 1
	while (i <= other.n and i <= 9)
		{
		d := Abs(o.r[k] - other.r[i])
		dg := Abs(o.g[k] - other.g[i])
		db := Abs(o.b[k] - other.b[i])
		if (dg > d)
			d := dg
		if (db > d)
			d := db
		c := (d = 0) ? -1 : (d - 1) // 2
		if (c < t)
			t := c
		i++
		}
	return t
}

PcPrmAt(a, r, g, b, tol, mode) {
	NumPut(b, a + 0, 0, "Int")
	NumPut(g, a + 0, 4, "Int")
	NumPut(r, a + 0, 8, "Int")
	NumPut(tol, a + 0, 12, "Int")
	NumPut(mode, a + 0, 16, "Int")
	NumPut(0, a + 0, 20, "Int")
	NumPut(b, a + 0, 24, "Int")
	NumPut(g, a + 0, 28, "Int")
	NumPut(r, a + 0, 32, "Int")
	NumPut(tol, a + 0, 36, "Int")
	NumPut(mode, a + 0, 40, "Int")
	NumPut(1, a + 0, 44, "Int")
}

PcFindAt(p, n, stride, a) {
	if (n <= 0)
		return -1
	pFn := PcFindPixFn()
	if (pFn)
		return DllCall(pFn, "Ptr", p, "Int", n, "Int", stride, "Ptr", a, "Int")
	return PcFindPixAhk(p, n, stride, NumGet(a + 0, 0, "Int"), NumGet(a + 0, 4, "Int"), NumGet(a + 0, 8, "Int"), NumGet(a + 0, 12, "Int"), NumGet(a + 0, 16, "Int"), NumGet(a + 0, 20, "Int"))
}

TryRowRunsAt(p, a, gap, rr) {
	global CaptureW
	x := 0
	n := 0
	s0 := -1
	e0 := -1
	while (x < CaptureW and n < 40)
		{
		s := PcFindAt(p + x * 4, CaptureW - x, 4, a)
		if (s < 0)
			break
		s += x
		e := PcFindAt(p + (s + 1) * 4, CaptureW - s - 1, 4, a + 24)
		e := (e < 0) ? CaptureW - 1 : s + e
		n++
		if (s0 >= 0 and s - e0 - 1 <= gap)
			e0 := e
		else
			{
			if (s0 >= 0)
				rr.Push([s0, e0])
			s0 := s
			e0 := e
			}
		x := e + 1
		}
	if (s0 >= 0)
		rr.Push([s0, e0])
}

TryRunsMerge(rr, gap) {
	j := 2
	while (j <= rr.Length())
		{
		v := rr[j]
		k := j - 1
		while (k >= 1 and rr[k][1] > v[1])
			{
			rr[k + 1] := rr[k]
			k--
			}
		rr[k + 1] := v
		j++
		}
	out := []
	for i, v in rr
		{
		n := out.Length()
		if (n and v[1] - out[n][2] - 1 <= gap)
			{
			if (v[2] > out[n][2])
				out[n][2] := v[2]
			}
		else
			out.Push([v[1], v[2]])
		}
	if (rr.Length())
		rr.RemoveAt(1, rr.Length())
	for i, v in out
		rr.Push(v)
}

TryFishLineAt(c, k) {
	global pCaptureBits, CaptureW, CaptureH
	if (c < 0 or c >= CaptureW)
		return false
	n := 0
	for i, y in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		p := pCaptureBits + y * CaptureW * 4
		v := NumGet(p + c * 4, 0, "UInt")
		a := (c - k >= 0) ? NumGet(p + (c - k) * 4, 0, "UInt") : -1
		b := (c + k < CaptureW) ? NumGet(p + (c + k) * 4, 0, "UInt") : -1
		if (a < 0)
			a := b
		if (b < 0)
			b := a
		if (a < 0)
			continue
		d := 0
		for j, sh in [0, 8, 16]
			{
			e := Abs(((v >> sh) & 0xFF) - ((((a >> sh) & 0xFF) + ((b >> sh) & 0xFF)) / 2))
			if (e > d)
				d := e
			}
		if (d >= 8)
			n++
		}
	return (n >= 2)
}

TryTrackAtX(x) {
	global pCaptureBits, CaptureW, CaptureH, TryhardTrackColors, TryhardTrackTol
	if (x < 0 or x >= CaptureW)
		return false
	tkL := ColorListParse(TryhardTrackColors)
	tkT := RodTol(TryhardTrackTol)
	tkN := 0
	for tkI, tkY in [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
		{
		tkPx := NumGet(pCaptureBits + (tkY * CaptureW + x) * 4, 0, "UInt")
		tkB := tkPx & 0xFF
		tkG := (tkPx >> 8) & 0xFF
		tkR := (tkPx >> 16) & 0xFF
		if ((tkR + 16 >= tkB and tkR < 70 and tkB < 70 and (tkG < 40 or (tkG < 48 and tkR >= tkG))) or ColorListHitPx(tkL, tkPx, tkT))
			tkN++
		}
	return (tkN >= 2)
}


MiguBarScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global MiguBarScanned, MiguBarFound, MiguBarL, MiguBarW
	if (MiguBarScanned)
		return MiguBarFound
	MiguBarScanned := true
	MiguBarFound := false
	if (CaptureW < 40 or CaptureH < 6)
		return false
	qRows := [Floor(CaptureH * 0.30), Floor(CaptureH * 0.50), Floor(CaptureH * 0.70)]
	qTrk := 0
	qOff := qRows[2] * CaptureW * 4
	qX := 0
	while (qX < CaptureW)
		{
		qP := NumGet(pCaptureBits + 0, qOff + (qX*4), "UInt")
		qB := qP & 0xFF
		qG := (qP >> 8) & 0xFF
		qR := (qP >> 16) & 0xFF
		if (qR > 150 and qG < 110 and (qR - qG) > 90 and (qR - qB) > 55)
			qTrk++
		qX++
		}
	if (qTrk < CaptureW * 0.25)
		return false
	VarSetCapacity(qHits, CaptureW, 0)
	for qI, qY in qRows
		{
		qOff := qY * CaptureW * 4
		qX := 0
		while (qX < CaptureW)
			{
			qP := NumGet(pCaptureBits + 0, qOff + (qX*4), "UInt")
			qB := qP & 0xFF
			qG := (qP >> 8) & 0xFF
			qR := (qP >> 16) & 0xFF
			if (qR > 190 and qG >= 140 and qG <= 245 and qB >= 90 and qB <= 215 and (qR - qB) > 40)
				NumPut(NumGet(qHits, qX, "UChar") + 1, qHits, qX, "UChar")
			qX++
			}
		}
	qGap := Round(CaptureW * 0.035)
	if (qGap < 12)
		qGap := 12
	qMinW := Round(CaptureW * 0.05)
	if (qMinW < 24)
		qMinW := 24
	qBestL := -1
	qBestLen := 0
	qRunS := -1
	qLast := -1
	qX := 0
	while (qX <= CaptureW)
		{
		qOn := false
		if (qX < CaptureW)
			qOn := (NumGet(qHits, qX, "UChar") >= 2)
		if (qOn)
			{
			if (qRunS < 0)
				qRunS := qX
			qLast := qX
			}
		else if (qRunS >= 0 and ((qX - qLast) > qGap or qX = CaptureW))
			{
			if ((qLast - qRunS + 1) > qBestLen)
				{
				qBestLen := qLast - qRunS + 1
				qBestL := qRunS
				}
			qRunS := -1
			}
		qX++
		}
	if (qBestL < 0 or qBestLen < qMinW or qBestLen > CaptureW * 0.85)
		return false
	MiguBarL := FishBarLeft + qBestL
	MiguBarW := qBestLen
	MiguBarFound := true
	return true
}

MiguScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft, FishColor, FishBarColorTolerance
	global MiguFishX, MiguLastX, MiguScanned, MiguFound
	if (MiguScanned)
		return MiguFound
	MiguScanned := true
	MiguFound := false
	MiguFishX := -1
	if (CaptureW < 40 or CaptureH < 6)
		return false

	gkRows := [Floor(CaptureH * 0.30), Floor(CaptureH * 0.55), Floor(CaptureH * 0.85)]
	VarSetCapacity(gkBuf, CaptureW, 0)
	for gkI, gkY in gkRows
		{
		gkOff := gkY * CaptureW * 4
		gkX := 0
		while (gkX < CaptureW)
			{
			gkP := NumGet(pCaptureBits + 0, gkOff + (gkX*4), "UInt")
			if (((gkP >> 16) & 0xFF) < 110 and ((gkP >> 8) & 0xFF) < 35 and (gkP & 0xFF) < 40)
				NumPut(1, gkBuf, gkX, "UChar")
			gkX++
			}
		}
	gkMinW := Round(CaptureW * 0.005)
	if (gkMinW < 3)
		gkMinW := 3
	gkMaxW := Round(CaptureW * 0.034)
	if (gkMaxW < 12)
		gkMaxW := 12
	gkGap := Round(CaptureW * 0.006)
	if (gkGap < 3)
		gkGap := 3
	gkPad := Round(CaptureW * 0.004)
	if (gkPad < 2)
		gkPad := 2
	VarSetCapacity(gkMask, CaptureW, 0)
	gkX := 0
	while (gkX < CaptureW)
		{
		if (!NumGet(gkBuf, gkX, "UChar"))
			{
			gkX++
			continue
			}
		gkA := gkX
		gkLast := gkX
		while (gkX < CaptureW and (NumGet(gkBuf, gkX, "UChar") or (gkX - gkLast) <= gkGap))
			{
			if (NumGet(gkBuf, gkX, "UChar"))
				gkLast := gkX
			gkX++
			}
		gkW := gkLast - gkA + 1
		if (gkW < gkMinW or gkW > gkMaxW)
			continue
		gkM := gkA - gkPad
		if (gkM < 0)
			gkM := 0
		while (gkM <= gkLast + gkPad and gkM < CaptureW)
			{
			NumPut(1, gkMask, gkM, "UChar")
			gkM++
			}
		}

	gkList := ColorListParse(FishColor)
	if (gkList.n < 1)
		return false
	gkTol := FishBarColorTolerance
	if (gkTol < 6)
		gkTol := 6
	gkMinR := 255
	gkMinG := 255
	gkI := 1
	while (gkI <= gkList.n)
		{
		if (gkList.r[gkI] < gkMinR)
			gkMinR := gkList.r[gkI]
		if (gkList.g[gkI] < gkMinG)
			gkMinG := gkList.g[gkI]
		gkI++
		}
	gkMinR := gkMinR - gkTol
	gkMinG := gkMinG - gkTol
	gkFRows := []
	Loop, 5
		{
		gkY := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (gkY >= CaptureH)
			gkY := CaptureH - 1
		gkFRows.Push(gkY)
		}
	gkFW := Round(CaptureW * 0.03)
	if (gkFW < 8)
		gkFW := 8
	gkCandX := []
	gkCandV := []
	for gkPass, gkRi in [3, 2, 4]
		{
		gkOff := gkFRows[gkRi] * CaptureW * 4
		gkS := -1
		gkX := 0
		while (gkX <= CaptureW)
			{
			gkHit := false
			if (gkX < CaptureW and !NumGet(gkMask, gkX, "UChar"))
				{
				gkP := NumGet(pCaptureBits + 0, gkOff + (gkX*4), "UInt")
				if (((gkP >> 16) & 0xFF) >= gkMinR and ((gkP >> 8) & 0xFF) >= gkMinG)
					gkHit := ColorListHitPx(gkList, gkP, gkTol)
				}
			if (gkHit)
				{
				if (gkS < 0)
					gkS := gkX
				}
			else if (gkS >= 0)
				{
				gkRw := gkX - gkS
				if (gkRw >= 2 and gkRw <= gkFW)
					{
					gkCx := gkS + (gkRw // 2)
					gkV := 0
					for gkI, gkY in gkFRows
						{
						if (MiguFishAt(gkCx, gkY, gkList, gkTol, &gkMask))
							gkV++
						}
					if (gkV >= 4)
						{
						gkCandX.Push(gkCx)
						gkCandV.Push(gkV)
						}
					}
				gkS := -1
				}
			gkX++
			}
		if (gkCandX.MaxIndex())
			break
		}
	if (!gkCandX.MaxIndex())
		return false
	gkBestV := 0
	for gkI, gkV in gkCandV
		{
		if (gkV > gkBestV)
			gkBestV := gkV
		}
	gkBestX := -1
	gkNear := 999999
	for gkI, gkCx in gkCandX
		{
		if (gkCandV[gkI] < gkBestV)
			continue
		if (MiguLastX >= 0)
			{
			gkD := Abs((FishBarLeft + gkCx) - MiguLastX)
			if (gkD < gkNear and gkD <= CaptureW * 0.25)
				{
				gkNear := gkD
				gkBestX := gkCx
				}
			}
		}
	if (gkBestX < 0)
		{
		for gkI, gkCx in gkCandX
			{
			if (gkCandV[gkI] >= gkBestV and (gkBestX < 0 or gkCx < gkBestX))
				gkBestX := gkCx
			}
		}
	MiguFishX := FishBarLeft + gkBestX
	MiguLastX := MiguFishX
	MiguFound := true
	return true
}

MiguFishAt(fx, fy, fList, fTol, pMask) {
	global pCaptureBits, CaptureW, CaptureH
	if (fy < 0 or fy >= CaptureH)
		return false
	fOff := fy * CaptureW * 4
	fI := fx - 5
	if (fI < 0)
		fI := 0
	fE := fx + 5
	if (fE > CaptureW - 1)
		fE := CaptureW - 1
	while (fI <= fE)
		{
		if (!NumGet(pMask + 0, fI, "UChar") and ColorListHitPx(fList, NumGet(pCaptureBits + 0, fOff + (fI*4), "UInt"), fTol))
			return true
		fI++
		}
	return false
}

CastboundScan() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global CastBarL, CastBarW, CastFishX, CastScanned, CastFound
	global CastPrevL, CastPrevW, CastPrevF, CastSameN, CastSameT, CastStatic, QpcFreq
	global CastboundBarColors, CastboundFishColors, CastboundTrackColors
	if ((CastboundBarColors != "" or CastboundFishColors != "" or CastboundTrackColors != "")
		and CastboundXActive())
		return CastboundScanX()
	if (CastScanned)
		return CastFound
	CastScanned := true
	CastFound := false
	CastBarL := -1
	CastBarW := 0
	CastFishX := -1
	if (CaptureW < 80 or CaptureH < 6)
		return false

	row := CaptureH // 2
	rowOffset := row * CaptureW * 4

	; --- is the minigame even on screen? ----------------------------------------------------
	nTrk := 0
	trkFirst := -1
	trkLast := -1
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		tb := px & 0xFF
		tg := (px >> 8) & 0xFF
		tr := (px >> 16) & 0xFF
		tsum := tb + tg + tr
		if ((tb - tg) > 20 and (tr - tg) > 5 and tsum >= 180 and tsum <= 340)
			{
			nTrk++
			if (trkFirst < 0)
				trkFirst := x
			trkLast := x
			}
		x++
		}
	if (nTrk < CaptureW * 0.10)
		return false
	if ((trkLast - trkFirst + 1) < CaptureW * 0.45)
		{
		return false
		}

	cbY1 := CaptureH // 3
	cbY2 := CaptureH // 2
	cbY3 := (CaptureH * 2) // 3
	cbGapMax := Round(CaptureW * 0.035)
	if (cbGapMax < 30)
		cbGapMax := 30
	bestL := -1
	bestLen := 0
	runS := -1
	runE := -1
	gap := 0
	cbX := 0
	while (cbX < CaptureW)
		{
		cbHits := 0
		for cbK, cbYY in [cbY1, cbY2, cbY3]
			{
			px := NumGet(pCaptureBits + 0, (cbYY*CaptureW*4) + (cbX*4), "UInt")
			cbB := px & 0xFF
			cbG := (px >> 8) & 0xFF
			cbR := (px >> 16) & 0xFF
			cbSum := cbB + cbG + cbR
			cbIsTrk := ((cbB - cbG) > 20 and (cbR - cbG) > 5 and cbSum >= 180 and cbSum <= 340)
			cbIsSw := (cbG < 90 and cbB > 130 and (cbB - cbG) > 80 and cbR < 160)
			if (!cbIsTrk and !cbIsSw and cbSum >= 110)
				cbHits++
			}
		if (cbHits >= 2)
			{
			if (runS < 0)
				runS := cbX
			runE := cbX
			gap := 0
			}
		else if (runS >= 0)
			{
			gap++
			if (gap > cbGapMax)
				{
				if (runE - runS + 1 > bestLen)
					{
					bestLen := runE - runS + 1
					bestL := runS
					}
				runS := -1
				gap := 0
				}
			}
		cbX++
		}
	if (runS >= 0 and (runE - runS + 1) > bestLen)
		{
		bestLen := runE - runS + 1
		bestL := runS
		}
	if (bestL >= 0 and bestLen >= 24 and bestLen <= CaptureW * 0.85)
		{
		CastBarL := FishBarLeft + bestL
		CastBarW := bestLen
		}

	; --- fallback: the gap the bar leaves in the purple track --------------------------------
	if (CastBarW <= 0)
		{
		tGap := Round(CaptureW * 0.02)
		if (tGap < 10)
			tGap := 10
		nTrk := 0
		tBest := -1
		tLen := 0
		tRun := -1
		tEnd := -1
		tG := 0
		x := 0
		while (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
			bb := px & 0xFF
			gg := (px >> 8) & 0xFF
			rr := (px >> 16) & 0xFF
			sum := bb + gg + rr
			isTrk := ((bb - gg) > 20 and (rr - gg) > 5 and sum >= 180 and sum <= 340)
			if (isTrk)
				{
				nTrk++
				if (tRun >= 0)
					{
					tG++
					if (tG > tGap)
						{
						if (tEnd - tRun + 1 > tLen)
							{
							tLen := tEnd - tRun + 1
							tBest := tRun
							}
						tRun := -1
						tG := 0
						}
					}
				}
			else
				{
				if (tRun < 0)
					tRun := x
				tEnd := x
				tG := 0
				}
			x++
			}
		if (tRun >= 0 and (tEnd - tRun + 1) > tLen)
			{
			tLen := tEnd - tRun + 1
			tBest := tRun
			}
		if (nTrk >= CaptureW * 0.25 and tBest >= 0 and tLen >= CaptureW * 0.05 and tLen <= CaptureW * 0.9)
			{
			CastBarL := FishBarLeft + tBest
			CastBarW := tLen
			}
		}

	; --- the sword marker: deep violet, almost no green --------------------------------------
	y1 := CaptureH // 6
	y2 := CaptureH // 2
	y3 := (CaptureH * 5) // 6
	sBest := -1
	sLen := 0
	sRun := -1
	sPrev := -1
	sGap := 0
	x := 0
	while (x < CaptureW)
		{
		hits := 0
		for i, yy in [y1, y2, y3]
			{
			px := NumGet(pCaptureBits + 0, (yy*CaptureW*4) + (x*4), "UInt")
			bb := px & 0xFF
			gg := (px >> 8) & 0xFF
			rr := (px >> 16) & 0xFF
			if (gg < 90 and bb > 130 and (bb - gg) > 80 and rr < 160)
				hits++
			}
		if (hits >= 2)
			{
			if (sRun < 0)
				sRun := x
			sPrev := x
			sGap := 0
			}
		else if (sRun >= 0)
			{
			sGap++
			if (sGap > 6)
				{
				if ((sPrev - sRun + 1) > sLen)
					{
					sLen := sPrev - sRun + 1
					sBest := (sRun + sPrev) // 2
					}
				sRun := -1
				sGap := 0
				}
			}
		x++
		}
	if (sRun >= 0 and (sPrev - sRun + 1) > sLen)
		{
		sLen := sPrev - sRun + 1
		sBest := (sRun + sPrev) // 2
		}
	if (sBest >= 0 and sLen >= 6)
		CastFishX := FishBarLeft + sBest

	DllCall("QueryPerformanceCounter", "Int64*", csNow)
	if (CastBarW > 0 and CastBarL = CastPrevL and CastBarW = CastPrevW and CastFishX = CastPrevF)
		{
		CastSameN := CastSameN + 1
		if (!CastSameT)
			CastSameT := csNow
		}
	else
		{
		CastSameN := 0
		CastSameT := 0
		}
	CastPrevL := CastBarL
	CastPrevW := CastBarW
	CastPrevF := CastFishX
	CastStatic := (CastSameT and ((csNow - CastSameT) / QpcFreq) >= 0.25)

	CastFound := (CastBarW > 0 and CastFishX >= 0)
	return CastFound
}

CastboundScanX() {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	global CastBarL, CastBarW, CastFishX, CastScanned, CastFound
	global CastPrevL, CastPrevW, CastPrevF, CastSameN, CastSameT, CastStatic, QpcFreq
	global CastboundBarColors, CastboundBarTol, CastboundFishColors, CastboundFishTol, CastboundTrackColors, CastboundTrackTol
	global CbxKey, CbxR, CbxG, CbxB
	cxKey := CastboundBarColors . "|" . CastboundBarTol . "|" . CastboundFishColors . "|" . CastboundFishTol . "|" . CastboundTrackColors . "|" . CastboundTrackTol
	if (cxKey != CbxKey)
		{
		CbxKey := cxKey
		RodLut(CbxR, CbxG, CbxB, CastboundBarColors, CastboundBarTol, CastboundSwordX(), CastboundFishTol, CastboundTrackColors, CastboundTrackTol)
		}
	if (CastScanned)
		return CastFound
	CastScanned := true
	CastFound := false
	CastBarL := -1
	CastBarW := 0
	CastFishX := -1
	if (CaptureW < 80 or CaptureH < 6)
		return false

	row := CaptureH // 2
	rowOffset := row * CaptureW * 4

	; --- is the minigame even on screen? ----------------------------------------------------
	nTrk := 0
	trkFirst := -1
	trkLast := -1
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
		tb := px & 0xFF
		tg := (px >> 8) & 0xFF
		tr := (px >> 16) & 0xFF
		tsum := tb + tg + tr
		cxH := CbxR[tr] & CbxG[tg] & CbxB[tb]
		if (((tb - tg) > 20 and (tr - tg) > 5 and tsum >= 180 and tsum <= 340) or (cxH & 0x7FC0000))
			{
			nTrk++
			if (trkFirst < 0)
				trkFirst := x
			trkLast := x
			}
		x++
		}
	if (nTrk < CaptureW * 0.10)
		return false
	if ((trkLast - trkFirst + 1) < CaptureW * 0.45)
		return false

	cbY1 := CaptureH // 3
	cbY2 := CaptureH // 2
	cbY3 := (CaptureH * 2) // 3
	cbGapMax := Round(CaptureW * 0.035)
	if (cbGapMax < 30)
		cbGapMax := 30
	bestL := -1
	bestLen := 0
	runS := -1
	runE := -1
	gap := 0
	cbX := 0
	while (cbX < CaptureW)
		{
		cbHits := 0
		for cbK, cbYY in [cbY1, cbY2, cbY3]
			{
			px := NumGet(pCaptureBits + 0, (cbYY*CaptureW*4) + (cbX*4), "UInt")
			cbB := px & 0xFF
			cbG := (px >> 8) & 0xFF
			cbR := (px >> 16) & 0xFF
			cbSum := cbB + cbG + cbR
			cxH := CbxR[cbR] & CbxG[cbG] & CbxB[cbB]
			cbIsTrk := (((cbB - cbG) > 20 and (cbR - cbG) > 5 and cbSum >= 180 and cbSum <= 340) or (cxH & 0x7FC0000))
			cbIsSw := ((cbG < 90 and cbB > 130 and (cbB - cbG) > 80 and cbR < 160) or (cxH & 0x3FE00))
			if (!cbIsTrk and !cbIsSw and (cbSum >= 110 or (cxH & 0x1FF)))
				cbHits++
			}
		if (cbHits >= 2)
			{
			if (runS < 0)
				runS := cbX
			runE := cbX
			gap := 0
			}
		else if (runS >= 0)
			{
			gap++
			if (gap > cbGapMax)
				{
				if (runE - runS + 1 > bestLen)
					{
					bestLen := runE - runS + 1
					bestL := runS
					}
				runS := -1
				gap := 0
				}
			}
		cbX++
		}
	if (runS >= 0 and (runE - runS + 1) > bestLen)
		{
		bestLen := runE - runS + 1
		bestL := runS
		}
	if (bestL >= 0 and bestLen >= 24 and bestLen <= CaptureW * 0.85)
		{
		CastBarL := FishBarLeft + bestL
		CastBarW := bestLen
		}

	; --- fallback: the gap the bar leaves in the purple track --------------------------------
	if (CastBarW <= 0)
		{
		tGap := Round(CaptureW * 0.02)
		if (tGap < 10)
			tGap := 10
		nTrk := 0
		tBest := -1
		tLen := 0
		tRun := -1
		tEnd := -1
		tG := 0
		x := 0
		while (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
			bb := px & 0xFF
			gg := (px >> 8) & 0xFF
			rr := (px >> 16) & 0xFF
			sum := bb + gg + rr
			cxH := CbxR[rr] & CbxG[gg] & CbxB[bb]
			isTrk := (((bb - gg) > 20 and (rr - gg) > 5 and sum >= 180 and sum <= 340) or (cxH & 0x7FC0000))
			if (isTrk)
				{
				nTrk++
				if (tRun >= 0)
					{
					tG++
					if (tG > tGap)
						{
						if (tEnd - tRun + 1 > tLen)
							{
							tLen := tEnd - tRun + 1
							tBest := tRun
							}
						tRun := -1
						tG := 0
						}
					}
				}
			else
				{
				if (tRun < 0)
					tRun := x
				tEnd := x
				tG := 0
				}
			x++
			}
		if (tRun >= 0 and (tEnd - tRun + 1) > tLen)
			{
			tLen := tEnd - tRun + 1
			tBest := tRun
			}
		if (nTrk >= CaptureW * 0.25 and tBest >= 0 and tLen >= CaptureW * 0.05 and tLen <= CaptureW * 0.9)
			{
			CastBarL := FishBarLeft + tBest
			CastBarW := tLen
			}
		}

	; --- the sword marker: deep violet, almost no green --------------------------------------
	y1 := CaptureH // 6
	y2 := CaptureH // 2
	y3 := (CaptureH * 5) // 6
	sBest := -1
	sLen := 0
	sRun := -1
	sPrev := -1
	sGap := 0
	x := 0
	while (x < CaptureW)
		{
		hits := 0
		for i, yy in [y1, y2, y3]
			{
			px := NumGet(pCaptureBits + 0, (yy*CaptureW*4) + (x*4), "UInt")
			bb := px & 0xFF
			gg := (px >> 8) & 0xFF
			rr := (px >> 16) & 0xFF
			cxH := CbxR[rr] & CbxG[gg] & CbxB[bb]
			if ((cxH & 0x3FE00) or (gg < 90 and bb > 130 and (bb - gg) > 80 and rr < 160))
				hits++
			}
		if (hits >= 2)
			{
			if (sRun < 0)
				sRun := x
			sPrev := x
			sGap := 0
			}
		else if (sRun >= 0)
			{
			sGap++
			if (sGap > 6)
				{
				if ((sPrev - sRun + 1) > sLen)
					{
					sLen := sPrev - sRun + 1
					sBest := (sRun + sPrev) // 2
					}
				sRun := -1
				sGap := 0
				}
			}
		x++
		}
	if (sRun >= 0 and (sPrev - sRun + 1) > sLen)
		{
		sLen := sPrev - sRun + 1
		sBest := (sRun + sPrev) // 2
		}
	if (sBest >= 0 and sLen >= 6)
		CastFishX := FishBarLeft + sBest

	DllCall("QueryPerformanceCounter", "Int64*", csNow)
	if (CastBarW > 0 and CastBarL = CastPrevL and CastBarW = CastPrevW and CastFishX = CastPrevF)
		{
		CastSameN := CastSameN + 1
		if (!CastSameT)
			CastSameT := csNow
		}
	else
		{
		CastSameN := 0
		CastSameT := 0
		}
	CastPrevL := CastBarL
	CastPrevW := CastBarW
	CastPrevF := CastFishX
	CastStatic := (CastSameT and ((csNow - CastSameT) / QpcFreq) >= 0.25)

	CastFound := (CastBarW > 0 and CastFishX >= 0)
	return CastFound
}

CastboundXActive() {
	global CastboundBarColors, CastboundBarTol, CastboundFishColors, CastboundFishTol, CastboundTrackColors, CastboundTrackTol
	static key := "", act := false
	k := CastboundBarColors . "|" . CastboundBarTol . "|" . CastboundFishColors . "|" . CastboundFishTol . "|" . CastboundTrackColors . "|" . CastboundTrackTol
	if (k == key)
		return act
	key := k
	act := false
	for li, lst in [[ColorListParse(CastboundBarColors), RodTol(CastboundBarTol), 1], [ColorListParse(CastboundSwordX()), RodTol(CastboundFishTol), 2], [ColorListParse(CastboundTrackColors), RodTol(CastboundTrackTol), 3]]
		{
		o := lst[1]
		t := lst[2]
		i := 1
		while (i <= o.n and i <= 9)
			{
			r0 := (o.r[i] - t < 0) ? 0 : o.r[i] - t
			g0 := (o.g[i] - t < 0) ? 0 : o.g[i] - t
			b0 := (o.b[i] - t < 0) ? 0 : o.b[i] - t
			r1 := (o.r[i] + t > 255) ? 255 : o.r[i] + t
			g1 := (o.g[i] + t > 255) ? 255 : o.g[i] + t
			b1 := (o.b[i] + t > 255) ? 255 : o.b[i] + t
			if (lst[3] = 1)
				red := (r0 + g0 + b0 >= 110)
			else if (lst[3] = 2)
				red := (g1 < 90 and b0 > 130 and b0 - g1 > 80 and r1 < 160)
			else
				red := (b0 - g1 > 20 and r0 - g1 > 5 and r0 + g0 + b0 >= 180 and r1 + g1 + b1 <= 340)
			if (!red)
				{
				act := true
				return act
				}
			i++
			}
		}
	return act
}

CastboundSwordX() {
	global CastboundFishColors
	static inp := "", outp := ""
	if (CastboundFishColors == inp)
		return outp
	inp := CastboundFishColors
	outp := ""
	Loop, Parse, inp, `,;| , %A_Space%%A_Tab%
		{
		v := ColNorm(A_LoopField)
		if (v < 0 or v = 0x5522A3)
			continue
		outp .= (outp = "" ? "" : ", ") . Format("0x{:06X}", v)
		}
	return outp
}

RodLut(ByRef lr, ByRef lg, ByRef lb, bar, barTol, fish, fishTol, trk, trkTol) {
	lr := []
	lg := []
	lb := []
	v := 0
	while (v < 256)
		{
		lr[v] := 0
		lg[v] := 0
		lb[v] := 0
		v++
		}
	oB := ColorListParse(bar)
	oF := ColorListParse(fish)
	oT := ColorListParse(trk)
	for li, lst in [[oB, RodTol(barTol), 0, oF, oT], [oF, RodTol(fishTol), 9, oT, oT], [oT, RodTol(trkTol), 18, oF, oF]]
		{
		o := lst[1]
		sh := lst[3]
		k := 1
		while (k <= o.n and k <= 9)
			{
			t := RodCap(o, k, lst[5], RodCap(o, k, lst[4], lst[2]))
			bit := 1 << (sh + k - 1)
			v := 0
			while (v < 256)
				{
				if (Abs(v - o.r[k]) <= t)
					lr[v] := lr[v] | bit
				if (Abs(v - o.g[k]) <= t)
					lg[v] := lg[v] | bit
				if (Abs(v - o.b[k]) <= t)
					lb[v] := lb[v] | bit
				v++
				}
			k++
			}
		}
}


BarLiveOk(px, po, tol, prev) {
	if (po < 0)
		return prev
	if (Abs(((px >> 16) & 0xFF) - ((po >> 16) & 0xFF)) <= tol and Abs(((px >> 8) & 0xFF) - ((po >> 8) & 0xFF)) <= tol and Abs((px & 0xFF) - (po & 0xFF)) <= tol)
		return -1
	return px
}

BarOneColor(px) {
	o := {n: 1, r: [(px >> 16) & 0xFF], g: [(px >> 8) & 0xFF], b: [px & 0xFF]}
	return o
}

BarPixAt(x, y) {
	global pCaptureBits, CaptureW, CaptureH
	if (x < 0 or x >= CaptureW or y < 0 or y >= CaptureH)
		return -1
	return NumGet(pCaptureBits + 0, (y*CaptureW*4) + (x*4), "UInt") & 0xFFFFFF
}

BarByTrackContrast(row, ByRef bl, ByRef bw) {
	global CaptureH, FishBarLeft
	bl := -1
	bw := 0
	if (!TrackRunAt(row, s0, e0))
		return false
	w0 := e0 - s0 + 1
	slack := Round(w0 * 0.06)
	if (slack < 6)
		slack := 6
	dy := Round(CaptureH * 0.15)
	if (dy < 2)
		dy := 2
	for i, sgn in [-1, 1]
		{
		ry := row + (sgn * dy)
		if (ry < 1)
			ry := 1
		if (ry > CaptureH - 2)
			ry := CaptureH - 2
		if (ry = row)
			continue
		if (!TrackRunAt(ry, s1, e1) or Abs(s1 - s0) > slack or Abs(e1 - e0) > slack)
			return false
		}
	bl := FishBarLeft + s0
	bw := w0
	return true
}

TrackRunAt(row, ByRef rs, ByRef re) {
	global pCaptureBits, CaptureW, CaptureH
	rs := -1
	re := -1
	if (row < 0 or row >= CaptureH or CaptureW < 40)
		return false
	rowOff := row * CaptureW * 4
	VarSetCapacity(tcHist, 64 * 4, 0)
	x := 0
	while (x < CaptureW)
		{
		px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
		v := ((((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3) // 4)
		NumPut(NumGet(tcHist, v*4, "UInt") + 1, tcHist, v*4, "UInt")
		x++
		}
	half := CaptureW // 2
	acc := 0
	med := 0
	b := 0
	while (b < 64)
		{
		acc += NumGet(tcHist, b*4, "UInt")
		if (acc >= half)
			{
			med := (b * 4) + 2
			break
			}
		b++
		}
	thr := med * 2
	if (thr < med + 15)
		thr := med + 15
	bestLen := 0
	bestS := -1
	runS := -1
	runE := -1
	x := 0
	while (x <= CaptureW)
		{
		on := false
		if (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOff + (x*4), "UInt")
			on := ((((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3) > thr)
			}
		if (on)
			{
			if (runS < 0)
				runS := x
			runE := x
			}
		else if (runS >= 0 and ((x - runE) > 20 or x = CaptureW))
			{
			if ((runE - runS + 1) > bestLen)
				{
				bestLen := runE - runS + 1
				bestS := runS
				}
			runS := -1
			}
		x++
		}
	if (bestS < 0 or bestLen < 40)
		return false
	rs := bestS
	re := bestS + bestLen - 1
	return true
}

BarEndInside(row, x, dir) {
	global pCaptureBits, CaptureW, CaptureH
	if (row < 0 or row >= CaptureH)
		return false
	xo := x + (dir * 10)
	xi := x - (dir * 18)
	if (xo < 0 or xo >= CaptureW or xi < 0 or xi >= CaptureW)
		return false
	rowOffset := row * CaptureW * 4
	po := NumGet(pCaptureBits + 0, rowOffset + (xo*4), "UInt")
	pi := NumGet(pCaptureBits + 0, rowOffset + (xi*4), "UInt")
	if (Abs(((po >> 16) & 0xFF) - ((pi >> 16) & 0xFF)) > 40)
		return false
	if (Abs(((po >> 8) & 0xFF) - ((pi >> 8) & 0xFF)) > 40)
		return false
	if (Abs((po & 0xFF) - (pi & 0xFF)) > 40)
		return false
	return true
}

BarColRef() {
	global BarColRing
	if (!IsObject(BarColRing) or BarColRing.MaxIndex() < 3)
		return 0
	return MedianOf(BarColRing)
}

FindBarByColor() {
	global BarLeftColor, BarRightColor, BarColorTolerance, RunLeft, RunWidth, BarScanRow, BarColRing, BarColT, QpcFreq
	global CaptureH, CaptureW, FishBarLeft, LastBarL, LastBarR
	global BarLiveL, BarLiveR, BarLiveMiss, BarWLive, BarLiveOnlyAt, MgInPlay
	if (BarLeftColor = "" or BarRightColor = "")
		return false
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2
	lList := ColorListParse(BarLeftColor)
	rList := ColorListParse(BarRightColor)
	if (lList.n < 1 or rList.n < 1)
		return false

	adTol := BarColorTolerance + 24
	lLive := (MgInPlay and BarLiveL >= 0) ? BarOneColor(BarLiveL) : 0
	rLive := (MgInPlay and BarLiveR >= 0) ? BarOneColor(BarLiveR) : 0

	l := -1
	r := -1
	if (LastBarL >= 0)
		{
		lx := Round(LastBarL - FishBarLeft)
		if (lLive)
			l := ColorListFirstX(lLive, adTol, row, lx - 70, lx + 70)
		if (l < 0)
			l := ColorListFirstX(lList, BarColorTolerance, row, lx - 70, lx + 70)
		}
	if (LastBarR >= 0)
		{
		rx := Round(LastBarR - FishBarLeft)
		if (rLive)
			r := ColorListLastX(rLive, adTol, row, rx - 70, rx + 70)
		if (r < 0)
			r := ColorListLastX(rList, BarColorTolerance, row, rx - 70, rx + 70)
		}
	if (l < 0)
		l := ColorListFirstX(lList, BarColorTolerance, row, 0, CaptureW - 1)
	if (r < 0)
		r := ColorListLastX(rList, BarColorTolerance, row, 0, CaptureW - 1)

	if (l < 0 or r < 0)
		{
		Loop, 3
			{
			y2 := Floor(CaptureH * (A_Index*2 - 1) / 6)
			if (l < 0)
				l := ColorListFirstX(lList, BarColorTolerance, y2, 0, CaptureW - 1)
			if (r < 0)
				r := ColorListLastX(rList, BarColorTolerance, y2, 0, CaptureW - 1)
			if (l >= 0 and r >= 0)
				break
			}
		}
	tcUsed := false
	refW := BarColRef()
	DllCall("QueryPerformanceCounter", "Int64*", tcNow)
	if (MgInPlay and refW > 8 and BarColT and ((tcNow - BarColT) / QpcFreq) <= 3.0)
		{
		curW := (l >= 0 and r > l) ? (r - l + 1) : 0
		if (curW < refW * 0.9 and BarByTrackContrast(row, tcL, tcW) and Abs(tcW - refW) <= refW * 0.25)
			{
			l := tcL
			r := tcL + tcW - 1
			tcUsed := true
			}
		}
	if (!tcUsed and l >= 0 and r > l)
		{
		if (BarEndInside(row, Round(r - FishBarLeft), 1) or BarEndInside(row, Round(l - FishBarLeft), -1))
			{
			if (BarByTrackContrast(row, tcL, tcW) and tcW >= (r - l + 1) * 1.3 and tcW <= CaptureW * 0.75)
				{
				if (tcL <= l + 10 and (tcL + tcW - 1) >= r - 10)
					{
					l := tcL
					r := tcL + tcW - 1
					tcUsed := true
					}
				}
			}
		}

	if (l < 0 or r < 0 or r <= l or (r - l + 1) > CaptureW * 0.75)
		{
		LastBarL := -1
		LastBarR := -1
		BarLiveMiss := BarLiveMiss + 1
		if (BarLiveMiss > 12)
			{
			BarLiveL := -1
			BarLiveR := -1
			BarWLive := -1
			BarLiveOnlyAt := 0
			}
		return false
		}
	LastBarL := l
	LastBarR := r
	if (tcUsed)
		{
		LastBarL := -1
		LastBarR := -1
		}
	RunLeft := l
	RunWidth := r - l + 1
	if (!tcUsed)
		{
		if (!IsObject(BarColRing))
			BarColRing := []
		BarColRing.Push(RunWidth)
		if (BarColRing.MaxIndex() > 5)
			BarColRing.RemoveAt(1)
		BarColT := tcNow
		}
	BarScanRow := row
	BarLiveMiss := 0

	pl := BarPixAt(Round(l - FishBarLeft) + 2, row)
	pr := BarPixAt(Round(r - FishBarLeft) - 2, row)
	cfgOk := false
	if (pl >= 0 and ColorListHitPx(lList, pl, BarColorTolerance))
		cfgOk := true
	if (pr >= 0 and ColorListHitPx(rList, pr, BarColorTolerance))
		cfgOk := true
	if (cfgOk)
		BarLiveOnlyAt := 0
	else
		{
		if (!BarLiveOnlyAt)
			BarLiveOnlyAt := A_TickCount
		else if ((A_TickCount - BarLiveOnlyAt) > 6000)
			{
			BarLiveL := -1
			BarLiveR := -1
			BarWLive := -1
			BarLiveOnlyAt := 0
			LastBarL := -1
			LastBarR := -1
			return false
			}
		}
	if (BarWLive <= 0 or Abs(RunWidth - BarWLive) <= (BarWLive * 0.35))
		{
		if (pl >= 0)
			BarLiveL := BarLiveOk(pl, BarPixAt(Round(l - FishBarLeft) - 10, row), adTol, BarLiveL)
		if (pr >= 0)
			BarLiveR := BarLiveOk(pr, BarPixAt(Round(r - FishBarLeft) + 10, row), adTol, BarLiveR)
		}
	BarWLive := RunWidth
	return true
}

MinigameVisible(minRun) {
	global CaptureW, BarRowAgreement, RunWidth, BarLeftColor, BarRightColor, SpecialRod
	global RunLeft, VgBarL, VgBarW
	if (SpecialRod = "Castbound" or SpecialRod = "Remembrance" or SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon"
		or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker")
		return BarPresent()
	if (SpecialRod = "Verdant Oath")
		{
		if (!VerdantBarScan())
			return false
		RunLeft := VgBarL
		RunWidth := VgBarW
		return true
		}
	if (BarLeftColor != "" and BarRightColor != "")
		return FindBarByColor()
	if (!CalibrateBarRow(minRun))
		return false
	if (BarRowAgreement < 3)
		return false
	if (RunWidth > CaptureW * 0.75)
		return false
	return true
}

ColStats(x, ys, ByRef m, ByRef sd) {
	global pCaptureBits, CaptureW
	n := ys.MaxIndex()
	vals := []
	total := 0
	for i, y in ys
		{
		px := NumGet(pCaptureBits + 0, (y*CaptureW*4) + (x*4), "UInt")
		l := ((px & 0xFF) + ((px >> 8) & 0xFF) + ((px >> 16) & 0xFF)) // 3
		vals[i] := l
		total += l
		}
	m := total / n
	q := 0
	for i, l in vals
		q += (l-m)*(l-m)
	sd := Sqrt(q/n)
}

FindFishBand(xFrom, xTo, barKnown) {
	global CaptureW, CaptureH, FishBarLeft, RunLeft, RunWidth, LastFishX
	ys := []
	Loop, 7
		{
		ry := Floor(CaptureH * (A_Index*2 - 1) / 14)
		if (ry >= CaptureH)
			ry := CaptureH - 1
		ys.Push(ry)
		}
	off := Round(CaptureW * 0.025)
	if (off < 10)
		off := 10
	if (xFrom < off)
		xFrom := off
	if (xTo > CaptureW - off - 1)
		xTo := CaptureW - off - 1
	if (xFrom > xTo)
		return -1

	means := []
	sds := []
	x := xFrom - off
	while (x <= xTo + off)
		{
		ColStats(x, ys, m, sd)
		means[x] := m
		sds[x] := sd
		x++
		}

	bestC := -1
	bestScore := -1
	bandStart := -1
	x := xFrom
	while (x <= xTo + 1)
		{
		ok := false
		if (x <= xTo and sds[x] <= 25)
			{
			dl := means[x] - means[x-off]
			dr := means[x] - means[x+off]
			cmin := (Abs(dl) < Abs(dr)) ? Abs(dl) : Abs(dr)
			if (cmin >= 8 and ((dl > 0) = (dr > 0)))
				ok := true
			}
		if (ok)
			{
			if (bandStart < 0)
				bandStart := x
			}
		else if (bandStart >= 0)
			{
			w := x - bandStart
			if (w >= 5 and w <= 14)
				{
				c := Round(bandStart + w/2)
				dl := means[c] - means[c-off]
				dr := means[c] - means[c+off]
				peak := (Abs(dl) < Abs(dr)) ? Abs(dl) : Abs(dr)
				score := (LastFishX >= 0) ? (100000 - Abs((FishBarLeft + c) - LastFishX)) : peak
				if (score > bestScore)
					{
					bestScore := score
					bestC := c
					}
				}
			bandStart := -1
			}
		x++
		}
	if (bestC < 0)
		return -1
	return FishBarLeft + bestC
}

StripHasFishLine() {
	global CaptureW, CaptureH, BarScanRow
	off := Round(CaptureW * 0.025)
	if (off < 10)
		off := 10
	checkRows := []
	Loop, 5
		{
		ry := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (ry >= CaptureH)
			ry := CaptureH - 1
		checkRows.Push(ry)
		}
	xStart := off
	xEnd := CaptureW - off - 1
	x := xStart
	while (x <= xEnd)
		{
		if (IsDarkNotch(x, BarScanRow, off))
			{
			votes := 0
			for i, ry in checkRows
				{
				if (IsDarkNotch(x, ry, off))
					votes++
				}
			if (votes >= 3)
				return true
			}
		x++
		}
	return false
}

FindColorCenter(targetBGR, tol) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	tB := (targetBGR >> 16) & 0xFF
	tG := (targetBGR >> 8) & 0xFF
	tR := targetBGR & 0xFF
	Loop, 5
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		rowOffset := y * CaptureW * 4
		runStart := -1
		runEnd := -1
		x := 0
		while (x < CaptureW)
			{
			px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			if (Abs(r-tR) <= tol and Abs(g-tG) <= tol and Abs(b-tB) <= tol)
				{
				if (runStart < 0)
					runStart := x
				runEnd := x
				}
			else if (runStart >= 0 and (x - runEnd) > 4)
				break
			x++
			}
		if (runStart >= 0)
			return FishBarLeft + ((runStart + runEnd) / 2)
		}
	return -1
}

GetFishPos() {
	global FishBarColorTolerance, LastFishX, CaptureW, CaptureH, FishBarLeft, FishColor, BarScanRow
	global RelLock, SpecialRod, PinFishX, ControlMode, LineFishX, NoiseFishX, CastFishX, RemTargetX, MiguFishX, HaliFishX
	global TryFishX, SwFishX, SwFishHeld
	global RbFishX
	if (SpecialRod = "Recordbreaker")
		{
		RbReelScan()
		return RbFishX
		}
	if (SpecialRod = "Stellarwave Melody")
		{
		SwScan()
		return SwFishHeld ? -1 : SwFishX
		}
	if (SpecialRod = "Castbound")
		{
		CastboundScan()
		return CastFishX
		}
	if (SpecialRod = "Halibut Harpoon")
		{
		if (HalibutBarScan())
			return HaliFishX
		return -1
		}
	if (SpecialRod = "Noiseform")
		{
		NoiseScan()
		return NoiseFishX
		}
	if (SpecialRod = "Remembrance")
		{
		if (RemembranceScan())
			return RemTargetX
		return -1
		}
	if (SpecialRod = "MiguRod")
		{
		if (MiguScan())
			return MiguFishX
		return -1
		}
	if (SpecialRod = "Tryhard Rod")
		{
		TryhardScan()
		return TryFishX
		}
	if (ControlMode = "Lines")
		{
		LineScan()
		if (LineFishX >= 0)
			{
			if (SpecialRod = "Verdant Oath")
				LastFishX := LineFishX
			return LineFishX
			}
		}
	if (SpecialRod = "Verdant Oath")
		return VerdantFishX()
	if (SpecialRod = "Pinions Aria")
		{
		PinionScan()
		if (PinFishX >= 0)
			return PinFishX
		}
	if (RelLock = 1)
		{
		rfx := FindFishRelative()
		if (rfx >= 0)
			return rfx
		}
	fList := ColorListParse(FishColor)
	tol := FishBarColorTolerance
	row := BarScanRow
	if (row < 0 or row >= CaptureH)
		row := CaptureH // 2

	if (LastFishX >= 0)
		{
		lx := Round(LastFishX - FishBarLeft)
		fx := ColorListCenterX(fList, tol, row, lx - 55, lx + 55)
		if (fx >= 0)
			{
			LastFishX := fx
			return fx
			}
		}
	fx := ColorListCenterX(fList, tol, row, 0, CaptureW - 1)
	if (fx >= 0)
		{
		LastFishX := fx
		return fx
		}
	Loop, 3
		{
		y2 := Floor(CaptureH * (A_Index*2 - 1) / 6)
		fx := ColorListCenterX(fList, tol, y2, 0, CaptureW - 1)
		if (fx >= 0)
			{
			LastFishX := fx
			return fx
			}
		}
	fx := FindFishBand(0, CaptureW - 1, true)
	if (fx >= 0)
		{
		LastFishX := fx
		return fx
		}
	return LastFishX
}

GetFishX() {
	global CaptureW, CaptureH, FishBarLeft, BarScanRow, RunLeft, RunWidth, LastFishX
	y := BarScanRow
	if (y < 0 or y >= CaptureH)
		y := CaptureH // 2
	off := Round(CaptureW * 0.025)
	if (off < 10)
		off := 10
	ref := (LastFishX >= 0) ? LastFishX : (RunLeft + RunWidth/2)

	checkRows := []
	Loop, 5
		{
		ry := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (ry < 0)
			ry := 0
		if (ry >= CaptureH)
			ry := CaptureH - 1
		checkRows.Push(ry)
		}

	bestX := -1
	bestDist := 999999
	x := off
	while (x < CaptureW - off)
		{
		if (IsDarkNotch(x, y, off))
			{
			votes := 0
			for i, ry in checkRows
				{
				if (IsDarkNotch(x, ry, off))
					votes++
				}
			if (votes >= 3)
				{
				cx := FishBarLeft + x
				d := Abs(cx - ref)
				if (d < bestDist)
					{
					bestDist := d
					bestX := cx
					}
				}
			}
		x++
		}
	if (bestX < 0)
		return -1
	LastFishX := bestX
	return bestX
}

IsDarkNotch(x, y, off) {
	global pCaptureBits, CaptureW, CaptureH
	if (y < 0 or y >= CaptureH or x < off or x >= CaptureW - off)
		return false
	rowOffset := y * CaptureW * 4
	pc := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
	pl := NumGet(pCaptureBits + 0, rowOffset + ((x-off)*4), "UInt")
	pr := NumGet(pCaptureBits + 0, rowOffset + ((x+off)*4), "UInt")
	c := ((pc & 0xFF) + ((pc >> 8) & 0xFF) + ((pc >> 16) & 0xFF)) // 3
	lN := ((pl & 0xFF) + ((pl >> 8) & 0xFF) + ((pl >> 16) & 0xFF)) // 3
	rN := ((pr & 0xFF) + ((pr >> 8) & 0xFF) + ((pr >> 16) & 0xFF)) // 3
	navg := (lN + rN) // 2
	margin := Round(navg * 0.25)
	if (margin < 8)
		margin := 8
	return (lN - c >= margin and rN - c >= margin)
}

FindColorX(targetHex, tol) {
	global pCaptureBits, CaptureW, CaptureH, FishBarLeft
	tB := (targetHex >> 16) & 0xFF
	tG := (targetHex >> 8) & 0xFF
	tR := targetHex & 0xFF
	Loop, 5
		{
		y := Floor(CaptureH * (A_Index*2 - 1) / 10)
		if (y < 0)
			y := 0
		if (y >= CaptureH)
			y := CaptureH - 1
		rowOffset := y * CaptureW * 4
		Loop, % CaptureW
			{
			x := A_Index - 1
			px := NumGet(pCaptureBits + 0, rowOffset + (x*4), "UInt")
			b := px & 0xFF
			g := (px >> 8) & 0xFF
			r := (px >> 16) & 0xFF
			if (Abs(r-tR) <= tol and Abs(g-tG) <= tol and Abs(b-tB) <= tol)
				return FishBarLeft + x
			}
		}
	return -1
}


BGR(hex) {
	r := "0x" . SubStr(hex,1,2)
	g := "0x" . SubStr(hex,3,2)
	b := "0x" . SubStr(hex,5,2)
	return (b<<16) | (g<<8) | r
}

EnsureBrush(ByRef hBrush, hexColor) {
	if (!hBrush)
		hBrush := DllCall("CreateSolidBrush", "UInt", BGR(hexColor), "Ptr")
	return hBrush
}

WM_CTLCOLOREDIT(wParam, lParam, msg, hwnd) {
	global hBrushInput, ColorInputBGR, ColorInput, hMgCodeBox, hBrushWhite
	if (hMgCodeBox and lParam = hMgCodeBox)
		{
		DllCall("SetTextColor", "Ptr", wParam, "UInt", 0x101010)
		DllCall("SetBkColor", "Ptr", wParam, "UInt", 0xFFFFFF)
		return EnsureBrush(hBrushWhite, "FFFFFF")
		}
	DllCall("SetBkMode", "Ptr", wParam, "Int", 1)
	DllCall("SetTextColor", "Ptr", wParam, "UInt", 0xFFFFFF)
	DllCall("SetBkColor", "Ptr", wParam, "UInt", ColorInputBGR)
	return EnsureBrush(hBrushInput, ColorInput)
}

WM_CTLCOLORBTN(wParam, lParam, msg, hwnd) {
	global hBrushBG, ColorTextBGR, ColorBG
	DllCall("SetBkMode", "Ptr", wParam, "Int", 1)
	DllCall("SetTextColor", "Ptr", wParam, "UInt", ColorTextBGR)
	return EnsureBrush(hBrushBG, ColorBG)
}

WM_MOUSEMOVE(wParam, lParam, msg, hwnd) {
	global IconTips
	static lastHwnd := 0
	if (hwnd = lastHwnd)
		return
	lastHwnd := hwnd
	if (IsObject(IconTips) and IconTips.HasKey(hwnd))
		{
		ToolTip, % IconTips[hwnd], , , 3
		SetTimer, ClearIconTip, 120
		}
	else
		ToolTip, , , , 3
}

WM_SETCURSOR(wParam, lParam, msg, hwnd) {
	global hVersionsBtn
	if (hVersionsBtn and wParam = hVersionsBtn)
		{
		DllCall("SetCursor", "Ptr", DllCall("LoadCursor", "Ptr", 0, "Ptr", 32649, "Ptr"))
		return true
		}
}

WM_MOUSEWHEEL(wParam, lParam, msg, hwnd) {
	global hFaqBox, GuiHwnd, SIDEW, HEADH, BARH, DpiF
	mwD := (wParam >> 16) & 0xFFFF
	if (mwD > 32767)
		mwD -= 65536
	MouseGetPos, , , , mwCtl, 2
	if (hFaqBox and mwCtl = hFaqBox)
		{
		mwLines := (mwD > 0) ? -3 : 3
		SendMessage, 0xB6, 0, %mwLines%, , ahk_id %hFaqBox%
		return 0
		}
	if (!GuiHwnd)
		return
	mwSx := lParam & 0xFFFF
	if (mwSx > 32767)
		mwSx -= 65536
	mwSy := (lParam >> 16) & 0xFFFF
	if (mwSy > 32767)
		mwSy -= 65536
	VarSetCapacity(mwPt, 8, 0)
	NumPut(mwSx, mwPt, 0, "Int")
	NumPut(mwSy, mwPt, 4, "Int")
	DllCall("ScreenToClient", "Ptr", GuiHwnd, "Ptr", &mwPt)
	mwCx := NumGet(mwPt, 0, "Int") / DpiF
	mwCy := NumGet(mwPt, 4, "Int") / DpiF
	if (mwCx < SIDEW or mwCy < HEADH + BARH)
		return
	ScrollBy((mwD > 0) ? -66 : 66)
	return 0
}

WM_CTLCOLORSTATIC(wParam, lParam, msg, hwnd) {
	global hBrushBG, hBrushGreen, hBrushRed, hStartStopBtnHwnd, SpecialBrushes, MacroRunning, ColorTextBGR
	global ColorBG, ColorGreen, ColorRed, hFrzGui
	if (hFrzGui and DllCall("GetParent", "Ptr", lParam, "Ptr") = hFrzGui)
		return
	DllCall("SetBkMode", "Ptr", wParam, "Int", 1)
	if (lParam = hStartStopBtnHwnd)
		{
		DllCall("SetTextColor", "Ptr", wParam, "UInt", 0xFFFFFF)
		if (MacroRunning)
			return EnsureBrush(hBrushRed, ColorRed)
		return EnsureBrush(hBrushGreen, ColorGreen)
		}
	if (IsObject(SpecialBrushes) and SpecialBrushes.HasKey(lParam))
		{
		e := SpecialBrushes[lParam]
		if (e.brush)
			{
			DllCall("SetTextColor", "Ptr", wParam, "UInt", e.text)
			return e.brush
			}
		}
	DllCall("SetTextColor", "Ptr", wParam, "UInt", ColorTextBGR)
	return EnsureBrush(hBrushBG, ColorBG)
}

;====================================================================================================;

;====================================================================================================;
;====================================================================================================;

CtrlSnapPos(h, ByRef cx, ByRef cy, ByRef cw, ByRef ch) {
	global GuiHwnd, DpiF
	VarSetCapacity(sr, 16, 0)
	DllCall("GetWindowRect", "Ptr", h, "Ptr", &sr)
	VarSetCapacity(sp, 8, 0)
	NumPut(NumGet(sr, 0, "Int"), sp, 0, "Int")
	NumPut(NumGet(sr, 4, "Int"), sp, 4, "Int")
	DllCall("ScreenToClient", "Ptr", GuiHwnd, "Ptr", &sp)
	cx := Round(NumGet(sp, 0, "Int") / DpiF)
	cy := Round(NumGet(sp, 4, "Int") / DpiF)
	cw := Round((NumGet(sr, 8, "Int") - NumGet(sr, 0, "Int")) / DpiF)
	ch := Round((NumGet(sr, 12, "Int") - NumGet(sr, 4, "Int")) / DpiF)
}

SnapshotBase(lst) {
	global CtrlBaseX, CtrlBaseY, CtrlW, CtrlH
	for i, h in lst
		{
		if (CtrlBaseY.HasKey(h))
			continue
		CtrlSnapPos(h, cx, cy, cw, ch)
		CtrlBaseX[h] := cx
		CtrlBaseY[h] := cy
		CtrlW[h] := cw
		CtrlH[h] := ch
		}
}

SetBase(h, x, y) {
	global CtrlBaseX, CtrlBaseY, CtrlW, CtrlH
	CtrlBaseX[h] := x
	CtrlBaseY[h] := y
	if (!CtrlH.HasKey(h) or !CtrlW.HasKey(h))
		{
		CtrlSnapPos(h, cx, cy, cw, ch)
		CtrlW[h] := cw
		CtrlH[h] := ch
		}
}

ShowList(lst, cond) {
	for i, h in lst
		GuiControl, % (cond ? "1:Show" : "1:Hide"), %h%
}

CollectVisible() {
	global AllManaged, VisibleCtrls
	VisibleCtrls := []
	for i, h in AllManaged
		{
		if (DllCall("GetWindowLong", "Ptr", h, "Int", -16) & 0x10000000)
			VisibleCtrls.Push(h)
		}
}

ApplyScroll() {
	global VisibleCtrls, CtrlBaseX, CtrlBaseY, CtrlW, CtrlH, CtrlRgnR, CtrlClip
	global SecScroll, SecMaxScroll, TargetSection, WINH, WINW, SecTopEdge, GuiHwnd
	global SbTrack, SbThumb, SbTrackH, SbThumbH, SbShown, DpiF
	bot := 0
	for i, h in VisibleCtrls
		{
		if (!CtrlBaseY.HasKey(h))
			continue
		bb := CtrlBaseY[h] + CtrlH[h]
		if (bb > bot)
			bot := bb
		}
	mx := bot + 14 - WINH
	if (mx < 0)
		mx := 0
	SecMaxScroll := mx
	off := SecScroll.HasKey(TargetSection) ? SecScroll[TargetSection] : 0
	if (off > mx)
		off := mx
	if (off < 0)
		off := 0
	SecScroll[TargetSection] := off

	if (SbTrack and SbThumb)
		{
		SbTop := SecTopEdge + 6
		SbH := WINH - SbTop - 12
		SbX := WINW - 15
		if (mx <= 0 or SbH < 40)
			{
			if (SbShown != 0)
				{
				SbShown := 0
				GuiControl, 1:Hide, %SbTrack%
				GuiControl, 1:Hide, %SbThumb%
				}
			}
		else
			{
			SbView := WINH - SecTopEdge
			SbTh := Round(SbH * SbView / (SbView + mx))
			if (SbTh < 30)
				SbTh := 30
			if (SbTh > SbH)
				SbTh := SbH
			SbY := SbTop + Round((SbH - SbTh) * off / mx)
			GuiControl, 1:Move, %SbTrack%, % "x" . SbX . " y" . SbTop . " w9 h" . SbH
			GuiControl, 1:Move, %SbThumb%, % "x" . SbX . " y" . SbY . " w9 h" . SbTh
			if (SbTrackH != SbH)
				{
				SbTrackH := SbH
				SbRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(9 * DpiF) + 1, "Int", Round(SbH * DpiF) + 1
					, "Int", Round(9 * DpiF), "Int", Round(9 * DpiF), "Ptr")
				DllCall("SetWindowRgn", "Ptr", SbTrack, "Ptr", SbRgn, "Int", true)
				}
			if (SbThumbH != SbTh)
				{
				SbThumbH := SbTh
				SbRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(9 * DpiF) + 1, "Int", Round(SbTh * DpiF) + 1
					, "Int", Round(9 * DpiF), "Int", Round(9 * DpiF), "Ptr")
				DllCall("SetWindowRgn", "Ptr", SbThumb, "Ptr", SbRgn, "Int", true)
				}
			if (SbShown != 1)
				{
				SbShown := 1
				GuiControl, 1:Show, %SbTrack%
				GuiControl, 1:Show, %SbThumb%
				}
			}
		}

	n := VisibleCtrls.MaxIndex()
	if (!n)
		return
	shrunk := []
	hdwp := DllCall("BeginDeferWindowPos", "Int", n, "Ptr")
	for i, h in VisibleCtrls
		{
		if (!CtrlBaseY.HasKey(h))
			continue
		ny := CtrlBaseY[h] - off
		if (!IsCard(h))
			{
			if (ny < SecTopEdge)
				ny := -6000
			hdwp := DllCall("DeferWindowPos", "Ptr", hdwp, "Ptr", h, "Ptr", 0
				, "Int", Round(CtrlBaseX[h] * DpiF), "Int", (ny = -6000) ? ny : Round(ny * DpiF), "Int", 0, "Int", 0, "UInt", 0x001D, "Ptr")
			continue
			}
		cw := CtrlW[h]
		ch := CtrlH[h]
		nh := ch
		cut := 0
		if (ny + ch <= SecTopEdge)
			ny := -6000
		else if (ny < SecTopEdge)
			{
			cut := SecTopEdge - ny
			nh := ch - cut
			ny := SecTopEdge
			}
		shrunk.Push({h: h, cut: cut, w: cw, r: CtrlRgnR[h], ht: nh})
		hdwp := DllCall("DeferWindowPos", "Ptr", hdwp, "Ptr", h, "Ptr", 0
			, "Int", Round(CtrlBaseX[h] * DpiF), "Int", (ny = -6000) ? ny : Round(ny * DpiF)
			, "Int", Round(cw * DpiF), "Int", Round(nh * DpiF), "UInt", 0x0014, "Ptr")
		}
	DllCall("EndDeferWindowPos", "Ptr", hdwp)

	for i, e in shrunk
		{
		h := e.h
		prev := CtrlClip.HasKey(h) ? CtrlClip[h] : 0
		if (e.cut = prev)
			continue
		CtrlClip[h] := e.cut
		if (e.cut > 0)
			DllCall("SetWindowRgn", "Ptr", h, "Ptr", 0, "Int", true)
		else
			{
			rgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(e.w * DpiF) + 1, "Int", Round(e.ht * DpiF) + 1
				, "Int", Round(e.r * 2 * DpiF), "Int", Round(e.r * 2 * DpiF), "Ptr")
			DllCall("SetWindowRgn", "Ptr", h, "Ptr", rgn, "Int", true)
			}
		}
	DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0185)
}

IsCard(h) {
	global CtrlRgnR, CtrlH
	if (!CtrlRgnR.HasKey(h) or !CtrlH.HasKey(h))
		return false
	return (CtrlRgnR[h] > 0 and CtrlH[h] > 44)
}


ScrollBy(delta) {
	global SecScroll, SecMaxScroll, TargetSection, GuiHwnd
	off := SecScroll.HasKey(TargetSection) ? SecScroll[TargetSection] : 0
	nw := off + delta
	if (nw < 0)
		nw := 0
	if (nw > SecMaxScroll)
		nw := SecMaxScroll
	if (nw = off)
		return
	SecScroll[TargetSection] := nw
	if (GuiHwnd)
		{
		DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 0, "Ptr", 0)
		ApplyScroll()
		DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 1, "Ptr", 0)
		DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0185)
		}
	else
		ApplyScroll()
}

;====================================================================================================;
;====================================================================================================;

MgCodeCue(txt) {
	global hMgCodeBox
	if (hMgCodeBox)
		DllCall("SendMessage", "Ptr", hMgCodeBox, "UInt", 0x1501, "Ptr", 1, "WStr", txt)
}

MgBlockOpen(name, cardY, h) {
	global MgBlocks, MgAllCtrls, CARDX, CARDW
	hc := AddPanel(CARDX, cardY, CARDW, h)
	MgBlocks[name] := {card: hc, y: cardY, h: h, ctrls: [], dxs: [], dys: []}
	MgAllCtrls.Push(hc)
}

MgAdd(name, h) {
	global MgBlocks, MgAllCtrls, CtrlW, CtrlH
	b := MgBlocks[name]
	if (!IsObject(b))
		return
	CtrlSnapPos(h, cx, cy, cw, ch)
	b.ctrls.Push(h)
	b.dxs.Push(cx)
	b.dys.Push(cy - b.y)
	if (!CtrlW.HasKey(h))
		CtrlW[h] := cw
	if (!CtrlH.HasKey(h))
		CtrlH[h] := ch
	MgAllCtrls.Push(h)
}

LayoutMinigame() {
	global MgBlocks, MgVisible, SpecialRod, ControlMode, CARDX, MiniTop
	MgVisible := {}
	vis := ["mode"]
	if (SpecialRod = "Halibut Harpoon")
		vis.Push("halicol")
	if (SpecialRod = "Remembrance")
		vis.Push("remem")
	if (SpecialRod = "Pinions Aria")
		vis.Push("notes")
	else if ((ControlMode != "Lines" or SpecialRod = "Remembrance") and SpecialRod != "Tryhard Rod" and SpecialRod != "Stellarwave Melody")
		vis.Push("colors")
	if (SpecialRod = "Stellarwave Melody")
		{
		vis.Push("stellar")
		vis.Push("swcol")
		}
	if (SpecialRod = "Tryhard Rod")
		vis.Push("trycol")
	if (SpecialRod = "Castbound")
		vis.Push("cbcol")
	if (SpecialRod = "Requiem")
		vis.Push("reel")
	if (SpecialRod = "Black Fairy")
		vis.Push("fairy")
	if (SpecialRod = "Recordbreaker")
		vis.Push("record")
	if (ControlMode = "Manual")
		vis.Push("manual")
	else
		vis.Push("precision")
	vis.Push("barctl")
	if (ControlMode = "Manual")
		vis.Push("manrules")
	else
		vis.Push("precrules")
	vis.Push("detcheck")
	y := MiniTop
	for i, nm in vis
		{
		b := MgBlocks[nm]
		if (!IsObject(b))
			continue
		MgVisible[nm] := 1
		SetBase(b.card, CARDX, y)
		for j, h in b.ctrls
			SetBase(h, b.dxs[j], y + b.dys[j])
		y += b.h + 10
		}
}

AddPanel(px, py, pw, ph, pr := 10) {
	global SpecialBrushes, hBrushCard, ColorTextBGR, CardRects, CtrlRgnR, CtrlW, CtrlH
	if (!IsObject(CardRects))
		CardRects := []
	CardRects.Push({x: px, y: py, w: pw, h: ph})
	Gui, 1:Add, Text, x%px% y%py% w%pw% h%ph% HwndhPnl
	SpecialBrushes[hPnl] := {brush: hBrushCard, text: ColorTextBGR}
	if (pr > 0)
		RoundCtrl(hPnl, pw, ph, pr)
	return hPnl
}

FixCardBrushes(lst) {
	global SpecialBrushes, hBrushCard, ColorTextBGR, CardRects, GuiHwnd, DpiF
	if (!IsObject(CardRects))
		return
	for i, h in lst
		{
		if (SpecialBrushes.HasKey(h))
			continue
		VarSetCapacity(fcr, 16, 0)
		DllCall("GetWindowRect", "Ptr", h, "Ptr", &fcr)
		VarSetCapacity(fcp, 8, 0)
		NumPut(NumGet(fcr, 0, "Int"), fcp, 0, "Int")
		NumPut(NumGet(fcr, 4, "Int"), fcp, 4, "Int")
		DllCall("ScreenToClient", "Ptr", GuiHwnd, "Ptr", &fcp)
		cx := Round(NumGet(fcp, 0, "Int") / DpiF)
		cy := Round(NumGet(fcp, 4, "Int") / DpiF)
		for j, rc in CardRects
			{
			if (cx >= rc.x and cy >= rc.y and cx < rc.x + rc.w and cy < rc.y + rc.h)
				{
				SpecialBrushes[h] := {brush: hBrushCard, text: ColorTextBGR}
				break
				}
			}
		}
}

RoundCtrl(h, w, ht, r) {
	global CtrlRgnR, CtrlW, CtrlH, DpiF
	CtrlRgnR[h] := r
	CtrlW[h] := w
	CtrlH[h] := ht
	rgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", Round(w * DpiF) + 1, "Int", Round(ht * DpiF) + 1
		, "Int", Round(r * 2 * DpiF), "Int", Round(r * 2 * DpiF), "Ptr")
	DllCall("SetWindowRgn", "Ptr", h, "Ptr", rgn, "Int", true)
}

;====================================================================================================;

BuildGui:

ColorBG := "121212"
ColorPanel := "1E1E1E"
ColorCard := "1B1B1B"
ColorInput := "0E0E0E"
ColorAccent := "5EA6FF"
ColorText := "4EA1F7"
ColorMuted := "3B6E99"
ColorBorder := "2A2A2A"
ColorGreen := "22C55E"
ColorRed := "EF4444"
ColorAmber := "F59E0B"
ColorDark := "1F2937"

ColorWhite := "FFFFFF"
ColorTextBGR := BGR(ColorText)
ColorWhiteBGR := BGR(ColorWhite)
ColorPanelBGR := BGR(ColorPanel)
ColorCardBGR := BGR(ColorCard)
ColorInputBGR := BGR(ColorInput)
ColorDarkBGR := BGR(ColorDark)
ColorMutedBGR := BGR(ColorMuted)
ColorAccentBGR := BGR(ColorAccent)
ColorGreenBGR := BGR(ColorGreen)
ColorAmberBGR := BGR(ColorAmber)
ColorYellowBGR := BGR("FACC15")
ColorRedBGR := BGR(ColorRed)

hBrushBG := DllCall("CreateSolidBrush", "UInt", BGR(ColorBG), "Ptr")
hBrushPanel := DllCall("CreateSolidBrush", "UInt", BGR(ColorPanel), "Ptr")
hBrushCard := DllCall("CreateSolidBrush", "UInt", BGR(ColorCard), "Ptr")
hBrushInput := DllCall("CreateSolidBrush", "UInt", BGR(ColorInput), "Ptr")
hBrushGreen := DllCall("CreateSolidBrush", "UInt", BGR(ColorGreen), "Ptr")
hBrushRed := DllCall("CreateSolidBrush", "UInt", BGR(ColorRed), "Ptr")
hBrushBorder := DllCall("CreateSolidBrush", "UInt", BGR(ColorBorder), "Ptr")
hBrushSbTrack := DllCall("CreateSolidBrush", "UInt", BGR("1A1A1A"), "Ptr")
hBrushSbThumb := DllCall("CreateSolidBrush", "UInt", BGR("6E6E6E"), "Ptr")
hBrushAmber := DllCall("CreateSolidBrush", "UInt", BGR(ColorAmber), "Ptr")
hBrushAccent := DllCall("CreateSolidBrush", "UInt", BGR(ColorAccent), "Ptr")

SpecialBrushes := {}

OnMessage(0x133, "WM_CTLCOLOREDIT")
OnMessage(0x135, "WM_CTLCOLORBTN")
OnMessage(0x138, "WM_CTLCOLORSTATIC")

GeneralCtrls := []
CastCtrls := []
NormalCastCtrls := []
PerfectCastCtrls := []
ShakeCtrls := []
UtilCtrls := []
TotemCtrls := []
TotemBodyCtrls := []
AquariumCtrls := []
AquariumBodyCtrls := []
KeeperCtrls := []
KeeperBodyCtrls := []
WebhookCtrls := []
WebhookBodyCtrls := []
FaqCtrls := []
AboutCtrls := []
VersionsCtrls := []
ReadThisCtrls := []
ThemedCtrls := []
CMCtrls := []
NavHwnd := {}

WINW := 760
WINH := 520
SIDEW := 176
HEADH := 70
BARH := 44
CARDX := 188
CARDW := 556
CX := 204
LW := 230
IX := 442
IW := 200
SWX := 678
SWW := 44
QX := 652
DX := 586
DW := 56
RH := 26
TXW := 524
ContentTop := 136

Gui, +HwndGuiHwnd -MaximizeBox +0x02000000
Gui, Font, s9 c%ColorText%, Segoe UI
Gui, Color, %ColorBG%, %ColorBG%
Gui, Margin, 0, 0

;---- Header ----------------------------------------------------------------------------------

Gui, Font, s14 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x20 y13 w320 h28, 🐟 DeepFish BETA
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x22 y42 w320 h16 HwndhSubtitle, Version 1.2.2  •  Made by Yato
SpecialBrushes[hSubtitle] := {brush: hBrushBG, text: ColorMutedBGR}

Gui, Font, s9 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x490 y22 w130 h28 Center +0x100 +0x200 vRunStatusText HwndhRunStatus, ●  Idle
SpecialBrushes[hRunStatus] := {brush: hBrushPanel, text: ColorMutedBGR}
RoundCtrl(hRunStatus, 130, 28, 14)

StartStopLabel := MacroRunning ? "⏹ Stop" : "▶ Start"
Gui, Font, s10 Bold cFFFFFF, Segoe UI
Gui, Add, Text, x632 y18 w108 h36 Center +0x100 +0x200 vStartStopDisplay gPreviewOrToggle HwndhStartStopBtnHwnd, %StartStopLabel%

Gui, Add, Text, x0 y%HEADH% w%WINW% h1 HwndhDiv1
SpecialBrushes[hDiv1] := {brush: hBrushBorder, text: ColorTextBGR}

;---- Profile bar -----------------------------------------------------------------------------

ProfBarY := HEADH + 1
Gui, Add, Text, x0 y%ProfBarY% w%WINW% h%BARH% HwndhProfBG
SpecialBrushes[hProfBG] := {brush: hBrushPanel, text: ColorTextBGR}

Gui, Font, s9 c%ColorText%, Segoe UI
Gui, Add, Text, x20 y82 w20 h22 +0x200 HwndhProfIcon, 📁
SpecialBrushes[hProfIcon] := {brush: hBrushPanel, text: ColorTextBGR}
Gui, Add, DropDownList, x42 y80 w168 h240 vProfileSelect gProfileSelect HwndhProfileSelect
ThemedCtrls.Push(hProfileSelect)
gosub, RefreshProfileList

IconTips := {}

Gui, Add, Text, x218 y79 w28 h26 Center +0x100 +0x200 gProfileNew HwndhTipNew, ➕
SpecialBrushes[hTipNew] := {brush: hBrushBorder, text: ColorTextBGR}
RoundCtrl(hTipNew, 28, 26, 6)
IconTips[hTipNew] := "New profile"
Gui, Add, Text, x250 y79 w28 h26 Center +0x100 +0x200 gProfileDuplicate HwndhTipDup, 📄
SpecialBrushes[hTipDup] := {brush: hBrushBorder, text: ColorTextBGR}
RoundCtrl(hTipDup, 28, 26, 6)
IconTips[hTipDup] := "Duplicate current profile"
Gui, Add, Text, x282 y79 w28 h26 Center +0x100 +0x200 gProfileDelete HwndhTipDel, 🗑
SpecialBrushes[hTipDel] := {brush: hBrushBorder, text: ColorTextBGR}
RoundCtrl(hTipDel, 28, 26, 6)
IconTips[hTipDel] := "Delete current profile"
Gui, Add, Text, x314 y79 w28 h26 Center +0x100 +0x200 gMgCopyCode HwndhTipCopy, 📋
SpecialBrushes[hTipCopy] := {brush: hBrushBorder, text: ColorRedBGR}
RoundCtrl(hTipCopy, 28, 26, 6)
IconTips[hTipCopy] := "Copy your Minigame settings as a code"
Gui, Font, s9 Norm c101010, Segoe UI
Gui, Add, Edit, x346 y80 w156 h24 -Multi vMgCodeBox gMgCodeBoxChanged HwndhMgCodeBox
MgCodeBoxPrevLen := 0
MgCodeCue("Paste minigame code here")
IconTips[hMgCodeBox] := "Paste a Minigame settings code someone sent you.`nIt is applied and saved as soon as you paste it."

Gui, Font, s9 c%ColorAccent%, Segoe UI
Gui, Add, Text, x508 y79 w28 h26 Center +0x100 +0x200 gRevertSettings HwndhTipRevert, ↶
SpecialBrushes[hTipRevert] := {brush: hBrushBorder, text: ColorAccentBGR}
RoundCtrl(hTipRevert, 28, 26, 6)
IconTips[hTipRevert] := "Undo the last save (restores the previous saved values)"
Gui, Font, s9 Bold, Segoe UI
Gui, Add, Text, x546 y78 w84 h28 Center +0x100 +0x200 vSaveStatusText gSaveSettings HwndhTipSave, 💾 Save
SpecialBrushes[hTipSave] := {brush: hBrushAccent, text: 0x101010}
RoundCtrl(hTipSave, 84, 28, 7)
IconTips[hTipSave] := "Save settings to current profile"

Gui, Font, s9 Norm c%ColorText%, Segoe UI
autoChk := GuiAutoSave ? "Checked" : ""
Gui, Add, CheckBox, x640 y83 w100 h20 c%ColorText% vGuiAutoSave %autoChk% gToggleAutoSave HwndhTipAuto, Auto-save
SpecialBrushes[hTipAuto] := {brush: hBrushPanel, text: ColorTextBGR}
IconTips[hTipAuto] := "Save automatically whenever a setting changes"

Gui, Font, s9 c%ColorAccent%, Segoe UI

OnMessage(0x200, "WM_MOUSEMOVE")
OnMessage(0x20A, "WM_MOUSEWHEEL")
OnMessage(0x20, "WM_SETCURSOR")

DivY := HEADH + BARH + 1
Gui, Add, Text, x0 y%DivY% w%WINW% h4 HwndhDivFill
SpecialBrushes[hDivFill] := {brush: hBrushBG, text: ColorTextBGR}
Gui, Add, Text, x0 y%DivY% w%WINW% h1 HwndhDiv2
SpecialBrushes[hDiv2] := {brush: hBrushBorder, text: ColorTextBGR}

;---- Sidebar ---------------------------------------------------------------------------------

SideY := DivY + 1
SideH := WINH - SideY
Gui, Add, Text, x0 y%SideY% w%SIDEW% h%SideH% HwndhSidebarBG
SpecialBrushes[hSidebarBG] := {brush: hBrushPanel, text: ColorTextBGR}

NavDefs := [ ["ReadThis","⚠  READ THIS"], ["General","🎣  General"], ["Cast","🎯  Cast"], ["Shake","🐚  Shake"]
	, ["Minigame","🎮  Minigame"], ["Utilities","🧰  Utilities"]
	, ["Faq","❓  FAQ"], ["About","ℹ️  About"] ]

Gui, Font, s10 Bold c%ColorText%, Segoe UI
NavY := SideY + 12
for i, d in NavDefs
	{
	nk := d[1]
	nl := d[2]
	Gui, Add, Text, x4 y%NavY% w4 h34 vNavBar%nk% HwndhNB
	SpecialBrushes[hNB] := {brush: hBrushPanel, text: ColorTextBGR}
	RoundCtrl(hNB, 4, 34, 2)
	NavHwnd["bar" . nk] := hNB
	Gui, Add, Text, x12 y%NavY% w158 h34 +0x200 vNav%nk% gSidebarClick HwndhNV, %nl%
	SpecialBrushes[hNV] := {brush: hBrushPanel, text: (nk = "ReadThis") ? ColorRedBGR : ColorTextBGR}
	NavHwnd[nk] := hNV
	NavY += 38
	}

Gui, Font, s9 Bold c%ColorRed%, Segoe UI
VersionsBtnY := WINH - 80
Gui, Add, Text, x12 y%VersionsBtnY% w152 h28 Center +0x100 +0x200 gVersionsClick HwndhVersionsBtn, 📜  Versions
SpecialBrushes[hVersionsBtn] := {brush: hBrushBorder, text: ColorRedBGR}
RoundCtrl(hVersionsBtn, 152, 28, 7)

Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
SideFootY := WINH - 42
Gui, Add, Text, x14 y%SideFootY% w156 h16 HwndhSideFoot1, F9  ·  Colors
SpecialBrushes[hSideFoot1] := {brush: hBrushPanel, text: ColorMutedBGR}
SideFootY += 16
Gui, Add, Text, x14 y%SideFootY% w156 h16 HwndhSideFoot2, © 2026 Yato
SpecialBrushes[hSideFoot2] := {brush: hBrushPanel, text: ColorMutedBGR}

Gui, Font, s9 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y122 w150 h30 Center +0x100 +0x200 vMiniTabSetup gMiniTabClick HwndhMT, Setup
MiniTabSetupH := hMT
RoundCtrl(hMT, 150, 30, 8)
Gui, Add, Text, x336 y122 w170 h30 Center +0x100 +0x200 vMiniTabColors gMiniTabClick HwndhMT, Color Manager
MiniTabColorsH := hMT
RoundCtrl(hMT, 170, 30, 8)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

AllManaged := []
NeedSection := "General"
gosub, EnsureSection

TargetSection := ReadThisAccepted ? "General" : "ReadThis"
gosub, ApplyCastModeLocks
gosub, ShowSection

if (GuiAlwaysOnTop)
	Gui, +AlwaysOnTop

RoundCtrl(hStartStopBtnHwnd, 108, 36, 10)
darkAttr := 1
DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", GuiHwnd, "Int", 20, "Int*", darkAttr, "Int", 4)
DllCall("dwmapi\DwmSetWindowAttribute", "Ptr", GuiHwnd, "Int", 19, "Int*", darkAttr, "Int", 4)

SbX := WINW - 15
Gui, Add, Text, x%SbX% y158 w9 h200 HwndSbTrack
SpecialBrushes[SbTrack] := {brush: hBrushSbTrack, text: 0xFFFFFF}
Gui, Add, Text, x%SbX% y158 w9 h60 HwndSbThumb
SpecialBrushes[SbThumb] := {brush: hBrushSbThumb, text: 0xFFFFFF}
DllCall("SetWindowPos", "Ptr", SbThumb, "Ptr", 0, "Int", 0, "Int", 0, "Int", 0, "Int", 0, "UInt", 0x13)
GuiControl, 1:Hide, %SbTrack%
GuiControl, 1:Hide, %SbThumb%

Gui, Show, w%WINW% h%WINH%, DeepFish BETA
SetTimer, DFCheckForUpdate, -1200
gosub, RepaintGui

return

;====================================================================================================;

EnsureSection:
if (SectionBuilt.HasKey(NeedSection))
	return
SectionBuilt[NeedSection] := 1
ThemedMark := ThemedCtrls.MaxIndex()
if (!ThemedMark)
	ThemedMark := 0
NewLists := []
if (NeedSection = "General")
	{
	gosub, BuildGeneralSection
	NewLists := [GeneralCtrls]
	}
else if (NeedSection = "Cast")
	{
	gosub, BuildCastSection
	NewLists := [CastCtrls, NormalCastCtrls, PerfectCastCtrls]
	}
else if (NeedSection = "Shake")
	{
	gosub, BuildShakeSection
	NewLists := [ShakeCtrls]
	}
else if (NeedSection = "Minigame")
	{
	gosub, BuildMinigameSection
	gosub, BuildColorManagerSection
	NewLists := [MgAllCtrls, CMCtrls]
	}
else if (NeedSection = "Utilities")
	{
	gosub, BuildUtilitiesSection
	NewLists := [UtilCtrls]
	}
else if (NeedSection = "Totem")
	{
	gosub, BuildTotemSection
	NewLists := [TotemCtrls]
	}
else if (NeedSection = "Aquarium")
	{
	gosub, BuildAquariumSection
	NewLists := [AquariumCtrls]
	}
else if (NeedSection = "Keeper")
	{
	gosub, BuildKeeperSection
	NewLists := [KeeperCtrls]
	}
else if (NeedSection = "Webhook")
	{
	gosub, BuildWebhookSection
	NewLists := [WebhookCtrls]
	}
else if (NeedSection = "Faq")
	{
	gosub, BuildFaqSection
	NewLists := [FaqCtrls]
	}
else if (NeedSection = "About")
	{
	gosub, BuildAboutSection
	NewLists := [AboutCtrls]
	}
else if (NeedSection = "Versions")
	{
	gosub, BuildVersionsSection
	NewLists := [VersionsCtrls]
	}
else if (NeedSection = "ReadThis")
	{
	gosub, BuildReadThisSection
	NewLists := [ReadThisCtrls]
	}
else
	return

for i, lst in NewLists
	{
	FixCardBrushes(lst)
	SnapshotBase(lst)
	for j, h in lst
		AllManaged.Push(h)
	}
tk := ThemedMark + 1
tn := ThemedCtrls.MaxIndex()
while (tk <= tn)
	{
	DllCall("uxtheme\SetWindowTheme", "Ptr", ThemedCtrls[tk], "Str", "DarkMode_Explorer", "Ptr", 0)
	tk++
	}
if (NeedSection = "Minigame")
	gosub, RefreshControlModes
if (NeedSection = "Cast")
	gosub, ApplyCastModeLocks
return

RepaintGui:
DllCall("RedrawWindow", "Ptr", GuiHwnd, "Ptr", 0, "Ptr", 0, "UInt", 0x0185)
return

RefreshRunChip:
gosub, SyncRunKeys
if (!hRunStatus)
	return
if (MacroRunning)
	{
	SpecialBrushes[hRunStatus] := {brush: hBrushGreen, text: 0x101010}
	GuiControl, 1:, RunStatusText, ●  Running
	}
else
	{
	SpecialBrushes[hRunStatus] := {brush: hBrushPanel, text: ColorMutedBGR}
	GuiControl, 1:, RunStatusText, ●  Idle
	}
DllCall("RedrawWindow", "Ptr", hRunStatus, "Ptr", 0, "Ptr", 0, "UInt", 0x0005)
return

;====================================================================================================;

BuildGeneralSection:

hC := AddPanel(CARDX, 120, CARDW, 152)
GeneralCtrls.Push(hC)
hC := AddPanel(CARDX, 282, CARDW, 168)
GeneralCtrls.Push(hC)
hC := AddPanel(CARDX, 460, CARDW, 152)
GeneralCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y130 w%TXW% h16 HwndhL, HOTKEYS & WINDOW
GeneralCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 152

GeneralHotDefs := [ ["Start/Stop key","StartStopKeyCtrl",StartStopKey]
	, ["Reload key","ReloadKeyCtrl",ReloadKey]
	, ["Exit key","ExitKeyCtrl",ExitKey] ]
for i, d in GeneralHotDefs
	{
	lbl := d[1]
	var := d[2]
	val := d[3]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	GeneralCtrls.Push(hL)
	Gui, Add, Hotkey, x%IX% y%Y% w%IW% h20 v%var% HwndhC, %val%
	GeneralCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Y += RH
	}

Gui, Font, s9 c%ColorText%, Segoe UI
aotChk := GuiAlwaysOnTop ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vGuiAlwaysOnTop %aotChk% gToggleAlwaysOnTop HwndhC, Window always on top
GeneralCtrls.Push(hC)
Y += 22

keepChk := GuiKeepOpen ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% vGuiKeepOpen %keepChk% gToggleKeepOpen HwndhC, Always open after pressing Start
GeneralCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y292 w%TXW% h16 HwndhL, AUTOMATIC GAME SETUP
GeneralCtrls.Push(hL)
Gui, Font, s8 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%DX% y292 w%DW% h16 Center HwndhL, delay ms
GeneralCtrls.Push(hL)

Y := 314
GeneralBoolDefs := [ ["Auto-lower graphics","AutoLowerGraphics","AutoGraphicsDelay"]
                   , ["Auto-zoom camera","AutoZoomInCamera","AutoZoomDelay"]
                   , ["Auto-enable camera mode","AutoEnableCameraMode","AutoCameraDelay"]
                   , ["Auto-look down","AutoLookDownCamera","AutoLookDelay"]
                   , ["Auto-blur camera","AutoBlurCamera","AutoBlurDelay"] ]

Gui, Font, s9 c%ColorText%, Segoe UI
for i, d in GeneralBoolDefs
	{
	lbl := d[1]
	var := d[2]
	dvar := d[3]
	val := %var%
	chk := val ? "Checked" : ""
	Gui, Add, CheckBox, x%CX% y%Y% w300 h20 c%ColorText% v%var% %chk% gQueueAutoSave HwndhC, %lbl%
	GeneralCtrls.Push(hC)
	Gui, Add, Edit, x%DX% y%Y% w%DW% h20 v%dvar% gQueueAutoSave HwndhD +Number, % %dvar%
	GeneralCtrls.Push(hD)
	ThemedCtrls.Push(hD)
	Y += RH
	}

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y470 w%TXW% h16 HwndhL, RECOVERY
GeneralCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 492
GeneralNumDefs := [ ["Restart delay (ms)","RestartDelay"], ["Re-equip after N failed casts","UnstickAfter"] ]
for i, d in GeneralNumDefs
	{
	lbl := d[1]
	var := d[2]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	GeneralCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	GeneralCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Y += RH
	}

GeneralKeyDefs := [ ["Rod hotbar slot key","RodSlotKey"
	, "The hotbar key your fishing rod sits on.`n`nUsed to un-equip and re-equip the rod when a`ncast gets stuck on the ground."]
	, ["Equipment bag key","BagSlotKey"
	, "The hotbar key for your equipment bag.`n`nIf set, the macro switches to this and back to`nthe rod to un-stick a cast. Leave blank to just`npress the rod key twice instead."] ]

for i, d in GeneralKeyDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[3]
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	GeneralCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC, % %var%
	GeneralCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	GeneralCtrls.Push(hQ)
	IconTips[hQ] := hint
	Y += RH
	}

return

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

;====================================================================================================;

BuildShakeSection:

hC := AddPanel(CARDX, 120, CARDW, 88)
ShakeCtrls.Push(hC)
hC := AddPanel(CARDX, 218, CARDW, 192)
ShakeCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y130 w%TXW% h16 HwndhL, MODE
ShakeCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 152
Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Shake mode:
ShakeCtrls.Push(hL)
ShakeModeChoice := (ShakeMode = "Disabled") ? 2 : 1
Gui, Add, DropDownList, x%IX% y%Y% w%IW% h100 vShakeMode Choose%ShakeModeChoice% HwndhC, Navigation|Disabled
ShakeCtrls.Push(hC)
ThemedCtrls.Push(hC)
Y += RH

Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, In-game navigation key:
ShakeCtrls.Push(hL)
Gui, Add, Edit, x%IX% y%Y% w%IW% h20 vNavigationKey HwndhC, %NavigationKey%
ShakeCtrls.Push(hC)
ThemedCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y228 w%TXW% h16 HwndhL, SEARCH AREA
ShakeCtrls.Push(hL)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI

Y := 250
ShakeAreaDefs := [ ["Navigation failsafe (s)","NavigationShakeFailsafe"]
                 , ["Navigation spam delay (ms)","NavigationSpamDelay"]
                 , ["Search area left (%)","ShakeAreaLeftPct"]
                 , ["Search area right (%)","ShakeAreaRightPct"]
                 , ["Search area top (%)","ShakeAreaTopPct"]
                 , ["Search area bottom (%)","ShakeAreaBottomPct"] ]
for i, d in ShakeAreaDefs
	{
	lbl := d[1]
	var := d[2]
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, %lbl%:
	ShakeCtrls.Push(hL)
	Gui, Add, Edit, x%IX% y%Y% w%IW% h20 v%var% gQueueAutoSave HwndhC +Number, % %var%
	ShakeCtrls.Push(hC)
	ThemedCtrls.Push(hC)
	Y += RH
	}

return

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
IconTips[hQ] := "Extra behaviour for rods with their own`nmechanics.`n`nUse the DEFAULT rod skin. Other skins`nchange how the bar looks and break detection.`n`nSPLITBRANCH TWIG - clicks one of the two fish`nwhen the rod asks you to choose. The minigame`nitself is unchanged.`n`nSTELLARWAVE MELODY - clicks the zodiac signs on`nthe bar in the order shown above it, then reels`nas normal. Keep the cursor free (no shift lock`nor first person).`n`nBLACK FAIRY - presses the Special action key`nwhen the knife needle reaches the star. Reels`nas normal.`n`nRECORDBREAKER - presses the Special action key`nwhen the needle crosses the yellow part. Reels`nas normal."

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

RodKeyDefs := [ ["fairy","FairyKeyMs","FairyKeyChanged"
	, "Presses this many milliseconds earlier.`n`nRaise it if the needle stops after the star,`nlower it if it stops before."
	, "FairyKey", "FairyKeySel"]
	, ["record","RecordKeyMs","RecordKeyChanged"
	, "Presses this many milliseconds earlier.`n`nRaise it if the needle stops after the yellow`npart, lower it if it stops before."
	, "RecordKey", "RecordKeySel"] ]
for RkI, RkD in RodKeyDefs
	{
	RkName := RkD[1]
	RkVar := RkD[2]
	RkLbl := RkD[3]
	RkKeyVar := RkD[5]
	RkKeyLbl := RkD[6]
	MgBlockOpen(RkName, 204, 50 + RH)
	Y := 219
	Gui, Add, Text, x%CX% y%Y% w%LW% h20 HwndhL, Special action key:
	MgAdd(RkName, hL)
	SpecialBrushes[hL] := {brush: hBrushCard, text: ColorYellowBGR}
	RkKeyPick := RodKeyIndex(%RkKeyVar%)
	Gui, Add, DropDownList, x%IX% y%Y% w%IW% h140 v%RkKeyVar% g%RkKeyLbl% Choose%RkKeyPick% HwndhC, Shift|Ctrl|Alt|Space|F
	MgAdd(RkName, hC)
	ThemedCtrls.Push(hC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%Y% w16 h20 Center +0x100 +0x200 HwndhQ, ?
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	MgAdd(RkName, hQ)
	IconTips[hQ] := "The key DeepFish presses for this rod.`n`nIt must be the same key as Special Action Keybind`nin the Fisch settings (Shift unless you changed it)."
	Y += RH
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
;====================================================================================================;
;====================================================================================================;

BuildUtilitiesSection:

Gui, Font, s13 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w%CARDW% h30 HwndhUH, Fishing Utilities
UtilCtrls.Push(hUH)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y152 w%CARDW% h18 HwndhUS, Extras that run alongside fishing. Turn one on and open it to set it up.
UtilCtrls.Push(hUS)
SpecialBrushes[hUS] := {brush: hBrushBG, text: ColorMutedBGR}

UtilRowDefs := [ ["Auto Totem","UtilTotemOn","UtilTotemToggle","UtilOpenTotem"]
	, ["Auto Aquarium","UtilAquariumOn","UtilAquariumToggle","UtilOpenAquarium"]
	, ["Auto Keeperbound Recharge","UtilKeeperOn","UtilKeeperToggle","UtilOpenKeeper"]
	, ["Discord Webhook","UtilWebhookOn","UtilWebhookToggle","UtilOpenWebhook"] ]

UtilRowY := 180
for i, d in UtilRowDefs
	{
	lbl := d[1]
	cvar := d[2]
	ctog := d[3]
	copen := d[4]
	hC := AddPanel(CARDX, UtilRowY, CARDW, 54)
	UtilCtrls.Push(hC)
	Gui, Font, s10 Bold c%ColorText%, Segoe UI
	UtilLblY := UtilRowY + 17
	Gui, Add, Text, x%CX% y%UtilLblY% w240 h20 HwndhC, %lbl%
	UtilCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
	Gui, Font, s9 Norm c%ColorText%, Segoe UI
	if (cvar = "UtilTotemOn")
		uchk := TotemAuto ? "Checked" : ""
	else if (cvar = "UtilAquariumOn")
		uchk := AquariumAuto ? "Checked" : ""
	else if (cvar = "UtilKeeperOn")
		uchk := KeeperAuto ? "Checked" : ""
	else
		uchk := WebhookOn ? "Checked" : ""
	Gui, Add, CheckBox, x572 y%UtilLblY% w58 h20 c%ColorText% v%cvar% %uchk% g%ctog% HwndhC, On
	UtilCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
	UtilBtnY := UtilRowY + 13
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x642 y%UtilBtnY% w86 h28 Center +0x100 +0x200 g%copen% HwndhC, Open
	UtilCtrls.Push(hC)
	SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
	RoundCtrl(hC, 86, 28, 7)
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	UtilRowY += 64
	}

UtilNoteY := UtilRowY + 4
Gui, Font, s8 c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CARDX% y%UtilNoteY% w%CARDW% h48 HwndhC, More add-ons will appear here as they are added.`nAuto Totem only works in a private server.`nTotem and Aquarium both turn camera mode off - it hides the UI they read.
UtilCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorMutedBGR}
Gui, Font, s9 c%ColorMuted%, Segoe UI

return

UtilTotemToggle:
GuiControlGet, UtilTotemOn, 1:, UtilTotemOn
TotemAuto := UtilTotemOn
GuiControl, 1:, TotemAuto, %UtilTotemOn%
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

UtilWebhookToggle:
GuiControlGet, UtilWebhookOn, 1:, UtilWebhookOn
WebhookOn := UtilWebhookOn
GuiControl, 1:, WebhookOn, %UtilWebhookOn%
gosub, ShowSection
gosub, QueueAutoSave
return

UtilOpenTotem:
TargetSection := "Totem"
gosub, ShowSection
return

UtilAquariumToggle:
GuiControlGet, UtilAquariumOn, 1:, UtilAquariumOn
AquariumAuto := UtilAquariumOn
GuiControl, 1:, AquariumAuto, %UtilAquariumOn%
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

UtilOpenAquarium:
TargetSection := "Aquarium"
gosub, ShowSection
return

UtilKeeperToggle:
GuiControlGet, UtilKeeperOn, 1:, UtilKeeperOn
KeeperAuto := UtilKeeperOn
GuiControl, 1:, KeeperAuto, %UtilKeeperOn%
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

UtilOpenKeeper:
TargetSection := "Keeper"
gosub, ShowSection
return

UtilOpenWebhook:
TargetSection := "Webhook"
gosub, ShowSection
return

UtilBack:
TargetSection := "Utilities"
gosub, ShowSection
return

;====================================================================================================;

BuildKeeperSection:

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w220 h18 +0x100 gUtilBack HwndhC, <  Fishing Add-ons
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorAccentBGR}

hC := AddPanel(CARDX, 140, CARDW, 50)
KeeperCtrls.Push(hC)
Gui, Font, s11 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y155 w300 h20 HwndhC, Auto Keeperbound Recharge
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
KBchk := KeeperAuto ? "Checked" : ""
Gui, Add, CheckBox, x572 y155 w58 h20 c%ColorText% vKeeperAuto %KBchk% gKeeperAutoChanged HwndhC, On
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x642 y151 w86 h28 Center +0x100 +0x200 gUtilBack HwndhC, Hide
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 86, 28, 7)

; ---- the gamepass requirement, stated up front ----
hC := AddPanel(CARDX, 196, CARDW, 58)
KeeperCtrls.Push(hC)
Gui, Font, s9 Bold cFFC24B, Segoe UI
Gui, Add, Text, x%CX% y206 w620 h18 HwndhC, Requires the ENCHANT ANYWHERE gamepass - without it this does nothing.
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0x4BC2FF}
Gui, Add, Text, x%CX% y226 w620 h18 HwndhC, You MUST manually recharge ONCE before starting the macro.
KeeperCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0x4BC2FF}
Gui, Font, s9 Norm c%ColorText%, Segoe UI

hC := AddPanel(CARDX, 260, CARDW, 278)
KeeperCtrls.Push(hC)
KeeperBodyCtrls.Push(hC)

KbFieldDefs := [ ["Every (catches)","KeeperEveryCatches","num"
	, "How many catches between recharges.`n`nA Keeperbound rod loses about 0.2% power per`ncatch, so 50 catches is roughly 10% lost."]
	, ["Recharges per trip","KeeperRecharges","num"
	, "How many times to enchant in one visit.`n`nEach one refills about 5% power, so two`nrecharges covers the drain from 50 catches."]
	, ["Relic hotbar key","KeeperRelicKey","str"
	, "The hotbar number your Enchant Relic sits on.`n`nPut the relic in a hotbar slot and type that`nnumber here."]
	, ["Inventory key","KeeperInvKey","str"
	, "The key that opens the inventory.`n`nG in Fisch - the game prints Press (G) To Open`nabove the hotbar."]
	, ["Between relics (ms)","KeeperBetweenDelay","num"
	, "Pause between one enchant and the next.`n`nToo quick and the game only registers the`nfirst one, so keep this around 2000."]
	, ["Step delay (ms)","KeeperStepDelay","num"
	, "Pause after each click, so the game keeps up."]
	, ["Menu delay (ms)","KeeperOpenDelay","num"
	, "Pause after opening or closing the inventory."] ]

KbY := 266
for i, d in KbFieldDefs
	{
	lbl := d[1]
	var := d[2]
	hint := d[4]
	Gui, Add, Text, x%CX% y%KbY% w%LW% h20 HwndhKC, %lbl%:
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorTextBGR}
	if (d[3] = "num")
		Gui, Add, Edit, x%IX% y%KbY% w%IW% h20 v%var% gQueueAutoSave HwndhKC +Number, % %var%
	else
		Gui, Add, Edit, x%IX% y%KbY% w%IW% h20 v%var% gQueueAutoSave HwndhKC, % %var%
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	ThemedCtrls.Push(hKC)
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	Gui, Add, Text, x%QX% y%KbY% w16 h20 Center +0x100 +0x200 HwndhKQ, ?
	Gui, Font, s9 Norm c%ColorText%, Segoe UI
	KeeperCtrls.Push(hKQ)
	KeeperBodyCtrls.Push(hKQ)
	SpecialBrushes[hKQ] := {brush: hBrushCard, text: ColorAccentBGR}
	IconTips[hKQ] := hint
	KbY += 22
	}

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
KbSecY := KbY + 2
Gui, Add, Text, x%CX% y%KbSecY% w400 h16 HwndhKC, BUTTON POSITIONS
KeeperCtrls.Push(hKC)
KeeperBodyCtrls.Push(hKC)
SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
KbY := KbSecY + 18

KbPosDefs := [ ["Enchant Rod", "KbEnchantSpot", "KeeperPickEnchant", "KeeperClearEnchant"]
	, ["Confirm", "KbConfirmSpot", "KeeperPickConfirm", "KeeperClearConfirm"] ]
for i, d in KbPosDefs
	{
	plbl := d[1]
	pvar := d[2]
	pset := d[3]
	pclr := d[4]
	Gui, Add, Text, x%CX% y%KbY% w120 h20 HwndhKC, %plbl%:
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorTextBGR}
	Gui, Font, s8 c%ColorMuted%, Segoe UI
	Gui, Add, Text, x330 y%KbY% w224 h20 +0x200 v%pvar% HwndhKC, -
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}
	Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
	KbBtnY := KbY - 2
	Gui, Add, Text, x562 y%KbBtnY% w96 h24 Center +0x100 +0x200 g%pset% HwndhKC, Set
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorAccentBGR}
	RoundCtrl(hKC, 96, 24, 6)
	Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
	Gui, Add, Text, x666 y%KbBtnY% w62 h24 Center +0x100 +0x200 g%pclr% HwndhKC, Clear
	KeeperCtrls.Push(hKC)
	KeeperBodyCtrls.Push(hKC)
	SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}
	RoundCtrl(hKC, 62, 24, 6)
	Gui, Font, s9 Norm c%ColorText%, Segoe UI
	KbY += 26
	}

Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
KbStatY := KbY + 2
Gui, Add, Text, x%CX% y%KbStatY% w520 h20 vKbStatLine HwndhKC, Idle.
KeeperCtrls.Push(hKC)
KeeperBodyCtrls.Push(hKC)
SpecialBrushes[hKC] := {brush: hBrushCard, text: ColorMutedBGR}

return

KeeperAutoChanged:
GuiControlGet, KeeperAuto, 1:, KeeperAuto
GuiControl, 1:, UtilKeeperOn, % (KeeperAuto ? 1 : 0)
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

KeeperRefreshSpots:
if (Round(KeeperEnchantX) > 0 and Round(KeeperEnchantY) > 0)
	KbTxt := "set to " . Round(KeeperEnchantX) . ", " . Round(KeeperEnchantY)
else
	KbTxt := "not set - found by looking"
GuiControl, 1:, KbEnchantSpot, %KbTxt%
if (Round(KeeperConfirmX) > 0 and Round(KeeperConfirmY) > 0)
	KbTxt := "set to " . Round(KeeperConfirmX) . ", " . Round(KeeperConfirmY)
else
	KbTxt := "not set - found by looking"
GuiControl, 1:, KbConfirmSpot, %KbTxt%
return

KeeperClearEnchant:
KeeperEnchantX := 0
KeeperEnchantY := 0
gosub, KeeperRefreshSpots
gosub, QueueAutoSave
return

KeeperClearConfirm:
KeeperConfirmX := 0
KeeperConfirmY := 0
gosub, KeeperRefreshSpots
gosub, QueueAutoSave
return

KeeperPickEnchant:
KbPickWhat := "enchant"
KbPickMsg := "Press U over the ""Enchant Rod"" button        (open your inventory first)`nEsc to cancel"
gosub, KeeperPickPos
return

KeeperPickConfirm:
KbPickWhat := "confirm"
KbPickMsg := "Press U over the ""Confirm"" button        (press Enchant Rod first)`nEsc to cancel"
gosub, KeeperPickPos
return

KeeperPickPos:
Gui, Hide
Sleep 250
CoordMode, Mouse, Screen
CoordMode, ToolTip, Screen
KbPickCancel := false
KbPx := 0
KbPy := 0
Loop
	{
	if GetKeyState("Escape", "P")
		{
		KbPickCancel := true
		break
		}
	if GetKeyState("u", "P")
		{
		MouseGetPos, KbPx, KbPy
		while GetKeyState("u", "P")
			Sleep 20
		break
		}
	MouseGetPos, KbMx, KbMy
	ToolTip, %KbPickMsg%, % KbMx + 26, % KbMy + 30, 20
	Sleep 25
	}
ToolTip, , , , 20
CoordMode, Mouse, Client
CoordMode, ToolTip, Relative
if (!KbPickCancel)
	{
	if (!RobloxHwnd or !WinExist("ahk_id " . RobloxHwnd))
		{
		WinGet, RobloxHwnd, ID, ahk_exe RobloxPlayerBeta.exe
		if (!RobloxHwnd)
			WinGet, RobloxHwnd, ID, Roblox
		}
	if (!RobloxHwnd)
		{
		msgbox, 4144, DeepFish, Could not find the Roblox window, so that position cannot be saved.`n`nStart Roblox first, then set the positions again.
		Gui, Show
		TargetSection := "Keeper"
		gosub, ShowSection
		gosub, KeeperRefreshSpots
		return
		}
	VarSetCapacity(KbPt, 8, 0)
	NumPut(KbPx, KbPt, 0, "Int")
	NumPut(KbPy, KbPt, 4, "Int")
	DllCall("ScreenToClient", "Ptr", RobloxHwnd, "Ptr", &KbPt)
	KbCliX := NumGet(KbPt, 0, "Int")
	KbCliY := NumGet(KbPt, 4, "Int")
	VarSetCapacity(KbRc, 16, 0)
	DllCall("GetClientRect", "Ptr", RobloxHwnd, "Ptr", &KbRc)
	KbCw := NumGet(KbRc, 8, "Int")
	KbCh := NumGet(KbRc, 12, "Int")
	if (KbCliX < 0 or KbCliY < 0 or KbCliX >= KbCw or KbCliY >= KbCh)
		{
		msgbox, 4144, DeepFish, That spot is outside the Roblox window, so it was not saved.`n`nThe game window is %KbCw% x %KbCh%, and you picked %KbCliX%`, %KbCliY% inside it.`n`nPut Roblox on the screen you macro on, open your inventory there, and pick the button on that same screen.
		Gui, Show
		TargetSection := "Keeper"
		gosub, ShowSection
		gosub, KeeperRefreshSpots
		return
		}
	if (KbPickWhat = "enchant")
		{
		KeeperEnchantX := KbCliX
		KeeperEnchantY := KbCliY
		}
	else
		{
		KeeperConfirmX := KbCliX
		KeeperConfirmY := KbCliY
		}
	gosub, QueueAutoSave
	}
Gui, Show
TargetSection := "Keeper"
gosub, ShowSection
gosub, KeeperRefreshSpots
return

KeeperStatusTick:
if (KbBusy)
	KbLine := "Running now - " . KbStatus . "..."
else if (!KeeperAuto)
	KbLine := "Off."
else if (KeeperRelicKey = "")
	KbLine := "Set a relic hotbar key to enable."
else if (!MacroRunning)
	KbLine := "Waiting for the macro to start."
else
	{
	KbLeft := Round(KeeperEveryCatches) - KbCatches
	if (KbLeft < 0)
		KbLeft := 0
	KbLine := KbLeft . " more catches until the next recharge."
	}
if (KbLastResult != "")
	KbLine .= "   Last: " . KbLastResult . "."
GuiControl, 1:, KbStatLine, %KbLine%
return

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

;====================================================================================================;

BuildTotemSection:

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w220 h18 +0x100 gUtilBack HwndhC, ‹  Fishing Add-ons
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushBG, text: ColorAccentBGR}

hC := AddPanel(CARDX, 140, CARDW, 54)
TotemCtrls.Push(hC)
Gui, Font, s11 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y157 w220 h20 HwndhC, Auto Totem
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
TAchk := TotemAuto ? "Checked" : ""
Gui, Add, CheckBox, x572 y157 w58 h20 c%ColorText% vTotemAuto %TAchk% gTotemAutoChanged HwndhC, On
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x642 y153 w86 h28 Center +0x100 +0x200 gUtilBack HwndhC, Hide
TotemCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 86, 28, 7)

; ---- body ----
hC := AddPanel(CARDX, 204, CARDW, 176)
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)

Gui, Font, s9 c%ColorText%, Segoe UI
TGchk := TotemGlobal ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y216 w400 h20 c%ColorText% vTotemGlobal %TGchk% gTotemGlobalChanged HwndhTC, Share Totem settings across all profiles
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
SpecialBrushes[hTC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%QX% y216 w16 h20 Center +0x100 +0x200 HwndhTC, ?
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
IconTips[hTC] := "ON  - one set of Totem settings shared by every`n      profile, stored in Settings.ini.`nOFF - each profile keeps its own."
Gui, Font, s9 Norm c%ColorText%, Segoe UI

TotemOptList := "None|Day|Night|Clearcast|Aurora|Starfall|Eclipse|Tempest|Windset|Smokescreen|Shiny|Sparkling|Mutation"

Gui, Add, Text, x%CX% y244 w160 h20 HwndhTC, Target Event 1:
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, DropDownList, x%IX% y242 w%IW% h240 vTotemSel1 gTotemSelChanged HwndhTC, %TotemOptList%
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
GuiControl, 1:ChooseString, TotemSel1, %TotemSel1%

Gui, Add, Text, x%CX% y272 w160 h20 HwndhTC, Target Event 2:
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, DropDownList, x%IX% y270 w%IW% h240 vTotemSel2 gTotemSelChanged HwndhTC, %TotemOptList%
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
GuiControl, 1:ChooseString, TotemSel2, %TotemSel2%

Gui, Add, Text, x%CX% y300 w160 h20 HwndhTC, Target Event 3:
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, DropDownList, x%IX% y298 w%IW% h240 vTotemSel3 gTotemSelChanged HwndhTC, %TotemOptList%
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
GuiControl, 1:ChooseString, TotemSel3, %TotemSel3%

Gui, Add, Text, x%CX% y330 w130 h20 HwndhTC, Check every (s):
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, Edit, x338 y328 w60 h20 vTotemPollSec gQueueAutoSave HwndhTC +Number, % TotemPollSec
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)
Gui, Add, Text, x420 y330 w110 h20 HwndhTC, Pop delay (ms):
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
Gui, Add, Edit, x536 y328 w60 h20 vTotemActDelay gQueueAutoSave HwndhTC +Number, % TotemActDelay
TotemCtrls.Push(hTC)
TotemBodyCtrls.Push(hTC)
ThemedCtrls.Push(hTC)

; ---- hotbar keys ----
hC := AddPanel(CARDX, 390, CARDW, 162)
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y400 w%TXW% h16 HwndhTotemKeyHdr, HOTBAR KEYS
TotemCtrls.Push(hTotemKeyHdr)
TotemBodyCtrls.Push(hTotemKeyHdr)
Gui, Font, s9 Norm c%ColorText%, Segoe UI
TotemKeyTop := 422

TotemRowNames := ["Sundial","Clearcast","Tempest","Windset","Smokescreen","Eclipse","Aurora","Starfall","Shiny","Sparkling","Mutation"]
TotemRowLabel := {Sundial: "Sundial (day/night)", Clearcast: "Clearcast (clears weather)"
	, Tempest: "Tempest (Rain)", Windset: "Windset (Windy)", Smokescreen: "Smokescreen (Foggy)"
	, Eclipse: "Eclipse", Aurora: "Aurora", Starfall: "Starfall"
	, Shiny: "Shiny", Sparkling: "Sparkling", Mutation: "Mutation"}
TotemLblH := {}
TotemEdtH := {}

for i, nm in TotemRowNames
	{
	kvar := "TotemKey" . nm
	lt := TotemRowLabel[nm]
	Gui, Add, Text, x%CX% y%TotemKeyTop% w260 h20 HwndhTL, %lt%
	TotemCtrls.Push(hTL)
	TotemBodyCtrls.Push(hTL)
	SpecialBrushes[hTL] := {brush: hBrushCard, text: ColorWhiteBGR}
	TotemLblH[nm] := hTL
	Gui, Add, Edit, x%IX% y%TotemKeyTop% w70 h20 v%kvar% gQueueAutoSave HwndhTE Limit6, % %kvar%
	TotemCtrls.Push(hTE)
	TotemBodyCtrls.Push(hTE)
	ThemedCtrls.Push(hTE)
	TotemEdtH[nm] := hTE
	}

; ---- status ----
hC := AddPanel(CARDX, 562, CARDW, 96)
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y572 w%TXW% h16 HwndhC, STATUS
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x%CX% y592 w%TXW% h36 vTotemStatusText HwndhC, ---
TotemCtrls.Push(hC)
TotemBodyCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Font, s8 c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y630 w%TXW% h28 HwndhTotemNote, Private servers only - totems cannot be used in public ones.`nCamera mode hides the weather icons, so it stays off while Auto Totem is on.
TotemCtrls.Push(hTotemNote)
TotemBodyCtrls.Push(hTotemNote)
SpecialBrushes[hTotemNote] := {brush: hBrushCard, text: ColorMutedBGR}
Gui, Font, s9 c%ColorMuted%, Segoe UI
TotemSelSanitize()
TotemListsRefresh()

return

;====================================================================================================;

TotemStatusTick:
if (TargetSection != "Totem")
	{
	SetTimer, TotemStatusTick, Off
	return
	}
if (!TotemAuto)
	TotemStat := "Auto Totem is off."
else if (TotemTime = "" and TotemWeather = "")
	TotemStat := "Waiting for the first check..."
else
	{
	TotemStat := "Time: " . (TotemTime = "" ? "?" : TotemTime)
	TotemStat .= "     Weather: " . (TotemWeather = "" ? "?" : TotemWeather)
	if (TotemEvents != "")
		TotemStat .= "     " . StrReplace(TotemEvents, "?", "unknown")
	TotemStat2 := TotemAssumeText()
	if (TotemStat2 != "")
		TotemStat2 := "Unknown icon = " . TotemStat2
	ct := TotemCoolText()
	if (ct != "")
		TotemStat2 .= (TotemStat2 = "" ? "" : "     ") . ct
	if (TotemStat2 != "")
		TotemStat .= "`n" . TotemStat2
	}
GuiControl, 1:, TotemStatusText, %TotemStat%
return

;====================================================================================================;

RefreshTotemKeys:
if (!TotemLblH)
	return
TotemNeed := {}
TotemNeedList := []
for i, sel in [TotemSel1, TotemSel2, TotemSel3]
	{
	if (sel = "" or sel = "None")
		continue
	if (sel = "Day" or sel = "Night")
		{
		TotemNeed["Sundial"] := 1
		continue
		}
	if (!TotemNeed.HasKey(sel))
		{
		TotemNeed[sel] := 1
		TotemNeedList.Push(sel)
		}
	if (sel = "Aurora" or sel = "Starfall" or sel = "Eclipse")
		TotemNeed["Sundial"] := 1
	}
TotemOrder := []
if (TotemNeed.HasKey("Sundial"))
	TotemOrder.Push("Sundial")
if (TotemNeed.HasKey("Clearcast"))
	TotemOrder.Push("Clearcast")
for i, nm in TotemNeedList
	{
	if (nm = "Sundial" or nm = "Clearcast")
		continue
	TotemOrder.Push(nm)
	}
RowY := TotemKeyTop
for i, nm in TotemRowNames
	{
	GuiControl, 1:Hide, % TotemLblH[nm]
	GuiControl, 1:Hide, % TotemEdtH[nm]
	}
for i, nm in TotemOrder
	{
	hL := TotemLblH[nm]
	hE := TotemEdtH[nm]
	SetBase(hL, CX, RowY)
	SetBase(hE, IX, RowY)
	if (TargetSection = "Totem" and TotemAuto)
		{
		GuiControl, 1:Show, %hL%
		GuiControl, 1:Show, %hE%
		}
	RowY += 24
	}
return

;====================================================================================================;

TotemSelChanged:
GuiControlGet, TotemSel1, 1:, TotemSel1
GuiControlGet, TotemSel2, 1:, TotemSel2
GuiControlGet, TotemSel3, 1:, TotemSel3
TotemSelSanitize()
TotemListsRefresh()
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

TotemGlobalChanged:
GuiControlGet, TotemGlobal, 1:, TotemGlobal
TGval := TotemGlobal ? 1 : 0
IniWrite, %TGval%, %SettingsFile%, Totem, Global
gosub, QueueAutoSave
return

;====================================================================================================;

TotemAutoChanged:
GuiControlGet, TotemAuto, 1:, TotemAuto
GuiControl, 1:, UtilTotemOn, % (TotemAuto ? 1 : 0)
gosub, RefreshCameraLock
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

RefreshCameraLock:
if (TotemAuto or AquariumAuto or KeeperAuto)
	{
	GuiControl, 1:Disable, AutoEnableCameraMode
	GuiControl, 1:Disable, AutoCameraDelay
	}
else
	{
	GuiControl, 1:Enable, AutoEnableCameraMode
	GuiControl, 1:Enable, AutoCameraDelay
	}
return

;====================================================================================================;

BuildWebhookSection:

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w220 h18 +0x100 gUtilBack HwndhWC, ‹  Fishing Add-ons
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushBG, text: ColorAccentBGR}

hC := AddPanel(CARDX, 140, CARDW, 54)
WebhookCtrls.Push(hC)
Gui, Font, s11 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CX% y157 w240 h20 HwndhWC, Discord Webhook
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
WEchk := WebhookOn ? "Checked" : ""
Gui, Add, CheckBox, x572 y157 w58 h20 c%ColorText% vWebhookOn gWebhookOnChanged %WEchk% HwndhWC, On
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x642 y153 w86 h28 Center +0x100 +0x200 gUtilBack HwndhWC, Hide
WebhookCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hWC, 86, 28, 7)
Gui, Font, s9 Norm c%ColorText%, Segoe UI

hC := AddPanel(CARDX, 204, CARDW, 62)
WebhookCtrls.Push(hC)
WebhookBodyCtrls.Push(hC)
Gui, Add, Text, x%CX% y218 w160 h20 HwndhWC, Webhook URL:
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Add, Edit, x%CX% y238 w%TXW% h20 vWebhookURL gQueueAutoSave HwndhWC, % WebhookURL
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
ThemedCtrls.Push(hWC)

hC := AddPanel(CARDX, 276, CARDW, 226)
WebhookCtrls.Push(hC)
WebhookBodyCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y286 w%TXW% h16 HwndhWC, NOTIFICATIONS
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
Gui, Font, s9 Norm c%ColorText%, Segoe UI

Gui, Add, Text, x%CX% y310 w240 h20 HwndhWC, Status report every (min):
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Add, Edit, x%IX% y310 w70 h20 vWebhookSummaryMin gQueueAutoSave HwndhWC +Number, % WebhookSummaryMin
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
ThemedCtrls.Push(hWC)

Gui, Add, Text, x%CX% y336 w240 h20 HwndhWC, Alert if no catch for (min):
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}
Gui, Add, Edit, x%IX% y336 w70 h20 vWebhookStallMin gQueueAutoSave HwndhWC +Number, % WebhookStallMin
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
ThemedCtrls.Push(hWC)

WAchk := WebhookOnAlert ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y368 w%TXW% h20 c%ColorText% vWebhookOnAlert gQueueAutoSave %WAchk% HwndhWC, Send alerts (stopped, stalled, re-equip)
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}

WCchk := WebhookOnCatch ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y392 w%TXW% h20 c%ColorText% vWebhookOnCatch gQueueAutoSave %WCchk% HwndhWC, Send a message for every catch
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}

WSchk := WebhookShot ? "Checked" : ""
Gui, Add, CheckBox, x%CX% y416 w%TXW% h20 c%ColorText% vWebhookShot gQueueAutoSave %WSchk% HwndhWC, Attach a screenshot to status reports
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorTextBGR}

Gui, Font, s8 c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y440 w%TXW% h28 HwndhWC, Captures the whole screen. It shows your username, level`nand cash, and is deleted right after it is sent.
WebhookCtrls.Push(hWC)
WebhookBodyCtrls.Push(hWC)
SpecialBrushes[hWC] := {brush: hBrushCard, text: ColorMutedBGR}

Gui, Font, s9 Norm c%ColorText%, Segoe UI
Gui, Add, Button, x%CX% y470 w170 h26 gWebhookTest HwndhWebhookTestBtn, Send test message
WebhookCtrls.Push(hWebhookTestBtn)
WebhookBodyCtrls.Push(hWebhookTestBtn)
ThemedCtrls.Push(hWebhookTestBtn)
Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
return

;====================================================================================================;

WebhookOnChanged:
GuiControlGet, WebhookOn, 1:, WebhookOn
GuiControl, 1:, UtilWebhookOn, % (WebhookOn ? 1 : 0)
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

WebhookTest:
GuiControlGet, WebhookURL, 1:, WebhookURL
if (WebhookURL = "")
	{
	msgbox, 4144, DeepFish, Enter a webhook URL first.
	return
	}
WhF := WhField("Status", "Test message", true)
WhF .= "," . WhField("Runtime", "0h 0m", true)
WhJ := WhBuildJson("DeepFish connected", "If you can read this, the webhook is working.", 3066993, WhF, "DeepFish")
if (WhPost(WhJ))
	msgbox, 4160, DeepFish, Test message sent.
else
	msgbox, 4144, DeepFish, Could not send. Check the URL is a full Discord webhook link and that you are online.
return

;====================================================================================================;

BuildFaqSection:

Gui, Font, s13 Bold c%ColorText%, Segoe UI
Gui, Add, Text, x%CARDX% y120 w%CARDW% h28 HwndhFaqHdr, Frequently Asked Questions
FaqCtrls.Push(hFaqHdr)

FaqTexts := []
FaqNames := ["General", "Cast", "Shake", "Minigame", "Special Rods", "Utilities"]
FaqT := ""
FaqT .= "Problems you can hit before the macro even starts fishing, in the order you usually hit them.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "1.  THE MACRO DOES NOTHING AT ALL`n`n"
FaqT .= "Right-click the DeepFish file and choose Run as administrator.`n`n"
FaqT .= "If Roblox, or anything else on your PC, is running with more permission than the macro, Windows quietly throws away every click and key press the macro sends. Nothing looks broken, the game just ignores it. Try this before you change any setting.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "2.  COULD NOT FIND THE ROBLOX GAME WINDOW`n`n"
FaqT .= "Open Roblox and join a game before you press Start.`n`n"
FaqT .= "If Roblox is already open, close it fully and open it again. The macro looks for the Roblox player window, so a Roblox page open in your browser does not count.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "3.  I PRESS START BUT IT DOES NOT FISH`n`n"
FaqT .= "The Start button does not start fishing by itself. It finds Roblox, brings it to the front, maximizes it and turns your Start/Stop key on. Press your Start/Stop key after that to begin.`n`n"
FaqT .= "If the DeepFish window disappears when you press Start, that is normal. Tick Always open after pressing Start in General if you would rather keep it on screen.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "4.  MY START, RELOAD OR EXIT KEY DOES NOTHING`n`n"
FaqT .= "Check the Start/Stop key, Reload key and Exit key in General match the keys you are pressing.`n`n"
FaqT .= "Programs like Discord, OBS, Nvidia or keyboard software can grab a key before the macro sees it. Pick a key nothing else uses, such as F6.`n`n"
FaqT .= "These keys work anywhere on your PC while the macro is armed, so avoid keys you type in chat.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "5.  THE COLOR PICKER OR DETECTION LANDS IN THE WRONG PLACE`n`n"
FaqT .= "Run Roblox in fullscreen. If that does not fix it, set Windows display scale to 100% (Settings > System > Display > Scale) and restart your PC.`n`n"
FaqT .= "Windows scaling above 100% makes the macro look at the wrong part of the screen, so colors get picked from the wrong spot and nothing is ever detected. If true fullscreen breaks detection on your PC, use windowed fullscreen instead.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "6.  IT BROKE AFTER I RESIZED OR MOVED ROBLOX`n`n"
FaqT .= "Stop the macro and start it again.`n`n"
FaqT .= "The macro measures the Roblox window when it starts. Switching fullscreen on or off, resizing the window or dragging it to another monitor while it is running leaves it looking at the old spot.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "7.  THE CAMERA SETUP STEPS MESS THINGS UP`n`n"
FaqT .= "Untick the Auto options you do not want in General > Automatic game setup, or raise the delay ms next to the step that fails.`n`n"
FaqT .= "Each step (lower graphics, zoom, camera mode, look down, blur) presses keys and moves the camera for you. On a slow PC the game may not keep up, and a bigger delay gives it time.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "8.  AUTO-ENABLE CAMERA MODE IS GREYED OUT`n`n"
FaqT .= "That is on purpose. It is locked off while Auto Totem, Auto Aquarium or Auto Keeperbound is turned on, because camera mode hides the game interface those features need to read.`n`n"
FaqT .= "With camera mode off, the rod is equipped with your Rod hotbar slot key, so make sure that key is set in General > Recovery.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "9.  THE MACRO FISHES WITHOUT A ROD IN MY HAND`n`n"
FaqT .= "Set Rod hotbar slot key in General > Recovery to the number your rod sits on.`n`n"
FaqT .= "When camera mode is off, that key is the only way the macro equips your rod.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "10.  MY SETTINGS KEEP RESETTING`n`n"
FaqT .= "Press Save, or tick Auto-save so every change is saved the moment you make it.`n`n"
FaqT .= "Settings are stored per profile, so also check the profile at the top of the window is the one you think you are on. Auto Aquarium and Auto Keeperbound settings are shared by every profile, and Auto Totem can be shared with Share Totem settings across all profiles.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "11.  A POPUP SAYS SOME SETTINGS WERE INVALID AND WERE RESET`n`n"
FaqT .= "A value in that profile file could not be read, so the macro put that one setting back to its default. The popup lists which ones. Set them again and press Save.`n`n"
FaqT .= "This usually happens after editing a profile file by hand.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "12.  A POPUP SAYS A FIELD CONTAINS AN INVALID NUMBER`n`n"
FaqT .= "One of the boxes has letters, spaces or symbols where only a number belongs. The popup lists which field. Fix it and save again. Nothing in that field was saved until you do.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "13.  I CANNOT NAME OR DELETE A PROFILE`n`n"
FaqT .= "Profile names cannot contain these characters: \ / : * ? < > | or double quotes.`n`n"
FaqT .= "The Default profile cannot be deleted, and neither can your only profile. Make another profile first.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "14.  THE DEEPFISH WINDOW COVERS THE GAME`n`n"
FaqT .= "Untick Window always on top in General.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "15.  MY GAME LAGS WHILE THE MACRO RUNS`n`n"
FaqT .= "Tick Auto-lower graphics in General, and close other heavy programs.`n`n"
FaqT .= "The macro reads the screen many times a second. A low frame rate in Roblox makes the minigame harder to follow, so lower graphics directly helps tracking.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "16.  I NEED HELP WITH SOMETHING NOT LISTED HERE`n`n"
FaqT .= "Ask in the Discord (link in About). Say which rod you are using, your screen resolution, and include a screenshot or short video of the problem.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqTexts.Push(FaqT)
FaqT := ""
FaqT .= "Problems with getting the rod into the water.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "1.  THE MACRO NEVER CASTS`n`n"
FaqT .= "Make sure your rod is in your hand. Set Rod hotbar slot key in General > Recovery so the macro can equip it itself.`n`n"
FaqT .= "Also check nothing is open on screen, such as your inventory, a shop or a dialog box. The cast click lands on that instead.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "2.  MY CASTS ARE TOO SHORT OR TOO FAR`n`n"
FaqT .= "Normal cast: change Hold rod cast duration (ms) in Cast. Higher casts further out, lower casts closer in.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "3.  IT STARTS SHAKING BEFORE THE BOBBER LANDS`n`n"
FaqT .= "Raise Wait for bobber delay (ms) in Cast. Laggy servers need a bigger delay.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "4.  PERFECT CAST NEVER LETS GO`n`n"
FaqT .= "Open the Color Manager (F9) and pick the green and white colors of the cast power bar again, or raise Green tolerance and White tolerance a little.`n`n"
FaqT .= "If the bar is never found it gives up after Fail timeout (s) and lets go anyway, so it will not hang forever.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "5.  PERFECT CAST LETS GO TOO EARLY OR TOO LATE`n`n"
FaqT .= "Change Release timing in Cast in steps of 0.5. Lower it if it lets go too late, raise it if it lets go too early.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "6.  PERFECT CAST LETS GO AT RANDOM MOMENTS`n`n"
FaqT .= "Lower Green tolerance and White tolerance. When they are too high, other white or green parts of the screen get mistaken for the cast bar.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "7.  MY ROD OR BOBBER GETS STUCK ON THE GROUND`n`n"
FaqT .= "Set Re-equip after N failed casts in General to 2, and fill in Rod hotbar slot key and Equipment bag key.`n`n"
FaqT .= "After that many failed casts the macro swaps to your equipment bag and back to the rod, which drops the stuck bobber. If you leave Equipment bag key blank it presses the rod key twice instead.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "8.  IT CASTS AGAIN BEFORE THE CATCH ANIMATION FINISHES`n`n"
FaqT .= "Raise Restart delay (ms) in General. Try 3000 and adjust from there.`n`n"
FaqT .= "This is the pause between finishing a catch and the next cast. Too short and the cast is wasted while the game is still showing the catch.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "9.  IT MAKES A STRAY CAST RIGHT AFTER A MINIGAME`n`n"
FaqT .= "First raise Restart delay (ms) in General.`n`n"
FaqT .= "If it still happens, the macro is probably mistaking something on screen for the minigame after it ends, then clicking. Stop the macro, press Test detection in Minigame with no minigame on screen, and lower Fish line tolerance or remove extra colors until nothing is detected.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqTexts.Push(FaqT)
FaqT := ""
FaqT .= "Problems between the cast and the minigame.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "1.  IT CASTS BUT NEVER SHAKES`n`n"
FaqT .= "Check Shake mode in Shake. Navigation uses the keyboard to press the shake button, and Disabled does not shake at all.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "2.  NAVIGATION MODE DOES NOTHING`n`n"
FaqT .= "Set In-game navigation key in Shake to the key Roblox uses to turn on UI navigation. It is backslash by default.`n`n"
FaqT .= "If you changed that key in your Roblox settings, the macro needs the same key.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "3.  SHAKING IS TOO SLOW AND THE FISH GETS AWAY`n`n"
FaqT .= "Lower Navigation spam delay (ms) in Shake.`n`n"
FaqT .= "Going too low can make the game miss inputs, so lower it a little at a time.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "4.  IT SHAKES FOREVER AND NEVER REACHES THE MINIGAME`n`n"
FaqT .= "Check the minigame is actually being detected (see the Minigame tab). The macro keeps shaking until it sees the minigame.`n`n"
FaqT .= "Navigation failsafe (s) in Shake sets how long it shakes before giving up and casting again.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqTexts.Push(FaqT)
FaqT := ""
FaqT .= "Problems once the reeling bar appears. Use Test detection in Minigame to see what the macro can see.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "1.  THE MINIGAME IS NEVER DETECTED`n`n"
FaqT .= "Stop the macro, press Test detection in Minigame, then cast and play a minigame yourself. It shows whether the bar and the fish line are being seen.`n`n"
FaqT .= "If they are not, open the Color Manager (F9) and pick the colors again while the minigame is on screen. Each color keeps a list, so if the bar looks different at night or while it fills, add that shade too.`n`n"
FaqT .= "Raise Fish line tolerance a little at a time if picking again does not help. Colors differ between rod skins, so a new rod often needs a fresh pick.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "2.  TEST DETECTION NEVER SHOWS THE ARROW`n`n"
FaqT .= "That is normal on many rods. The arrow is only a backup used when the bar itself cannot be seen, so the bar and fish line are what matter.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "3.  IT THINKS A MINIGAME IS ON SCREEN WHEN THERE IS NONE`n`n"
FaqT .= "Your tolerances are too high or a picked color matches scenery. Lower Fish line tolerance and Bar color tolerance, and remove any colors in the Color Manager that do not belong to the bar.`n`n"
FaqT .= "Check with Test detection while no minigame is on screen. Nothing should be detected.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "4.  THE BAR IS FOUND BUT DOES NOT FOLLOW THE FISH`n`n"
FaqT .= "Check Special rod in Minigame. It must match the rod you are holding, or set it to None for a normal rod.`n`n"
FaqT .= "Try Precision as the Detection mode. It needs the least tuning. Lines reads the edges of the bar instead of your colors, which helps if your colors keep failing.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "5.  THE BAR WOBBLES OR ROCKS AROUND THE FISH`n`n"
FaqT .= "Precision or Lines: raise Kd a little, then raise Stopping Distance if it still overshoots. Change one value at a time.`n`n"
FaqT .= "Near the fish the macro clicks rapidly on its own to hold the bar centered, so a small amount of fast clicking there is expected.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "6.  THE BAR SAILS PAST THE FISH`n`n"
FaqT .= "Raise Stopping Distance in Minigame. It starts braking sooner.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "7.  THE BAR CRAWLS AND NEVER REACHES THE FISH`n`n"
FaqT .= "Lower Stopping Distance, or raise Kp a little.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "8.  THE BAR FALLS BEHIND A FISH THAT MOVES FAST`n`n"
FaqT .= "Raise Kp a little. Raising Velocity Smoothing makes it react to direction changes sooner, but too high makes it jittery.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "9.  THE BAR GETS STUCK AGAINST ONE EDGE`n`n"
FaqT .= "Usually the steering is too weak to pull it back. Raise Stopping Distance first.`n`n"
FaqT .= "On Manual mode, change Side bar ratio and Side wait multiplier in Minigame.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "10.  THE BLUE BAR ON THE OVERLAY KEEPS CHANGING SIZE`n`n"
FaqT .= "When the bar gets pushed into the edge of the minigame, part of it is cut off, so it is measured smaller. Fix the steering first (see above) and the size usually settles.`n`n"
FaqT .= "A short size change right as a minigame starts or ends is normal.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "11.  MANUAL MODE WILL NOT TRACK PROPERLY`n`n"
FaqT .= "Manual needs tuning by hand, so try Precision first. If you stay on Manual, follow Quick rules in Minigame: Right values higher than Left, Unstable higher than Stable, every Division between 1.0 and 1.5, and change one value by about 15% at a time.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "12.  THE MINIGAME GIVES UP AND RECASTS`n`n"
FaqT .= "Minigame failsafe (s) in Minigame is the longest one minigame may last before the macro re-equips and casts again. Raise it if your fish take longer than 60 seconds.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "13.  SOME DETECTION MODES ARE MISSING`n`n"
FaqT .= "Special rods only list the modes that work with them. Set Special rod to None to see all three.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "14.  I MESSED UP MY MINIGAME SETTINGS`n`n"
FaqT .= "Press Restore defaults in Minigame. It resets the Minigame setup and every color in the Color Manager, so pick your colors again afterwards.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqTexts.Push(FaqT)
FaqT := ""
FaqT .= "Rods with their own mechanics. Pick the rod in Minigame > Special rod. Settings in yellow are specific to that rod.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "1.  I PICKED A SPECIAL ROD AND IT STILL DOES NOT WORK`n`n"
FaqT .= "Stop the macro and start it again after changing Special rod. Some rods watch a different part of the screen, and that is only measured when the macro starts.`n`n"
FaqT .= "Check you are holding the rod you picked. The wrong setting on the wrong rod steers badly.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "2.  CASTBOUND`n`n"
FaqT .= "Castbound finds the bar on its own. If it never picks up the bar on your screen, add the colors your screen shows under Extra colors on its Setup page: open the Color Manager, Pick from screen, and click the purple track first (also where it runs over bright scenery), then the purple sword marker. Bar colors only help if the bar looks very dark. Leave them all empty if it already works - empty means the built-in detection, unchanged. Clear this list in the Color Manager empties one again.`n`n"
FaqT .= "Its bar shrinks and grows during the fight. That is the rod, not a detection problem. If the bar rocks or overshoots, raise Stopping Distance.`n`n"
FaqT .= "The game freezes the minigame for about a second now and then. The macro holds steady until it moves again.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "3.  REMEMBRANCE`n`n"
FaqT .= "Set Rod state to Living or Departed to match your rod. Switching it fills in the right bar colors for that state.`n`n"
FaqT .= "The goal is to keep the bar on the white fish line and away from the black one. On Living, covering both only pauses progress. On Departed, covering both loses progress, so the bar steers clear of the black line even if it briefly leaves the white one.`n`n"
FaqT .= "The pink marker on the overlay shows where the macro sees the black line. Restart the macro after picking this rod.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "4.  PINIONS ARIA`n`n"
FaqT .= "The bar stays on the fish and catches every note it can without leaving it. It only leaves the fish for a note when the catch progress can afford the trip. Leave the note settings at their defaults unless you see one of these.`n`n"
FaqT .= "During a fight a line under the bar reads Pinions: progress NN% | reason. The reason tells you what to change:`n`n"
FaqT .= "- no note, while notes are visibly falling: detection. Check Note color in the Color Manager, then raise Note tolerance to 18-22 (above 25 the fish icon counts as a note).`n"
FaqT .= "- skip: progress NN%: the macro chose the fish over that note on purpose. Nothing to change. If fish are being LOST while the bar is away on a note, lower Note priority to 80 or 60.`n"
FaqT .= "- skip: too far: the note landed where the bar could not reach in time. No setting changes that.`n"
FaqT .= "- progress ?: the progress bar could not be read. Report it with your resolution and UI scale.`n`n"
FaqT .= "Resonance state (the fish locked to the bar, notes falling two at a time) is detected on its own: the bar then goes straight for every note until one is missed, and the status line reads resonance. Resonance hand-off (px) is how many pixels before a note lands the bar leaves for the next one; 50 is right for most people.`n`n"
FaqT .= "Notes are searched for across the Shake search area, so it must cover the whole minigame.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "5.  REQUIEM`n`n"
FaqT .= "If the reel keeps snapping, raise Min hold (ms) and Min release (ms). If the bar feels sluggish or falls behind, lower them.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "6.  NOISEFORM AND VERDANT OATH`n`n"
FaqT .= "Picking these rods fills in their colors for you. If detection is off afterwards, pick the colors again in the Color Manager.`n`n"
FaqT .= "Verdant Oath: only the green part of the bar counts. The macro keeps the fish line inside the green and off the wood at both ends, because touching the wood costs progress. Lines is the default. Precision is a backup: it finds the green by its color and the fish by Fish line color, which picking the rod fills in.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "7.  DARKHEART, LULLABY, DREAMBREAKER AND BELLONAS WARAXE`n`n"
FaqT .= "These only allow the detection modes that work with them. Use Lines, or Precision where it is offered, and tune Kp, Kd and Stopping Distance as usual.`n`n"
FaqT .= "Dreambreaker: a few seconds into the minigame the controls flip - the bar starts drifting right and clicking moves it left. The macro switches over by itself about 1.5 s after the bar starts moving. No right clicks are needed.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "8.  MIGUROD`n`n"
FaqT .= "MiguRod finds its bar on its own, so the bar colors do not matter for it. If the bar on the overlay looks wrong, that is worth reporting. The pale fish line is still matched by color, so pick that again in the Color Manager if the macro loses track of it.`n`n"
FaqT .= "The red exclamation marks slice the bar when they strike, which makes it shorter. That cannot really be avoided, so the macro does not try to dodge them and just keeps following the fish.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "9.  TRYHARD ROD`n`n"
FaqT .= "Finds its bar and fish line on its own. The bar turns dark red, almost the color of the track, whenever the fish is outside it - the macro still sees it and keeps chasing.`n`n"
FaqT .= "If the bar is never picked up on your screen, add the colors your screen shows under Extra colors on its Setup page (Color Manager, Pick from screen): the bar while the fish is inside it and while it is outside, then the dark marker above the bar if the fish is not found. Leave them empty if it already works - empty means the built-in detection, unchanged.`n`n"
FaqT .= "The bar is very small and the fish slips out easily. That is the rod, not a detection problem. If the bar rocks or overshoots, raise Stopping Distance.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "10.  HALIBUT HARPOON`n`n"
FaqT .= "Play minigame (on by default) sends the bar to the exclamation mark when it appears. Turn it off to keep the bar on the fish line the whole time.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "11.  STELLARWAVE MELODY`n`n"
FaqT .= "Finds its bar and fish on its own. While the zodiac signs are on the bar it clicks them in the order shown above the bar (the signs appear in that order) and keeps reeling in between; when they are gone it reels as normal.`n`n"
FaqT .= "Keep the mouse cursor free during fights: no shift lock, no first person, camera mode off. If the cursor cannot reach a sign the macro stops clicking for that cast and just reels.`n`n"
FaqT .= "Click the signs (on by default) can be turned off on its Setup page if the clicks make your fights worse.`n`n"
FaqT .= "Fast sign clicks (off by default) clicks each sign as soon as it appears, with a shorter click, so the signs go faster. Turn it off again if signs get missed or the wrong sign gets clicked.`n`n"
FaqT .= "Retry failed clicks (off by default) keeps trying a sign whose click did not go through, up to 3 more times a moment apart, and clicks a sign that does not look like the one it expects instead of stopping (not when several signs appeared at once). With it off there are fewer retries, and a sign that does not look right stops the sign clicks until the next signs appear. Turn it off if it starts clicking wrong signs.`n`n"
FaqT .= "Its bar and fish colors are under Stellarwave colors on its Setup page, filled in with the rod's own colors. Change them only if the bar or fish is not picked up on your screen: open the Color Manager, Pick from screen, and click that part in game. Empty a box to go back to the normal color.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "12.  BLACK FAIRY`n`n"
FaqT .= "Every few seconds a knife appears above the bar. The macro presses the Special action key when the needle reaches the star in the middle, and keeps reeling as normal the whole time. This rod only works with Lines.`n`n"
FaqT .= "Pick the Special action key on its Setup page. It must be the same key as Special Action Keybind in the Fisch settings, which is Shift unless you changed it.`n`n"
FaqT .= "If the needle keeps stopping after the star, raise Key timing (ms) on its Setup page. If it stops before the star, lower it. Numbers below zero work too.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "13.  RECORDBREAKER`n`n"
FaqT .= "A record appears above your character during the minigame. The macro presses the Special action key when the needle crosses the yellow part, and keeps reeling as normal the whole time. Picking this rod fills in its bar colors.`n`n"
FaqT .= "Pick the Special action key on its Setup page. It must be the same key as Special Action Keybind in the Fisch settings, which is Shift unless you changed it.`n`n"
FaqT .= "Leave the mouse alone during fights. A click on the record counts as a press, so the macro keeps the cursor beside it.`n`n"
FaqT .= "If the needle keeps stopping after the yellow part, raise Key timing (ms) on its Setup page. If it stops before, lower it.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqTexts.Push(FaqT)
FaqT := ""
FaqT .= "Problems with Auto Totem, Auto Aquarium, Auto Keeperbound and the Discord webhook. Turn each one on in Utilities first.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "1.  AUTO TOTEM DOES NOTHING`n`n"
FaqT .= "Totems only work in private servers. They cannot be used in public ones.`n`n"
FaqT .= "Pick a totem in Target Event 1, and fill in the hotbar key for that totem. Day and Night need your Sundial key.`n`n"
FaqT .= "You can pick up to three totems in Target Event 1, 2 and 3. They are tried in that order. Totems that clash are not offered in the other boxes: only one weather totem (Clearcast, Tempest, Windset or Smokescreen), only one surge (Shiny, Sparkling or Mutation), and no totems that need opposite times of day. Aurora and Starfall already make it Night and Eclipse makes it Day, so Night or Day cannot be picked next to them.`n`n"
FaqT .= "If the Totem page says no effect, the macro used that totem but the icons did not change, so it waits 3 minutes (1.5 minutes for a Sundial) before trying it again. Check that totem's hotbar key.`n`n"
FaqT .= "If it says unknown, an icon in the bottom right was not recognised. One that appears right after a totem is used counts as that totem.`n`n"
FaqT .= "Shiny and Sparkling show the same star icon, so only one of them can be picked.`n`n"
FaqT .= "Only one surge (Shiny, Sparkling or Mutation) can be up at a time, so a surge totem is not used while another surge is active.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "2.  AUTO TOTEM USES THE WRONG TOTEM OR MISREADS THE WEATHER`n`n"
FaqT .= "The macro reads the time and weather icons in the bottom right of your screen. Make sure nothing covers them.`n`n"
FaqT .= "Camera mode hides those icons, so it stays off while Auto Totem is on.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "3.  AUTO TOTEM USED A SUNDIAL I DID NOT PICK`n`n"
FaqT .= "That is on purpose. If a totem needs a different time of day, it uses a Sundial first and waits for the time to change.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "4.  MY ROD IS NOT BACK IN MY HAND AFTER A TOTEM`n`n"
FaqT .= "Set Rod hotbar slot key in General > Recovery. It is used to re-equip the rod after popping a totem.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "5.  AUTO TOTEM CHECKS TOO OFTEN OR NOT OFTEN ENOUGH`n`n"
FaqT .= "Change Check every (s). Pop delay (ms) is the wait after using a totem before it checks again.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "6.  AUTO AQUARIUM SAYS IT COULD NOT FIND THE FISH FOOD PANEL`n`n"
FaqT .= "The macro presses Aquariums at the top of the screen. Make sure that bar is visible and nothing is covering it. Camera mode hides it, so it stays off while this is on.`n`n"
FaqT .= "If the menu is slow to open on your PC, raise Menu delay (ms).`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "7.  AUTO AQUARIUM SKIPS SOME FISH FOOD`n`n"
FaqT .= "Raise Step delay (ms) so each press has time to register, and raise Scroll sweep (notches) if food far along the row is being missed. Cards per trip limits how many cards it handles.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "8.  AUTO AQUARIUM SPENDS TOO MUCH MONEY`n`n"
FaqT .= "Lower Buy limit per trip. Run every (minutes) controls how often it visits.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "9.  AUTO KEEPERBOUND DOES NOTHING`n`n"
FaqT .= "It needs the ENCHANT ANYWHERE gamepass. Without it the enchant button does nothing.`n`n"
FaqT .= "Put your Enchant Relic in a hotbar slot and type that number into Relic hotbar key.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "10.  AUTO KEEPERBOUND SAYS IT COULD NOT OPEN THE INVENTORY`n`n"
FaqT .= "Set Inventory key to the key that opens your inventory. It is G by default. Raise Menu delay (ms) if your inventory is slow to open.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "11.  AUTO KEEPERBOUND SAYS ENCHANT ROD DID NOTHING`n`n"
FaqT .= "Use Set under Button positions to show the macro exactly where the Enchant Rod and Confirm buttons are.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "12.  MY HOTBAR NUMBER KEYS STOPPED WORKING`n`n"
FaqT .= "The Enchant your Rod confirm box is probably still open. While it is open the game ignores number keys. Press Cancel on it. The macro closes it by itself before each recharge.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "13.  HOW MANY RECHARGES DO I NEED`n`n"
FaqT .= "A Keeperbound rod loses about 0.2% power per catch, and each recharge gives back about 5%. 50 catches drain about 10%, so set Recharges per trip to 2 if Every (catches) is 50.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "14.  THE WEBHOOK TEST SAYS IT COULD NOT SEND`n`n"
FaqT .= "Paste the full Discord webhook link into Webhook URL. It should start with https://discord.com/api/webhooks/. Check you are online.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "15.  I GET NO WEBHOOK MESSAGES`n`n"
FaqT .= "Turn the webhook On in Utilities and on its own page, and press Send test message to check the link works.`n`n"
FaqT .= "Catch messages need Send a message for every catch. Stopped and no-catch alerts need Send alerts. Status reports are sent every Status report every (min) minutes.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqT .= "16.  I DO NOT WANT MY NAME OR MONEY IN WEBHOOK SCREENSHOTS`n`n"
FaqT .= "Untick Attach a screenshot to status reports. The screenshot shows your whole screen, including your username, level and cash.`n`n"
FaqT .= "--------------------------------------------------------`n"
FaqTexts.Push(FaqT)

Gui, Font, s9 Bold c%ColorMuted%, Segoe UI
FaqTabH := []
FaqTabX := CARDX
for i, nm in FaqNames
	{
	Gui, Add, Text, x%FaqTabX% y152 w88 h28 Center +0x100 +0x200 vFaqTab%i% gFaqTabClick HwndhFT, %nm%
	RoundCtrl(hFT, 88, 28, 8)
	FaqTabH.Push(hFT)
	FaqCtrls.Push(hFT)
	FaqTabX += 93
	}

Gui, Font, s9 Norm cFFFFFF, Consolas
FaqStart := FaqTexts[1]
Gui, Add, Edit, x%CARDX% y186 w%CARDW% h314 ReadOnly VScroll +0x4 vFaqBox HwndhFaqBox, %FaqStart%
FaqCtrls.Push(hFaqBox)
ThemedCtrls.Push(hFaqBox)
SpecialBrushes[hFaqBox] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Font, s9 Norm c%ColorText%, Segoe UI
FaqTab := 1
gosub, FaqPaintTabs

return

FaqTabClick:
FaqTab := SubStr(A_GuiControl, 7) + 0
GuiControl, 1:, FaqBox, % FaqTexts[FaqTab]
gosub, FaqPaintTabs
return

FaqPaintTabs:
for i, h in FaqTabH
	{
	if (i = FaqTab)
		SpecialBrushes[h] := {brush: hBrushAccent, text: 0x101010}
	else
		SpecialBrushes[h] := {brush: hBrushBorder, text: ColorTextBGR}
	WinSet, Redraw, , ahk_id %h%
	}
return

;====================================================================================================;

BuildAboutSection:

hC := AddPanel(CARDX, 120, CARDW, 74)
AboutCtrls.Push(hC)

Gui, Font, s14 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x%CX% y132 w%TXW% h28 HwndhAbtHdr, 🐟 DeepFish BETA
AboutCtrls.Push(hAbtHdr)
SpecialBrushes[hAbtHdr] := {brush: hBrushCard, text: ColorAccentBGR}
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x%CX% y162 w%TXW% h18 HwndhAbtVer, Version 1.2.2  •  Made by Yato
AboutCtrls.Push(hAbtVer)
SpecialBrushes[hAbtVer] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 204, CARDW, 106)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y214 w%TXW% h16 HwndhAbtLinkHdr, LINKS
AboutCtrls.Push(hAbtLinkHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x%CX% y236 w%TXW% h20 +0x100 gOpenDiscord HwndhAbtDiscord, 💬  Discord  —  discord.gg/9dkmX6pAZd
AboutCtrls.Push(hAbtDiscord)
SpecialBrushes[hAbtDiscord] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Add, Text, x%CX% y258 w%TXW% h20 +0x100 gOpenYouTube HwndhAbtYouTube, ▶  YouTube  —  youtube.com/@yatoark
AboutCtrls.Push(hAbtYouTube)
SpecialBrushes[hAbtYouTube] := {brush: hBrushCard, text: 0xFFFFFF}
Gui, Add, Text, x%CX% y280 w%TXW% h20 +0x100 gOpenAsphalt HwndhAbtAsphalt, ▶  Original source  —  youtube.com/@AsphaltCake
AboutCtrls.Push(hAbtAsphalt)
SpecialBrushes[hAbtAsphalt] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 320, CARDW, 84)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y330 w%TXW% h16 HwndhAbtCredHdr, CREDITS
AboutCtrls.Push(hAbtCredHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
AboutCredits := "• Yato — Creator, design and development.`n"
AboutCredits .= "• AsphaltCake — Precision/Lines mode control method,`n"
AboutCredits .= "   adapted from IRUS IDIOTPROOF/IRUS COMET.`n"
Gui, Add, Text, x%CX% y352 w%TXW% h48 cFFFFFF HwndhAbtCred, %AboutCredits%
AboutCtrls.Push(hAbtCred)
SpecialBrushes[hAbtCred] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 414, CARDW, 96)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y424 w%TXW% h16 HwndhAbtDonHdr, DONATIONS
AboutCtrls.Push(hAbtDonHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
AboutDon := "Appreciated but never required. Message me directly`n"
AboutDon .= "on Discord for details please don't send a friend`n"
AboutDon .= "request, I get a lot.`n"
AboutDon .= "Accepting PayPal, Server Boosts and Discord Nitro."
Gui, Add, Text, x%CX% y446 w%TXW% h60 cFFFFFF HwndhAbtDon, %AboutDon%
AboutCtrls.Push(hAbtDon)
SpecialBrushes[hAbtDon] := {brush: hBrushCard, text: 0xFFFFFF}

hC := AddPanel(CARDX, 520, CARDW, 112)
AboutCtrls.Push(hC)
Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x%CX% y530 w%TXW% h16 HwndhAbtLicHdr, LICENCE
AboutCtrls.Push(hAbtLicHdr)
Gui, Font, s9 Norm cFFFFFF, Segoe UI
AboutLic := "© 2026 Yato. Personal use only. Do not redistribute,`n"
AboutLic .= "republish a modified build, or sell this macro. Reusing`n"
AboutLic .= "parts of it is fine as long as ""Yato"" is credited visibly`n"
AboutLic .= "in your project's interface. Provided as is, with no`n"
AboutLic .= "warranty — use at your own risk."
Gui, Add, Text, x%CX% y552 w%TXW% h76 cFFFFFF HwndhAbtLic, %AboutLic%
AboutCtrls.Push(hAbtLic)
SpecialBrushes[hAbtLic] := {brush: hBrushCard, text: 0xFFFFFF}

return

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

;====================================================================================================;

BuildVersionsSection:

VersionNotes := []
VersionNotes.Push(["Version 1.2.2", ["Fixed Lullaby"]])
VersionNotes.Push(["Version 1.2.1", ["Added Special action key for Black Fairy & Recordbreaker"
	, "Fixed Recordbreaker for the new Fisch update"
	, "Fixed Recordbreaker bar tracking"
	, "Fixed Black Fairy sometimes not pressing"]])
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

;====================================================================================================;

VersionsClick:
TargetSection := "Versions"
gosub, ShowSection
return

;====================================================================================================;

OpenDiscord:
Run, https://discord.gg/9dkmX6pAZd
return

OpenYouTube:
Run, https://www.youtube.com/@yatoark
return

OpenAsphalt:
Run, https://www.youtube.com/@AsphaltCake
return

;====================================================================================================;

SidebarClick:
TargetSection := SubStr(A_GuiControl, 4)
gosub, ShowSection
return

;====================================================================================================;

ReadThisAccept:
GuiControlGet, ReadThisChk, 1:, ReadThisChk
ReadThisAccepted := ReadThisChk ? 1 : 0
IniWrite, %ReadThisAccepted%, %SettingsFile%, GUI, ReadThisAccepted
gosub, ApplyReadThisLock
if (hReadThisLockMsg)
	{
	if (ReadThisAccepted)
		rtMsg := "✔  Unlocked - you can use every tab and Start."
	else
		rtMsg := "🔒  Locked - tick the box below to unlock the other tabs and Start."
	SpecialBrushes[hReadThisLockMsg] := {brush: hBrushBG, text: ReadThisAccepted ? ColorMutedBGR : ColorRedBGR}
	GuiControl, 1:, %hReadThisLockMsg%, %rtMsg%
	}
if (ReadThisAccepted)
	{
	TargetSection := "General"
	gosub, ShowSection
	}
return

ReadThisLockedNotice:
if (!WinExist("DeepFish BETA"))
	Gui, 1:Show
TargetSection := "ReadThis"
gosub, ShowSection
msgbox, 4144, DeepFish, Read the READ THIS page first`, then tick the box under its title to unlock Start and the other tabs.
return

ApplyReadThisLock:
for rtI, rtD in NavDefs
	{
	rtK := rtD[1]
	if (rtK = "ReadThis" or !NavHwnd.HasKey(rtK))
		continue
	GuiControl, % (ReadThisAccepted ? "1:Show" : "1:Hide"), % NavHwnd[rtK]
	GuiControl, % (ReadThisAccepted ? "1:Show" : "1:Hide"), % NavHwnd["bar" . rtK]
	}
if (hVersionsBtn)
	GuiControl, % (ReadThisAccepted ? "1:Show" : "1:Hide"), %hVersionsBtn%
return

;====================================================================================================;

MiniTabClick:
MiniTab := (A_GuiControl = "MiniTabColors") ? "Colors" : "Setup"
TargetSection := "Minigame"
gosub, ShowSection
return

;====================================================================================================;

ShowSection:

if (!ReadThisAccepted and TargetSection != "ReadThis")
	TargetSection := "ReadThis"
if (GuiHwnd)
	DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 0, "Ptr", 0)
NeedSection := TargetSection
gosub, EnsureSection

OnUtil := (TargetSection = "Utilities")
OnTotem := (TargetSection = "Totem")
OnAqua := (TargetSection = "Aquarium")
OnKeep := (TargetSection = "Keeper")
OnWeb := (TargetSection = "Webhook")
OnMini := (TargetSection = "Minigame")
OnCast := (TargetSection = "Cast")
OnSetup := (OnMini and MiniTab != "Colors")
OnColors := (OnMini and MiniTab = "Colors")
SecTopEdge := OnMini ? 158 : 120

ShowList(GeneralCtrls, TargetSection = "General")
ShowList(CastCtrls, OnCast)
ShowList(NormalCastCtrls, OnCast and CastMode = "Normal")
ShowList(PerfectCastCtrls, OnCast and CastMode != "Normal")
ShowList(ShakeCtrls, TargetSection = "Shake")
ShowList(UtilCtrls, OnUtil)
ShowList(FaqCtrls, TargetSection = "Faq")
ShowList(AboutCtrls, TargetSection = "About")
ShowList(VersionsCtrls, TargetSection = "Versions")
ShowList(ReadThisCtrls, TargetSection = "ReadThis")

; ---- Minigame: two faces, Setup and the Color Manager ----
GuiControl, % (OnMini ? "1:Show" : "1:Hide"), MiniTabSetup
GuiControl, % (OnMini ? "1:Show" : "1:Hide"), MiniTabColors
if (OnSetup)
	LayoutMinigame()
for nm, b in MgBlocks
	{
	MgOn := (OnSetup and MgVisible.HasKey(nm))
	GuiControl, % (MgOn ? "1:Show" : "1:Hide"), % b.card
	ShowList(b.ctrls, MgOn)
	}
ShowList(CMCtrls, OnColors)
if (OnColors)
	gosub, CMRefresh
if (MiniTabSetupH)
	{
	if (OnColors)
		{
		SpecialBrushes[MiniTabSetupH] := {brush: hBrushBorder, text: ColorTextBGR}
		SpecialBrushes[MiniTabColorsH] := {brush: hBrushAccent, text: 0x101010}
		}
	else
		{
		SpecialBrushes[MiniTabSetupH] := {brush: hBrushAccent, text: 0x101010}
		SpecialBrushes[MiniTabColorsH] := {brush: hBrushBorder, text: ColorTextBGR}
		}
	}

; ---- Totem ----
ShowList(TotemCtrls, OnTotem)
if (OnTotem and !TotemAuto)
	ShowList(TotemBodyCtrls, false)
gosub, RefreshTotemKeys
if (OnTotem)
	SetTimer, TotemStatusTick, 1000
else
	SetTimer, TotemStatusTick, Off

; ---- Keeperbound ----
ShowList(KeeperCtrls, OnKeep)
if (OnKeep and !KeeperAuto)
	ShowList(KeeperBodyCtrls, false)
if (OnKeep)
	{
	gosub, KeeperRefreshSpots
	gosub, KeeperStatusTick
	SetTimer, KeeperStatusTick, 1000
	}
else
	SetTimer, KeeperStatusTick, Off

; ---- Aquarium ----
ShowList(AquariumCtrls, OnAqua)
if (OnAqua and !AquariumAuto)
	ShowList(AquariumBodyCtrls, false)
if (OnAqua)
	{
	gosub, AquariumStatusTick
	SetTimer, AquariumStatusTick, 1000
	}
else
	SetTimer, AquariumStatusTick, Off

; ---- Webhook ----
ShowList(WebhookCtrls, OnWeb)
if (OnWeb and !WebhookOn)
	ShowList(WebhookBodyCtrls, false)

if (TargetSection = "Faq" and hFaqBox)
	{
	SendMessage, 0xB1, 0, 0, , ahk_id %hFaqBox%
	SendMessage, 0xB7, 0, 0, , ahk_id %hFaqBox%
	}

GuiControl, 1:, UtilTotemOn, % (TotemAuto ? 1 : 0)
GuiControl, 1:, UtilAquariumOn, % (AquariumAuto ? 1 : 0)
GuiControl, 1:, UtilKeeperOn, % (KeeperAuto ? 1 : 0)
GuiControl, 1:, UtilWebhookOn, % (WebhookOn ? 1 : 0)

; ---- sidebar highlight (the two add-on pages keep Utilities lit) ----
NavActive := TargetSection
if (NavActive = "Totem" or NavActive = "Webhook" or NavActive = "Aquarium" or NavActive = "Keeper")
	NavActive := "Utilities"
for i, d in NavDefs
	{
	nk := d[1]
	hv := NavHwnd[nk]
	hb := NavHwnd["bar" . nk]
	if (nk = NavActive)
		{
		SpecialBrushes[hv] := {brush: hBrushBG, text: (nk = "ReadThis") ? ColorRedBGR : ColorAccentBGR}
		SpecialBrushes[hb] := {brush: hBrushAccent, text: ColorAccentBGR}
		}
	else
		{
		SpecialBrushes[hv] := {brush: hBrushPanel, text: (nk = "ReadThis") ? ColorRedBGR : ColorTextBGR}
		SpecialBrushes[hb] := {brush: hBrushPanel, text: ColorTextBGR}
		}
	}
gosub, ApplyReadThisLock

CollectVisible()
ApplyScroll()
if (GuiHwnd)
	DllCall("SendMessage", "Ptr", GuiHwnd, "UInt", 0x000B, "Ptr", 1, "Ptr", 0)
gosub, RepaintGui

return

;====================================================================================================;

DetTestToggle:
if (DetTesting)
	{
	DetTesting := false
	SetTimer, DetTestTick, Off
	GuiControl, 1:, DetTestBtn, ▶  Test detection
	GuiControl, 1:, DetTestOut, Test stopped.
	Loop, 20
		tooltip, , , , %A_Index%
	return
	}
if (MacroRunning)
	{
	GuiControl, 1:, DetTestOut, Stop the macro first - the test needs the capture to itself.
	return
	}
DetTesting := true
Loop, 20
	tooltip, , , , %A_Index%
GuiControl, 1:, DetTestBtn, ⏹  Stop test
SetTimer, DetTestTick, 250
return

DetTestTick:
if (!DetTesting or TargetSection != "Minigame" or MacroRunning)
	{
	DetTesting := false
	SetTimer, DetTestTick, Off
	GuiControl, 1:, DetTestBtn, ▶  Test detection
	Loop, 20
		tooltip, , , , %A_Index%
	return
	}
gosub, ResolveRoblox
if (!RobloxHwnd)
	{
	GuiControl, 1:, DetTestOut, Roblox is not open.
	return
	}
gosub, Calculations
gosub, CaptureFishBar
if (SpecialRod = "Stellarwave Melody")
	{
	if (!SwReady)
		SwSetup()
	SwApplyColours()
	}
DetC := MgDetect()
DetTxt := "Bar " . (MgSawBar ? "✔" : "✘")
DetTxt .= "    Fish line " . (MgSawFish ? "✔" : "✘")
DetTxt .= "    Arrow " . ((MgSawArrow or FindArrowX() >= 0) ? "✔" : "✘")
DetTxt .= "    →  " . DetC . "%"
if (DetC >= 90)
	DetTxt .= "  solid"
else if (DetC >= 55)
	DetTxt .= "  usable"
else if (DetC > 0)
	DetTxt .= "  weak - re-pick colors"
else
	DetTxt .= "  nothing seen"
GuiControl, 1:, DetTestOut, %DetTxt%
return

;====================================================================================================;

RefreshControlModes:
if (SpecialRod = "Noiseform")
	CmList := "Precision"
else
if (SpecialRod = "Darkheart" or SpecialRod = "Pinions Aria" or SpecialRod = "Lullaby"
	or SpecialRod = "Castbound" or SpecialRod = "Black Fairy")
	CmList := "Lines"
else if (SpecialRod = "Remembrance")
	CmList := "Lines|Precision"
else if (SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon" or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker")
	CmList := "Precision"
else if (SpecialRod = "Requiem" or SpecialRod = "Bellona's Waraxe" or SpecialRod = "Dreambreaker"
	or SpecialRod = "Verdant Oath")
	CmList := "Lines|Precision"
else
	CmList := "Manual|Precision|Lines"
if (!InStr("|" . CmList . "|", "|" . ControlMode . "|"))
	{
	sp := InStr(CmList, "|")
	ControlMode := sp ? SubStr(CmList, 1, sp - 1) : CmList
	}
if (ControlModeDdl)
	{
	GuiControl, 1:, ControlMode, % "|" . CmList
	GuiControl, 1:ChooseString, ControlMode, %ControlMode%
	}
gosub, CMApplyTargets
return

;====================================================================================================;

AstraMigrateColours:
if (SpecialRod = "Astraenus Serenade")
	{
	SpecialRod := "None"
	ControlMode := "Precision"
	if ((FishColor = "0x434B5B" and BarLeftColor = "0xF1F1F1" and BarRightColor = "0xF1F1F1")
		or (FishColor = "0x8C7A7E" and BarLeftColor = "0xCCC19A" and BarRightColor = "0x845AC0"))
		{
		FishColor := "0x98816E"
		FishBarColorTolerance := 20
		BarLeftColor := "0xD8C55B"
		BarRightColor := "0x9E59FF"
		BarColorTolerance := 10
		}
	}
if (SpecialRod = "Chasm Stalker")
	SpecialRod := "None"
if (SpecialRod = "Recordbreaker" and ((FishColor = "0x434B5B" and BarLeftColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916" and BarRightColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916")
	or (FishColor = "0x434B5B,0x555E75,0x4B5365,0x787882,0x70536B,0x5F5B73,0x454757" and BarLeftColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916,0xCE4052,0x80465A,0xAE6278,0xBA5E6E,0xDE7C7E,0xBE6C84" and BarRightColor = "0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916,0xCE4052,0x80465A,0xAE6278,0xBA5E6E,0xDE7C7E,0xBE6C84")))
	{
	FishColor := "0x434B5B"
	BarLeftColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
	BarRightColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
	if (FishBarColorTolerance = 4)
		FishBarColorTolerance := 6
	}
return

ApplyVerdantOathPreset:
FishColor := "0x434B5B"
BarLeftColor := "0x67512C"
BarRightColor := "0x65502D"
ArrowColor := "0x848587"
BarColorTolerance := 3
FishBarColorTolerance := 12
ArrowColorTolerance := 0
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
gosub, RefreshSwatches
return

ApplyNoRodPreset:
NoRodSets := [ ["0x0C4125","0x33A95F"]                                                  ; Noiseform
	, ["0x0D0B0B","0x5D52A8"]                                                           ; Halibut Harpoon
	, ["0x434B5B","0x67512C"]                                                           ; Verdant Oath
	, ["0xFFFFFF","0x474747"], ["0xFFFFFF","0xB5B5B5"]                                  ; Remembrance
	, ["0xF9D9D4,0xFAD6CE,0xF9D4C7,0xF9D2C4,0xF8D0B7","0xE9B681,0xE0A66F,0xD1935B"]   ; MiguRod
	, ["0x434B5B","0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916"]
	, ["0x434B5B,0x555E75,0x4B5365,0x787882,0x70536B,0x5F5B73,0x454757","0xD55E6B,0xBD4D5A,0xA53C49,0x8E2B38,0x761A27,0x5E0916,0xCE4052,0x80465A,0xAE6278,0xBA5E6E,0xDE7C7E,0xBE6C84"], ["0x434B5B","0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"] ]
NoRodHit := false
for i, s in NoRodSets
	{
	if (FishColor = s[1] and BarLeftColor = s[2] and (s.Length() < 3 or BarColorTolerance = s[3]))
		NoRodHit := true
	}
if (!NoRodHit)
	return
for i, f in ProfileFields
	{
	if (f[2] != "FishColor" and f[2] != "BarLeftColor" and f[2] != "BarRightColor" and f[2] != "ArrowColor"
		and f[2] != "BarColorTolerance" and f[2] != "FishBarColorTolerance" and f[2] != "ArrowColorTolerance")
		continue
	NoRodKey := f[2]
	%NoRodKey% := f[3]
	if (!NoRodQuiet)
		GuiControl, 1:, %NoRodKey%, % f[3]
	}
if (!NoRodQuiet)
	gosub, RefreshSwatches
return

ApplyHalibutPreset:
FishColor := "0x0D0B0B"
BarLeftColor := "0x5D52A8"
BarRightColor := "0x5D52A8"
ArrowColor := "0x413A76"
BarColorTolerance := 3
FishBarColorTolerance := 3
ArrowColorTolerance := 3
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
gosub, RefreshSwatches
return

ApplyRemembrancePreset:
if (RemembranceMode = "Departed")
	{
	BarLeftColor := "0x474747"
	BarRightColor := "0x474747"
	BarColorTolerance := 8
	}
else
	{
	BarLeftColor := "0xB5B5B5"
	BarRightColor := "0xB5B5B5"
	BarColorTolerance := 10
	}
FishColor := "0xFFFFFF"
FishBarColorTolerance := 10
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
gosub, RefreshSwatches
return

ApplyMiguRodPreset:
BarLeftColor := "0xE9B681,0xE0A66F,0xD1935B"
BarRightColor := "0xE9B681,0xE0A66F,0xD1935B"
BarColorTolerance := 14
FishColor := "0xF9D9D4,0xFAD6CE,0xF9D4C7,0xF9D2C4,0xF8D0B7"
FishBarColorTolerance := 10
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
gosub, RefreshSwatches
return

ApplyRecordbreakerPreset:
BarLeftColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
BarRightColor := "0x9E3030,0xDF6E6E,0xDC4A4A,0x661212,0x571A1A,0x7A3C3C,0x792929,0x380A0A"
BarColorTolerance := 14
FishColor := "0x434B5B"
FishBarColorTolerance := 6
ArrowColor := "0xFF00FF"
ArrowColorTolerance := 0
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
gosub, RefreshSwatches
return

RemembranceModeChanged:
GuiControlGet, RemembranceMode, 1:, RemembranceMode
gosub, ApplyRemembrancePreset
gosub, QueueAutoSave
return

ApplyNoiseformPreset:
FishColor := "0x0C4125"
BarLeftColor := "0x33A95F"
BarRightColor := "0x2C894D"
ArrowColor := "0x000000"
BarColorTolerance := 3
FishBarColorTolerance := 5
ArrowColorTolerance := 0
Kp := 0.3
Kd := 0.3
VelocitySmoothing := 0.5
StoppingDistanceMultiplier := 5.0
GuiControl, 1:, FishColor, %FishColor%
GuiControl, 1:, BarLeftColor, %BarLeftColor%
GuiControl, 1:, BarRightColor, %BarRightColor%
GuiControl, 1:, ArrowColor, %ArrowColor%
GuiControl, 1:, BarColorTolerance, %BarColorTolerance%
GuiControl, 1:, FishBarColorTolerance, %FishBarColorTolerance%
GuiControl, 1:, ArrowColorTolerance, %ArrowColorTolerance%
GuiControl, 1:, Kp, %Kp%
GuiControl, 1:, Kd, %Kd%
GuiControl, 1:, VelocitySmoothing, %VelocitySmoothing%
GuiControl, 1:, StoppingDistanceMultiplier, %StoppingDistanceMultiplier%
gosub, RefreshSwatches
return

HalibutPlayChanged:
GuiControlGet, HaliChkV, 1:, HalibutPlayMinigame
if (!ErrorLevel)
	HalibutPlayMinigame := HaliChkV ? true : false
gosub, QueueAutoSave
return

SwClickChanged:
GuiControlGet, SwChkV, 1:, SwClickSigns
if (!ErrorLevel)
	SwClickSigns := SwChkV ? true : false
gosub, QueueAutoSave
return

SwFastChanged:
GuiControlGet, SwFastV, 1:, SwFastClicks
if (!ErrorLevel)
	SwFastClicks := SwFastV ? true : false
gosub, QueueAutoSave
return

SwRetryChanged:
GuiControlGet, SwRetryV, 1:, SwRetryClicks
if (!ErrorLevel)
	SwRetryClicks := SwRetryV ? true : false
gosub, QueueAutoSave
return

FairyKeyChanged:
GuiControlGet, FairyKeyV, 1:, FairyKeyMs
if FairyKeyV is not number
	return
FairyKeyMs := FairyKeyV
gosub, QueueAutoSave
return

RecordKeyChanged:
GuiControlGet, RecordKeyV, 1:, RecordKeyMs
if RecordKeyV is not number
	return
RecordKeyMs := RecordKeyV
gosub, QueueAutoSave
return

FairyKeySel:
GuiControlGet, FairyKeySelV, 1:, FairyKey
if (ErrorLevel or !RodKeyIndex(FairyKeySelV, true))
	return
FairyKey := FairyKeySelV
gosub, QueueAutoSave
return

RecordKeySel:
GuiControlGet, RecordKeySelV, 1:, RecordKey
if (ErrorLevel or !RodKeyIndex(RecordKeySelV, true))
	return
RecordKey := RecordKeySelV
gosub, QueueAutoSave
return

SpecialRodChanged:
GuiControlGet, SpecialRod, 1:, SpecialRod
if (SpecialRod = "Requiem" or SpecialRod = "Darkheart" or SpecialRod = "Lullaby"
	or SpecialRod = "Verdant Oath" or SpecialRod = "Black Fairy")
	ControlMode := "Lines"
if (SpecialRod = "Remembrance")
	ControlMode := "Lines"
if (SpecialRod = "MiguRod" or SpecialRod = "Halibut Harpoon" or SpecialRod = "Tryhard Rod" or SpecialRod = "Stellarwave Melody" or SpecialRod = "Recordbreaker")
	ControlMode := "Precision"
gosub, ApplyNoRodPreset
if (SpecialRod = "Halibut Harpoon")
	gosub, ApplyHalibutPreset
if (SpecialRod = "Noiseform")
	gosub, ApplyNoiseformPreset
if (SpecialRod = "Remembrance")
	gosub, ApplyRemembrancePreset
if (SpecialRod = "MiguRod")
	gosub, ApplyMiguRodPreset
if (SpecialRod = "Recordbreaker")
	gosub, ApplyRecordbreakerPreset
if (SpecialRod = "Verdant Oath")
	gosub, ApplyVerdantOathPreset
gosub, RefreshControlModes
TargetSection := "Minigame"
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

ControlModeChanged:
GuiControlGet, ControlMode, , ControlMode
TargetSection := "Minigame"
gosub, ShowSection
gosub, QueueAutoSave
return

;====================================================================================================;

RefreshProfileList:

ProfileNames := "|"
Loop, Files, %ProfilesDir%\*.ini
	{
	SplitPath, A_LoopFileName, , , , NameNoExt
	ProfileNames .= NameNoExt . "|"
	}
GuiControl, 1:, ProfileSelect, %ProfileNames%
GuiControl, 1:ChooseString, ProfileSelect, %ActiveProfile%

return

;====================================================================================================;


;====================================================================================================;
;====================================================================================================;

MgCopyCode:

Gui, 1:Submit, NoHide
MgShareBad := ""
MgShareOut := "DF1;" . MgShareSig()
for MgShareI, MgShareF in MgShareFields()
	{
	MgShareK := MgShareF[2]
	MgShareV := %MgShareK%
	if (InStr(MgShareV, ";"))
		MgShareBad .= MgShareK . "`n"
	MgShareOut .= ";" . MgShareV
	}
if (MgShareBad != "")
	{
	msgbox, 4144, DeepFish, A settings code cannot hold a semicolon, and these fields contain one:`n`n%MgShareBad%`nTake the semicolons out, then copy again.
	return
	}
MgShareOut .= ";" . MgShareHash(MgShareOut)
clipboard := MgShareOut
MgCodeCue("✅ Code copied to clipboard")
settimer, MgShareStatusClear, -4000
return

;====================================================================================================;

MgCodeBoxChanged:
GuiControlGet, MgShareIn, 1:, MgCodeBox
MgCodeBoxLen := StrLen(MgShareIn)
MgCodeBoxJump := MgCodeBoxLen - MgCodeBoxPrevLen
MgCodeBoxPrevLen := MgCodeBoxLen
if (MgCodeBoxLen = 0 or MgCodeBoxJump < 10)
	return
gosub, MgApplyCode
MgCodeBoxPrevLen := 0
GuiControl, 1:, MgCodeBox,
return

;====================================================================================================;

MgApplyCode:

MgShareIn := StrReplace(MgShareIn, "`r", "")
MgShareIn := StrReplace(MgShareIn, "`n", "")
MgShareIn := StrReplace(MgShareIn, "`t", "")
MgShareIn := Trim(MgShareIn)
MgShareFlds := MgShareFields()
MgShareParts := StrSplit(MgShareIn, ";")
MgShareErr := ""
if (MgShareIn = "")
	MgShareErr := "That box is empty. Copy a settings code first, then paste it into the box."
else if (MgShareParts.MaxIndex() < 3 or MgShareParts[1] != "DF1")
	MgShareErr := "That is not a DeepFish settings code. A code starts with DF1 and is one long line of text."
else if (MgShareParts.MaxIndex() != MgShareFlds.MaxIndex() + 3 or MgShareParts[2] != MgShareSig())
	MgShareErr := "That code was made by a different version of DeepFish, so it cannot be read safely. Ask for a code from someone on this version."
else
	{
	MgShareChk := MgShareParts[MgShareParts.MaxIndex()]
	MgShareBody := SubStr(MgShareIn, 1, StrLen(MgShareIn) - StrLen(MgShareChk) - 1)
	if (MgShareChk != MgShareHash(MgShareBody))
		MgShareErr := "That code is damaged or was cut short. Copy the whole thing again and make sure nothing is missing."
	}

if (MgShareErr = "")
	{
	MgShareBad := ""
	for MgShareI, MgShareF in MgShareFlds
		{
		MgShareV := MgShareParts[MgShareI + 2]
		if (!ProfFieldOk(MgShareF[4], MgShareV))
			MgShareBad .= MgShareF[2] . "`n"
		MgShareNew%MgShareI% := MgShareV
		}
	if (MgShareBad != "")
		MgShareErr := "That code holds values this version does not accept, so nothing was changed:`n`n" . MgShareBad
	}

if (MgShareErr != "")
	{
	msgbox, 4144, DeepFish, %MgShareErr%
	return
	}

for MgShareI, MgShareF in MgShareFlds
	{
	MgShareK := MgShareF[2]
	%MgShareK% := MgShareNew%MgShareI%
	}

gosub, AstraMigrateColours
gosub, RefreshGuiFields
gosub, RefreshControlModes
gosub, CMRefresh
gosub, ShowSection
gosub, SaveSettings
MgCodeCue("✅ Code applied and saved")
settimer, MgShareStatusClear, -5000
return

;====================================================================================================;

MgShareStatusClear:
MgCodeCue("Paste minigame code here")
return

;====================================================================================================;

MgRestoreDefaults:
MgDefAlso := {FishBarColorTolerance: 1, PerfectGreenColor: 1, PerfectWhiteColor: 1}
for i, f in ProfileFields
	{
	if (f[1] != "Minigame" and f[1] != "Rods" and !MgDefAlso.HasKey(f[2]))
		continue
	key := f[2]
	%key% := (f[4] = "bool") ? (f[3] = "true") : f[3]
	}
gosub, RefreshGuiFields
gosub, RefreshControlModes
gosub, CMRefresh
gosub, ShowSection
gosub, SaveSettings
return

;====================================================================================================;

RefreshGuiFields:

for i, f in ProfileFields
	{
	key := f[2]
	type := f[4]
	val := %key%
	if (type = "bool")
		{
		chkval := val ? 1 : 0
		GuiControl, 1:, %key%, %chkval%
		}
	else if (type = "shakemode" or type = "controlmode" or type = "castmode" or type = "specialrod"
		or type = "remembrancemode" or type = "totemsel" or type = "rodkey")
		{
		GuiControl, 1:ChooseString, %key%, %val%
		}
	else
		GuiControl, 1:, %key%, %val%
	}

TotemSelSanitize()
TotemListsRefresh()
gosub, RefreshSwatches
gosub, RefreshCameraLock

if (TargetSection != "")
	{
	gosub, ApplyCastModeLocks
	gosub, ShowSection
	}

return

;====================================================================================================;

SaveSettings:

Gui, Submit, NoHide

BadFields := ""
for i, f in ProfileFields
	{
	var := f[2]
	type := f[4]
	if (type = "num")
		{
		val := %var%
		if val is not number
			BadFields .= var . "`n"
		}
	}
if (BadFields != "")
	{
	msgbox, 4144, DeepFish, One or more fields contain an invalid number and were not saved:`n`n%BadFields%
	return
	}

FileCopy, %ActiveProfileFile%, %ActiveProfileFile%.bak, 1

for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	type := f[4]
	val := %key%
	if (type = "bool")
		val := val ? "true" : "false"
	DstFile := (sec = "Aquarium" or sec = "Keeper" or (TotemGlobal and sec = "Totem")) ? SettingsFile : ActiveProfileFile
	IniWrite, %val%, %DstFile%, %sec%, %key%
	}

HotkeyState := HotkeysArmed ? "On" : "Off"
if (StartStopKeyCtrl != StartStopKey)
	{
	Hotkey, % "$" . StartStopKey, , Off
	StartStopKey := StartStopKeyCtrl
	Hotkey, % "$" . StartStopKey, HotkeyToggle, %HotkeyState%
	}
if (ReloadKeyCtrl != ReloadKey)
	{
	Hotkey, % "$" . ReloadKey, , Off
	ReloadKey := ReloadKeyCtrl
	Hotkey, % "$" . ReloadKey, HotkeyReload, %HotkeyState%
	}
if (ExitKeyCtrl != ExitKey)
	{
	Hotkey, % "$" . ExitKey, , Off
	ExitKey := ExitKeyCtrl
	Hotkey, % "$" . ExitKey, HotkeyExit, %HotkeyState%
	}
IniWrite, %WebhookURL%, %SettingsFile%, Webhook, URL
WhVal := WebhookOn ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, Enabled
WhVal := WebhookShot ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, Screenshot
IniWrite, %WebhookSummaryMin%, %SettingsFile%, Webhook, SummaryMinutes
IniWrite, %WebhookStallMin%, %SettingsFile%, Webhook, StallMinutes
WhVal := WebhookOnCatch ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, OnCatch
WhVal := WebhookOnAlert ? 1 : 0
IniWrite, %WhVal%, %SettingsFile%, Webhook, OnAlert
IniWrite, %StartStopKey%, %SettingsFile%, Hotkeys, StartStop
IniWrite, %ReloadKey%, %SettingsFile%, Hotkeys, Reload
IniWrite, %ExitKey%, %SettingsFile%, Hotkeys, Exit

GuiControl, 1:, SaveStatusText, ✅ Saved
settimer, RestoreSaveButton, -1500
return

RestoreSaveButton:
GuiControl, 1:, SaveStatusText, 💾 Save

return

;====================================================================================================;

ProfileSelect:

GuiControlGet, NewProfileChoice, 1:, ProfileSelect
if (NewProfileChoice = "" or NewProfileChoice = ActiveProfile)
	return
ActiveProfile := NewProfileChoice
ActiveProfileFile := ProfilesDir . "\" . ActiveProfile . ".ini"
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshGuiFields
return

;====================================================================================================;

ProfileNew:

Gui, 1:-AlwaysOnTop
InputBox, NewProfileName, New Profile, Enter a name for the new profile:, , 300, 130
if (GuiAlwaysOnTop)
	Gui, 1:+AlwaysOnTop
if ErrorLevel
	return
NewProfileName := Trim(NewProfileName)
if (NewProfileName = "")
	return
if RegExMatch(NewProfileName, "[\\/:*?""<>|]")
	{
	msgbox, 4144, DeepFish, Profile names can't contain \ / : * ? " < > |
	return
	}
NewProfileFile := ProfilesDir . "\" . NewProfileName . ".ini"
if FileExist(NewProfileFile)
	{
	msgbox, 4144, DeepFish, A profile named "%NewProfileName%" already exists.
	return
	}
for i, f in ProfileFields
	{
	sec := f[1]
	key := f[2]
	def := f[3]
	IniWrite, %def%, %NewProfileFile%, %sec%, %key%
	}
ActiveProfile := NewProfileName
ActiveProfileFile := NewProfileFile
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshProfileList
gosub, RefreshGuiFields

return

;====================================================================================================;

ProfileDuplicate:

Gui, 1:-AlwaysOnTop
InputBox, NewProfileName, Duplicate Profile, Enter a name for the copy of "%ActiveProfile%":, , 320, 130
if (GuiAlwaysOnTop)
	Gui, 1:+AlwaysOnTop
if ErrorLevel
	return
NewProfileName := Trim(NewProfileName)
if (NewProfileName = "")
	return
if RegExMatch(NewProfileName, "[\\/:*?""<>|]")
	{
	msgbox, 4144, DeepFish, Profile names can't contain \ / : * ? " < > |
	return
	}
NewProfileFile := ProfilesDir . "\" . NewProfileName . ".ini"
if FileExist(NewProfileFile)
	{
	msgbox, 4144, DeepFish, A profile named "%NewProfileName%" already exists.
	return
	}
FileCopy, %ActiveProfileFile%, %NewProfileFile%
ActiveProfile := NewProfileName
ActiveProfileFile := NewProfileFile
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshProfileList
gosub, RefreshGuiFields

return

;====================================================================================================;

ProfileDelete:

ProfileCount := 0
Loop, Files, %ProfilesDir%\*.ini
	ProfileCount++
if (ActiveProfile = "Default")
	{
	msgbox, 4144, DeepFish, The Default profile can't be deleted.
	return
	}
if (ProfileCount <= 1)
	{
	msgbox, 4144, DeepFish, You can't delete the only remaining profile.
	return
	}
MsgBox, 4100, DeepFish, Delete profile "%ActiveProfile%"? This can't be undone.
IfMsgBox, No
	return
FileDelete, %ActiveProfileFile%
ActiveProfile := "Default"
ActiveProfileFile := DefaultProfileFile
IniWrite, %ActiveProfile%, %SettingsFile%, Profiles, ActiveProfile
gosub, LoadActiveProfile
gosub, RefreshProfileList
gosub, RefreshGuiFields

return

;====================================================================================================;


;----------------------------------------------------------------------------------------------------
;----------------------------------------------------------------------------------------------------

ColNorm(v) {
	t := Trim(v)
	if (t = "")
		return -1
	hadPrefix := false
	if (SubStr(t, 1, 1) = "#")
		{
		t := SubStr(t, 2)
		hadPrefix := true
		}
	else if (SubStr(t, 1, 2) = "0x" or SubStr(t, 1, 2) = "0X")
		{
		t := SubStr(t, 3)
		hadPrefix := true
		}
	if (RegExMatch(t, "^[0-9a-fA-F]{6}$"))
		{
		hv := "0x" . t
		return hv + 0
		}
	if (!hadPrefix and RegExMatch(t, "^[0-9]{1,8}$") and (t + 0) <= 0xFFFFFF)
		return t + 0        
	return -1
}

ColListToArray(str) {
	arr := []
	Loop, Parse, str, `,;| , %A_Space%%A_Tab%
		{
		cn := ColNorm(A_LoopField)
		if (cn >= 0)
			arr.Push(cn)
		}
	return arr
}

ColArrayToList(arr) {
	out := ""
	for i, v in arr
		out .= (out = "" ? "" : ", ") . Format("0x{:06X}", v)
	return out
}

ColListAdd(str, hex) {
	arr := ColListToArray(str)
	cn := ColNorm(hex)
	if (cn < 0)
		return ColArrayToList(arr)
	for i, v in arr
		{
		if (v = cn)
			return ColArrayToList(arr)
		}
	if (arr.MaxIndex() >= 9)
		return ColArrayToList(arr)
	arr.Push(cn)
	return ColArrayToList(arr)
}

ColListRemoveAt(str, idx) {
	arr := ColListToArray(str)
	if (idx < 1 or idx > arr.MaxIndex())
		return ColArrayToList(arr)
	arr.RemoveAt(idx)
	return ColArrayToList(arr)
}

CMStore(key, val) {
	global
	%key% := val
	CMSec := CMTargetSection[key]
	IniWrite, %val%, %ActiveProfileFile%, %CMSec%, %key%
	GuiControl, 1:, %key%, %val%
	gosub, RefreshSwatches
}

;----------------------------------------------------------------------------------------------------
;----------------------------------------------------------------------------------------------------

CMApplyTargets:
if (SpecialRod = "Tryhard Rod")
	CMTargetKeys := ["TryhardFishColors","TryhardBarColors","TryhardTrackColors","ArrowColor","NoteColor","PerfectGreenColor","PerfectWhiteColor"]
else if (SpecialRod = "Castbound")
	CMTargetKeys := ["CastboundFishColors","CastboundBarColors","CastboundTrackColors","ArrowColor","NoteColor","PerfectGreenColor","PerfectWhiteColor"]
else if (SpecialRod = "Stellarwave Melody")
	CMTargetKeys := ["StellarBarColors","StellarFishColors","StellarHeadColors","PerfectGreenColor","PerfectWhiteColor"]
else
	CMTargetKeys := ["FishColor","BarLeftColor","BarRightColor","ArrowColor","NoteColor","PerfectGreenColor","PerfectWhiteColor"]
CMSelOk := false
for CMSelI, CMSelK in CMTargetKeys
	{
	if (CMSelK = CMSel)
		CMSelOk := true
	}
if (!CMSelOk)
	CMSel := CMTargetKeys[1]
return

BuildColorManagerSection:

CMRowSw := []
CMRowTx := []
CMRowBt := []
CMNavH := {}

; ---- left: which color ----
hC := AddPanel(CARDX, 162, 218, 356)
CMCtrls.Push(hC)

Gui, Font, s8 Bold c%ColorMuted%, Segoe UI
Gui, Add, Text, x204 y174 w186 h16 HwndhC, COLOR
CMCtrls.Push(hC)
Gui, Font, s9 Norm c%ColorText%, Segoe UI

CMy := 196
Loop, 7
	{
	i := A_Index
	lb := (i <= CMTargetKeys.MaxIndex()) ? CMTargetLabel[CMTargetKeys[i]] : ""
	Gui, Add, Text, x196 y%CMy% w202 h28 +0x200 vCMNav%i% gCMNavClick HwndhCMN, %lb%
	CMCtrls.Push(hCMN)
	CMNavH[i] := hCMN
	CMy += 30
	}

Gui, Font, s9 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x204 y414 w186 h28 Center +0x100 +0x200 gCMPickAdd HwndhC, 🎯  Pick from screen  (F9)
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 186, 28, 7)
Gui, Font, s9 Norm c%ColorText%, Segoe UI
Gui, Add, Text, x204 y446 w186 h28 Center +0x100 +0x200 gCMTypeAdd HwndhC, ＋  Type a hex value
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorTextBGR}
RoundCtrl(hC, 186, 28, 7)
Gui, Font, s9 Norm c%ColorRed%, Segoe UI
Gui, Add, Text, x204 y478 w186 h28 Center +0x100 +0x200 gCMClearAll HwndhC, Clear this list
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorRedBGR}
RoundCtrl(hC, 186, 28, 7)

; ---- right: the list ----
hC := AddPanel(418, 162, 326, 356)
CMCtrls.Push(hC)

Gui, Font, s11 Bold c%ColorAccent%, Segoe UI
Gui, Add, Text, x434 y176 w294 h22 vCMTitle HwndhC, Fish line
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
Gui, Font, s9 Norm cFFFFFF, Segoe UI
Gui, Add, Text, x434 y200 w294 h56 vCMHint HwndhC,
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: 0xFFFFFF}

Gui, Font, s9 Norm c%ColorText%, Segoe UI
CMy := 262
Loop, %CMRowMax%
	{
	ri := A_Index
	Gui, Add, Progress, x434 y%CMy% w40 h22 vCMSw%ri% HwndhCMS Background202020, 0
	CMCtrls.Push(hCMS)
	CMRowSw.Push(hCMS)
	Gui, Add, Text, x482 y%CMy% w160 h22 +0x200 vCMHex%ri% HwndhCMT, --
	CMCtrls.Push(hCMT)
	SpecialBrushes[hCMT] := {brush: hBrushCard, text: 0xFFFFFF}
	CMRowTx.Push(hCMT)
	Gui, Add, Text, x656 y%CMy% w26 h22 Center +0x100 +0x200 vCMDel%ri% gCMRowDelete HwndhCMB, ✕
	CMCtrls.Push(hCMB)
	SpecialBrushes[hCMB] := {brush: hBrushCard, text: ColorRedBGR}
	CMRowBt.Push(hCMB)
	CMy += 24
	}

Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
Gui, Add, Text, x434 y264 w294 h60 vCMEmpty HwndhC, Nothing picked for this one yet.`n`nUse "Pick from screen" and click the color in game.
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorMutedBGR}

Gui, Font, s9 Norm c%ColorAccent%, Segoe UI
Gui, Add, Text, x434 y482 w294 h26 Center +0x100 +0x200 vCMCopyBtn gCMCopyBar HwndhC, ⇄  Copy to the other end
CMCtrls.Push(hC)
SpecialBrushes[hC] := {brush: hBrushCard, text: ColorAccentBGR}
RoundCtrl(hC, 294, 26, 7)

Gui, Font, s9 Norm c%ColorMuted%, Segoe UI
return

CMCopyBar:
if (CMSel = "BarLeftColor")
	CMStore("BarRightColor", BarLeftColor)
else if (CMSel = "BarRightColor")
	CMStore("BarLeftColor", BarRightColor)
gosub, ShowSection
return

;====================================================================================================;

CMNavClick:
CMIdx := SubStr(A_GuiControl, 6)
if (CMIdx >= 1 and CMIdx <= CMTargetKeys.MaxIndex())
	CMSel := CMTargetKeys[CMIdx]
gosub, CMRefresh
gosub, RepaintGui
return

CMRefresh:
gosub, CMApplyTargets
if (!CMNavH)
	return
Loop, 7
	{
	i := A_Index
	if (i > CMTargetKeys.MaxIndex())
		{
		GuiControl, 1:Hide, CMNav%i%
		continue
		}
	k := CMTargetKeys[i]
	h := CMNavH[i]
	if (k = CMSel)
		SpecialBrushes[h] := {brush: hBrushBG, text: ColorAccentBGR}
	else
		SpecialBrushes[h] := {brush: hBrushCard, text: ColorTextBGR}
	CMCnt := ColCount(%k%)
	GuiControl, 1:, CMNav%i%, % (k = CMSel ? "  ▸ " : "     ") . CMTargetLabel[k]
		. (CMCnt ? "      " . CMCnt : "      not set")
	GuiControl, 1:Show, CMNav%i%
	}
GuiControl, 1:, CMTitle, % CMTargetLabel[CMSel]
GuiControl, 1:, CMHint, % CMTargetHint[CMSel]
if (CMSel = "BarLeftColor")
	{
	GuiControl, 1:, CMCopyBtn, ⇄  Copy this list to Bar - right end
	GuiControl, 1:Show, CMCopyBtn
	}
else if (CMSel = "BarRightColor")
	{
	GuiControl, 1:, CMCopyBtn, ⇄  Copy this list to Bar - left end
	GuiControl, 1:Show, CMCopyBtn
	}
else
	GuiControl, 1:Hide, CMCopyBtn
CMList := ColListToArray(%CMSel%)
CMn := CMList.MaxIndex()
if (!CMn)
	CMn := 0
Loop, %CMRowMax%
	{
	ri := A_Index
	if (ri <= CMn)
		{
		hx := Format("0x{:06X}", CMList[ri])
		sw := SubStr(hx, 3)
		GuiControl, 1:+Background%sw%, CMSw%ri%
		GuiControl, 1:, CMHex%ri%, % hx . (ri = 1 ? "      (primary)" : "")
		GuiControl, 1:Show, CMSw%ri%
		GuiControl, 1:Show, CMHex%ri%
		GuiControl, 1:Show, CMDel%ri%
		}
	else
		{
		GuiControl, 1:Hide, CMSw%ri%
		GuiControl, 1:Hide, CMHex%ri%
		GuiControl, 1:Hide, CMDel%ri%
		}
	}
if (CMn = 0)
	GuiControl, 1:Show, CMEmpty
else
	GuiControl, 1:Hide, CMEmpty
return

CMRowDelete:
CMIdx := SubStr(A_GuiControl, 6)
CMStore(CMSel, ColListRemoveAt(%CMSel%, CMIdx))
gosub, ShowSection
return

CMClearAll:
CMStore(CMSel, "")
gosub, ShowSection
return

CMTypeAdd:
Gui, 1:+OwnDialogs
InputBox, CMTyped, Add color, Enter a hex color (for example 0xF1F1F1):, , 320, 130
if ErrorLevel
	return
CMTyped := Trim(CMTyped)
CMTest := ColListToArray(CMTyped)
if (!CMTest.MaxIndex())
	{
	msgbox, 4144, DeepFish, That is not a hex color. Use six hex digits, like 0xF1F1F1.
	return
	}
CMStore(CMSel, ColListAdd(%CMSel%, CMTest[1]))
gosub, ShowSection
return

CMPickAdd:
FreezeTarget := CMSel
FreezeMode := "add"
gosub, FreezePick
return

FreezePickHotkey:
if (FreezeActive)
	return
gosub, CMApplyTargets
FreezeTarget := CMSel
FreezeMode := "add"
gosub, FreezePick
return

OpenColorManager:
if (!ReadThisAccepted)
	{
	gosub, ReadThisLockedNotice
	return
	}
gosub, DisarmHotkeys
if (!WinExist("DeepFish BETA"))
	Gui, 1:Show
TargetSection := "Minigame"
MiniTab := "Colors"
gosub, ShowSection
return

;----------------------------------------------------------------------------------------------------
;----------------------------------------------------------------------------------------------------

FreezePick:
if (FreezeActive)
	return
FreezeActive := true
FreezePicked := ""

SysGet, FrzVX, 76
SysGet, FrzVY, 77
SysGet, FrzVW, 78
SysGet, FrzVH, 79
if (FrzVW < 1)
	{
	FrzVX := 0
	FrzVY := 0
	FrzVW := A_ScreenWidth
	FrzVH := A_ScreenHeight
	}

Gui, 1:Hide

if (hFullBM)
	{
	DllCall("DeleteObject", "Ptr", hFullBM)
	hFullBM := 0
	}
if (hFullMemDC)
	{
	DllCall("DeleteDC", "Ptr", hFullMemDC)
	hFullMemDC := 0
	}
hFrzScreenDC := DllCall("GetDC", "Ptr", 0, "Ptr")
hFullMemDC := DllCall("CreateCompatibleDC", "Ptr", hFrzScreenDC, "Ptr")
VarSetCapacity(FrzBMI, 40, 0)
NumPut(40, FrzBMI, 0, "UInt")
NumPut(FrzVW, FrzBMI, 4, "Int")
NumPut(-FrzVH, FrzBMI, 8, "Int")
NumPut(1, FrzBMI, 12, "UShort")
NumPut(32, FrzBMI, 14, "UShort")
NumPut(0, FrzBMI, 16, "UInt")
hFullBM := DllCall("CreateDIBSection", "Ptr", hFrzScreenDC, "Ptr", &FrzBMI, "UInt", 0, "Ptr*", pFullBits, "Ptr", 0, "UInt", 0, "Ptr")
DllCall("SelectObject", "Ptr", hFullMemDC, "Ptr", hFullBM)
DllCall("BitBlt", "Ptr", hFullMemDC, "Int", 0, "Int", 0, "Int", FrzVW, "Int", FrzVH
	, "Ptr", hFrzScreenDC, "Int", FrzVX, "Int", FrzVY, "UInt", 0x00CC0020)
DllCall("ReleaseDC", "Ptr", 0, "Ptr", hFrzScreenDC)
Gui, 1:Show, NoActivate

FrzWhat := CMTargetLabel.HasKey(FreezeTarget) ? CMTargetLabel[FreezeTarget] : FreezeTarget
gosub, FrzBuildMenu
if (!RobloxHwnd)
	gosub, ResolveRoblox
FrzMonL := 0
FrzMonT := 0
FrzMonW := A_ScreenWidth
FrzMonH := A_ScreenHeight
if (RobloxHwnd)
	{
	RobloxClientRect(RobloxHwnd, FrzRx, FrzRy, FrzRw, FrzRh)
	FrzRcx := FrzRx + (FrzRw // 2)
	FrzRcy := FrzRy + (FrzRh // 2)
	SysGet, FrzMonN, MonitorCount
	Loop, %FrzMonN%
		{
		SysGet, FrzM, Monitor, %A_Index%
		if (FrzRcx >= FrzMLeft and FrzRcx < FrzMRight and FrzRcy >= FrzMTop and FrzRcy < FrzMBottom)
			{
			FrzMonL := FrzMLeft
			FrzMonT := FrzMTop
			FrzMonW := FrzMRight - FrzMLeft
			FrzMonH := FrzMBottom - FrzMTop
			break
			}
		}
	}
FrzBW := FrzMonW - 220
if (FrzBW > 1060)
	FrzBW := 1060
if (FrzBW < 420)
	FrzBW := 420
FrzBX := FrzMonL + ((FrzMonW - FrzBW) // 2) - FrzVX
FrzBY := FrzMonT + 54 - FrzVY
FrzTX := FrzBX + 28
FrzTW := FrzBW - 56
Gui, Frz:New, +AlwaysOnTop -Caption +ToolWindow +HwndhFrzGui
Gui, Frz:Color, 000000
Gui, Frz:Margin, 0, 0
Gui, Frz:Add, Picture, x0 y0 w%FrzVW% h%FrzVH%, HBITMAP:%hFullBM%
FrzR1 := FrzBY + 22
FrzR2 := FrzBY + 62
FrzR3 := FrzBY + 92
FrzR4 := FrzBY + 122
Gui, Frz:Add, Progress, x%FrzBX% y%FrzBY% w%FrzBW% h158 Background0A0E16, 0
FrzExitW := 268
FrzHintW := FrzTW - FrzExitW
FrzExitX := FrzTX + FrzHintW
Gui, Frz:Font, s9 Bold cFF6B6B, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR1% w%FrzTW% h20 BackgroundTrans, ❄   SCREEN FROZEN
Gui, Frz:Font, s20 Bold cFF4D4D, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR2% w%FrzTW% h34 BackgroundTrans vFrzTitle, %FrzWhat%
Gui, Frz:Font, s10 Bold cFFD479, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR3% w%FrzTW% h22 BackgroundTrans vFrzMenuTx, %FrzMenu%
Gui, Frz:Font, s10 Norm c9FB4D0, Segoe UI
Gui, Frz:Add, Text, x%FrzTX% y%FrzR4% w%FrzHintW% h24 BackgroundTrans vFrzCount, Click the color in game  ·  number keys switch
Gui, Frz:Font, s10 Bold cFF4D4D, Segoe UI
Gui, Frz:Add, Text, x%FrzExitX% y%FrzR4% w%FrzExitW% h24 BackgroundTrans, Right-click or Esc to finish
Gui, Frz:Show, x%FrzVX% y%FrzVY% w%FrzVW% h%FrzVH%, DeepFishFreeze

LoupeSrc := 25
LoupeZoom := 7
LoupeImgW := LoupeSrc * LoupeZoom
LoupeW := LoupeImgW + 12
LoupeH := LoupeImgW + 12 + 28
Gui, Loupe:New, +AlwaysOnTop -Caption +ToolWindow +E0x8000020 +HwndhLoupeGui
Gui, Loupe:Color, 0B0E14
Gui, Loupe:Margin, 0, 0
Gui, Loupe:Show, x0 y0 w%LoupeW% h%LoupeH% NoActivate, DeepFishLoupe
hLoupeRgn := DllCall("CreateRoundRectRgn", "Int", 0, "Int", 0, "Int", LoupeW+1, "Int", LoupeH+1, "Int", 12, "Int", 12, "Ptr")
DllCall("SetWindowRgn", "Ptr", hLoupeGui, "Ptr", hLoupeRgn, "Int", true)

hLoupeDC := DllCall("GetDC", "Ptr", hLoupeGui, "Ptr")
hLoupeMem := DllCall("CreateCompatibleDC", "Ptr", hLoupeDC, "Ptr")
hLoupeBM := DllCall("CreateCompatibleBitmap", "Ptr", hLoupeDC, "Int", LoupeW, "Int", LoupeH, "Ptr")
hLoupeOldBM := DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", hLoupeBM, "Ptr")
DllCall("ReleaseDC", "Ptr", hLoupeGui, "Ptr", hLoupeDC)
hLoupeFont := DllCall("CreateFont", "Int", -14, "Int", 0, "Int", 0, "Int", 0, "Int", 700
	, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 1, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 0, "Str", "Consolas", "Ptr")

CoordMode, Mouse, Screen
FrzCancelled := false
FrzAdded := 0
FrzForceZ := true
Loop
	{
	if (GetKeyState("Escape", "P") or GetKeyState("RButton", "P"))
		{
		FrzCancelled := (FrzAdded = 0)
		while GetKeyState("RButton", "P")
			sleep 5
		break
		}
	FrzSwitch := 0
	Loop, % CMTargetKeys.MaxIndex()
		{
		if (A_Index <= 9 and GetKeyState(A_Index, "P"))
			{
			FrzSwitch := A_Index
			break
			}
		}
	if (FrzSwitch)
		{
		while GetKeyState(FrzSwitch, "P")
			sleep 5
		FreezeTarget := CMTargetKeys[FrzSwitch]
		CMSel := FreezeTarget
		FrzWhat := CMTargetLabel[FreezeTarget]
		FrzAdded := 0
		gosub, FrzBuildMenu
		GuiControl, Frz:, FrzTitle, %FrzWhat%
		GuiControl, Frz:, FrzMenuTx, %FrzMenu%
		GuiControl, Frz:, FrzCount, % FrzWhat . " already has " . ColCount(%FreezeTarget%) . "  ·  click to add more"
		FrzForceZ := true
		}
	MouseGetPos, FrzMx, FrzMy
	FreezePaintLoupe(FrzMx, FrzMy, FrzForceZ)
	FrzForceZ := false
	if GetKeyState("LButton", "P")
		{
		while GetKeyState("LButton", "P")
			sleep 5
		FrzForceZ := true
		FrzHex := FreezePixelAt(FrzMx, FrzMy)
		if (FrzHex != "" and FreezeTarget != "")
			{
			FrzBefore := ColCount(%FreezeTarget%)
			if (FreezeMode = "add")
				CMStore(FreezeTarget, ColListAdd(%FreezeTarget%, FrzHex))
			else
				CMStore(FreezeTarget, FrzHex)
			FrzAfter := ColCount(%FreezeTarget%)
			FreezePicked := FrzHex
			if (FrzAfter > FrzBefore)
				{
				FrzAdded := FrzAdded + 1
				GuiControl, Frz:, FrzCount, % "added " . FrzAdded . "   (" . FrzAfter . " on this color)   last " . FrzHex
				}
			else
				GuiControl, Frz:, FrzCount, % "added " . FrzAdded . "   " . FrzHex . " was already in the list"
			}
		}
	sleep 12
	}
CoordMode, Mouse, Client

Gui, Loupe:Destroy
Gui, Frz:Destroy
Gui, 1:Default
Gui, 1:Show
if (hLoupeMem)
	{
	if (hLoupeOldBM)
		DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", hLoupeOldBM)
	DllCall("DeleteDC", "Ptr", hLoupeMem)
	hLoupeMem := 0
	hLoupeOldBM := 0
	}
if (hLoupeBM)
	{
	DllCall("DeleteObject", "Ptr", hLoupeBM)
	hLoupeBM := 0
	}
if (hLoupeFont)
	{
	DllCall("DeleteObject", "Ptr", hLoupeFont)
	hLoupeFont := 0
	}
FreezeActive := false

TargetSection := "Minigame"
MiniTab := "Colors"
gosub, ShowSection
return

FrzBuildMenu:
FrzMenu := ""
for FrzI, FrzK in CMTargetKeys
	FrzMenu .= (FrzMenu = "" ? "" : "     ")
		. ((FrzK = FreezeTarget) ? "▸ " : "") . FrzI . " " . CMShortLabel[FrzK]
return

FreezePixelAt(sx, sy) {
	global pFullBits, FrzVX, FrzVY, FrzVW, FrzVH
	x := sx - FrzVX
	y := sy - FrzVY
	if (x < 0 or y < 0 or x >= FrzVW or y >= FrzVH)
		return ""
	v := NumGet(pFullBits + 0, (y*FrzVW*4) + (x*4), "UInt")
	return Format("0x{:02X}{:02X}{:02X}", (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF)
}

FreezePaintLoupe(sx, sy, force := false) {
	global hLoupeGui, hLoupeMem, hLoupeFont, hFullMemDC, pFullBits
	global LoupeSrc, LoupeZoom, LoupeImgW, LoupeW, LoupeH
	global FrzVX, FrzVY, FrzVW, FrzVH
	static lastX := -99999, lastY := -99999, lastZ := 0
	if (!hLoupeMem)
		return
	px := sx - FrzVX
	py := sy - FrzVY
	half := LoupeSrc // 2

	DllCall("SetBkMode", "Ptr", hLoupeMem, "Int", 1)
	brBG := DllCall("CreateSolidBrush", "UInt", 0x140E0B, "Ptr")
	VarSetCapacity(rc, 16, 0)
	NumPut(0, rc, 0, "Int"), NumPut(0, rc, 4, "Int"), NumPut(LoupeW, rc, 8, "Int"), NumPut(LoupeH, rc, 12, "Int")
	DllCall("FillRect", "Ptr", hLoupeMem, "Ptr", &rc, "Ptr", brBG)
	DllCall("DeleteObject", "Ptr", brBG)

	sx0 := px - half
	sy0 := py - half
	if (sx0 < 0)
		sx0 := 0
	if (sy0 < 0)
		sy0 := 0
	if (sx0 > FrzVW - LoupeSrc)
		sx0 := FrzVW - LoupeSrc
	if (sy0 > FrzVH - LoupeSrc)
		sy0 := FrzVH - LoupeSrc
	DllCall("SetStretchBltMode", "Ptr", hLoupeMem, "Int", 3)
	DllCall("StretchBlt", "Ptr", hLoupeMem, "Int", 6, "Int", 6, "Int", LoupeImgW, "Int", LoupeImgW
		, "Ptr", hFullMemDC, "Int", sx0, "Int", sy0, "Int", LoupeSrc, "Int", LoupeSrc, "UInt", 0x00CC0020)
	cpx := (px - sx0)
	cpy := (py - sy0)
	if (cpx < 0)
		cpx := 0
	if (cpy < 0)
		cpy := 0

	cx := 6 + (cpx * LoupeZoom)
	cy := 6 + (cpy * LoupeZoom)
	penW := DllCall("CreatePen", "Int", 0, "Int", 1, "UInt", 0xFFFFFF, "Ptr")
	penK := DllCall("CreatePen", "Int", 0, "Int", 1, "UInt", 0x000000, "Ptr")
	hollow := DllCall("GetStockObject", "Int", 5, "Ptr")
	oldBr := DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", hollow, "Ptr")
	oldPen := DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", penK, "Ptr")
	DllCall("Rectangle", "Ptr", hLoupeMem, "Int", cx-2, "Int", cy-2, "Int", cx+LoupeZoom+2, "Int", cy+LoupeZoom+2)
	DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", penW)
	DllCall("Rectangle", "Ptr", hLoupeMem, "Int", cx-1, "Int", cy-1, "Int", cx+LoupeZoom+1, "Int", cy+LoupeZoom+1)
	DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", oldPen)
	DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", oldBr)
	DllCall("DeleteObject", "Ptr", penW)
	DllCall("DeleteObject", "Ptr", penK)

	hex := FreezePixelAt(sx, sy)
	if (hex = "")
		hex := "0x000000"
	sr := "0x" . SubStr(hex, 3, 2)
	sg := "0x" . SubStr(hex, 5, 2)
	sb := "0x" . SubStr(hex, 7, 2)
	swBGR := (sb << 16) | (sg << 8) | sr
	brSw := DllCall("CreateSolidBrush", "UInt", swBGR, "Ptr")
	NumPut(6, rc, 0, "Int"), NumPut(LoupeImgW + 10, rc, 4, "Int")
	NumPut(34, rc, 8, "Int"), NumPut(LoupeImgW + 32, rc, 12, "Int")
	DllCall("FillRect", "Ptr", hLoupeMem, "Ptr", &rc, "Ptr", brSw)
	DllCall("DeleteObject", "Ptr", brSw)

	oldFont := DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", hLoupeFont, "Ptr")
	DllCall("SetTextColor", "Ptr", hLoupeMem, "UInt", 0xF7F1EE)
	NumPut(40, rc, 0, "Int"), NumPut(LoupeImgW + 10, rc, 4, "Int")
	NumPut(LoupeW - 6, rc, 8, "Int"), NumPut(LoupeImgW + 32, rc, 12, "Int")
	DllCall("DrawText", "Ptr", hLoupeMem, "Str", hex, "Int", -1, "Ptr", &rc, "UInt", 0x24)
	DllCall("SelectObject", "Ptr", hLoupeMem, "Ptr", oldFont)

	hdc := DllCall("GetDC", "Ptr", hLoupeGui, "Ptr")
	DllCall("BitBlt", "Ptr", hdc, "Int", 0, "Int", 0, "Int", LoupeW, "Int", LoupeH
		, "Ptr", hLoupeMem, "Int", 0, "Int", 0, "UInt", 0x00CC0020)
	DllCall("ReleaseDC", "Ptr", hLoupeGui, "Ptr", hdc)

	lx := sx + 26
	ly := sy + 26
	if (lx + LoupeW > FrzVX + FrzVW)
		lx := sx - LoupeW - 26
	if (ly + LoupeH > FrzVY + FrzVH)
		ly := sy - LoupeH - 26
	if (force or lx != lastX or ly != lastY or A_TickCount - lastZ >= 100)
		{
		lastX := lx
		lastY := ly
		lastZ := A_TickCount
		DllCall("SetWindowPos", "Ptr", hLoupeGui, "Ptr", -1, "Int", lx, "Int", ly, "Int", 0, "Int", 0, "UInt", 0x0211)
		}
}

;====================================================================================================;

ClearIconTip:
MouseGetPos, , , , HoverCtrlHwnd, 2
if (!IconTips.HasKey(HoverCtrlHwnd))
	{
	ToolTip, , , , 3
	SetTimer, ClearIconTip, Off
	}
return

;====================================================================================================;

ColorFieldChanged:
ColFieldName := A_GuiControl
if (InStr(",PerfectGreenColor,PerfectWhiteColor,FishColor,NoteColor,BarLeftColor,BarRightColor,ArrowColor,TryhardBarColors,TryhardFishColors,TryhardTrackColors,CastboundBarColors,CastboundFishColors,CastboundTrackColors,StellarBarColors,StellarFishColors,StellarHeadColors,", "," . ColFieldName . ","))
	{
	GuiControlGet, ColFieldVal, 1:, %ColFieldName%
	if (!ErrorLevel)
		%ColFieldName% := ColFieldVal
	}
gosub, RefreshSwatches
gosub, QueueAutoSave
return

QueueAutoSave:
if (GuiAutoSave)
	settimer, AutoSaveNow, -1200
return

AutoSaveNow:
if (!GuiAutoSave)
	return
gosub, SaveSettings
return

RefreshSwatches:
SwFish := Format("{:06X}", ColMain(FishColor))
if (!ColCount(FishColor))
	SwFish := "202020"
GuiControl, 1:+Background%SwFish%, FishColorSwatch
SwNote := Format("{:06X}", ColMain(NoteColor))
if (!ColCount(NoteColor))
	SwNote := "202020"
GuiControl, 1:+Background%SwNote%, NoteColorSwatch
SwLeft := Format("{:06X}", ColMain(BarLeftColor))
if (!ColCount(BarLeftColor))
	SwLeft := "202020"
GuiControl, 1:+Background%SwLeft%, BarLeftColorSwatch
SwRight := Format("{:06X}", ColMain(BarRightColor))
if (!ColCount(BarRightColor))
	SwRight := "202020"
GuiControl, 1:+Background%SwRight%, BarRightColorSwatch
SwArrow := Format("{:06X}", ColMain(ArrowColor))
if (!ColCount(ArrowColor))
	SwArrow := "202020"
GuiControl, 1:+Background%SwArrow%, ArrowColorSwatch
SwCastG := Format("{:06X}", ColMain(PerfectGreenColor))
if (!ColCount(PerfectGreenColor))
	SwCastG := "202020"
GuiControl, 1:+Background%SwCastG%, CastGreenSwatch
SwCastW := Format("{:06X}", ColMain(PerfectWhiteColor))
if (!ColCount(PerfectWhiteColor))
	SwCastW := "202020"
GuiControl, 1:+Background%SwCastW%, CastWhiteSwatch
for SwI, SwK in ["TryhardBarColors","TryhardFishColors","TryhardTrackColors","CastboundBarColors","CastboundFishColors","CastboundTrackColors","StellarBarColors","StellarFishColors","StellarHeadColors"]
	{
	SwV := Format("{:06X}", ColMain(%SwK%))
	if (!ColCount(%SwK%))
		SwV := "202020"
	GuiControl, 1:+Background%SwV%, %SwK%Swatch
	}
return

;====================================================================================================;


;====================================================================================================;

ClearDumpTip:
tooltip, , , , 3
return

ToggleAlwaysOnTop:
GuiControlGet, GuiAlwaysOnTop,, GuiAlwaysOnTop
if (GuiAlwaysOnTop)
	Gui, +AlwaysOnTop
else
	Gui, -AlwaysOnTop
IniWrite, %GuiAlwaysOnTop%, %SettingsFile%, GUI, AlwaysOnTop
return

ToggleKeepOpen:
GuiControlGet, GuiKeepOpen,, GuiKeepOpen
IniWrite, %GuiKeepOpen%, %SettingsFile%, GUI, KeepOpen
return

ToggleAutoSave:
GuiControlGet, GuiAutoSave, 1:, GuiAutoSave
IniWrite, %GuiAutoSave%, %SettingsFile%, GUI, AutoSave
if (GuiAutoSave)
	gosub, SaveSettings
return

RevertSettings:
if !FileExist(ActiveProfileFile . ".bak")
	{
	GuiControl, 1:, SaveStatusText, ↶ none
	settimer, RestoreSaveButton, -1500
	return
	}
FileCopy, %ActiveProfileFile%.bak, %ActiveProfileFile%, 1
gosub, LoadActiveProfile
gosub, RefreshGuiFields
gosub, RefreshSwatches
GuiControl, 1:, SaveStatusText, ↶ undone
settimer, RestoreSaveButton, -1500
return

ShowGuiFromTray:
gosub, DisarmHotkeys
Gui, Show
return

GuiClose:
gosub, DoExit
return

GuiEscape:
return