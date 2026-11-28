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
LullFrames := 0
LullCalN := 0
LullR := 0
LullSecN := 0
LullCalLt := []
LullCalDk := []
LullCalLs := []
LullBg := []
LullSecA := []
LullSecB := []
LullArmA := []
LullClrT := []
LullActive := false
LullSeen := false
LullGoneN := 0
LullClicks := 0
LullHitSec := 0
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
